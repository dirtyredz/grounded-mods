-- RecycleToInventory v1.2 (prototype). Host/solo only: every action is gated on the actor having network authority;
-- on a joined client nothing is touched. Failure of any step leaves the vanilla drop on the ground (never deletes items).
-- Evidence (probe 3b, 2026-11-30): a deconstruct spawns the refund SpawnedItems at once, and the Building actors vanish
-- ~4-6 s later; refunds sit within ~500 cm of the vanished Building. So: remember recent refund-like spawns; on an
-- accepted spawn take ONE snapshot of nearby Buildings (no periodic FindAllOf: v1's 500 ms scan crashed UE4SS on a big
-- base) and watch just those; when a watched Building vanishes, hand the matching ones to the nearest player via the game's own TryPickupItem.
-- v1.2: TryPickupItem returned true but left the item on the ground, so 500 ms later we verify and fall back to
-- InventoryComponent:AddItem (logged step by step); a surviving ground item after a successful AddItem halts grants.
local GRANT = true            -- false = log only
local POLL_MS = 500
local PICKUP_VERIFY_MS = 500      -- wait before checking whether the ground item is gone
local CLAIM_BACK_S = 10       -- spawns this recent (s) before the vanish are candidates
local CLAIM_RADIUS = 550      -- cm from the vanished building
local PLAYER_RADIUS = 2500    -- cm: ignore if no player this close
local STAGGER_MS = 150
local WATCH_RADIUS = 700      -- cm from a refund spawn: buildings watched for vanishing
local WATCH_CAP = 64
local RECENT_CAP = 64
local WATCH_TTL_S = 20
local SNAP_MIN_S = 2          -- min gap between building snapshots
local MATERIALS = { Log = true, Rope = true, GrassPlank = true, Sprig = true, Fiber_Dry = true, Stone_Pebble = true }

local t0 = os.clock()
local function now() return os.clock() - t0 end
local function log(s) print(string.format("[RecycleToInventory] t=%.2f %s\n", now(), s)) end
local errSeen = {}
local function err(tag, e) if not errSeen[tag] then errSeen[tag] = true; log("ERR " .. tag .. ": " .. tostring(e)) end end

local function loc(o)
  local ok, r = pcall(function() local l = o:K2_GetActorLocation(); return { x = l.X, y = l.Y, z = l.Z } end)
  if ok and r and not (r.x == 0 and r.y == 0 and r.z == 0) then return r end
  return nil
end
local function dist(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2) end

-- authority gate: ROLE_Authority == 3. Unreadable role = treated as NOT authoritative (fail closed).
local roleLogged = false
local function hasAuthority(o)
  local ok, r = pcall(function() return o.Role end)
  if ok and type(r) == "number" then
    if not roleLogged then roleLogged = true; log("role readable, value=" .. r) end
    return r == 3
  end
  if ok and r ~= nil then
    local ok2, n = pcall(function() return tonumber(r) end)
    if ok2 and n then return n == 3 end
  end
  err("authority", "Role unreadable: " .. tostring(r) .. " (inert)")
  return false
end

local function nearestPlayer(l)
  local best, bd
  for _, p in ipairs(FindAllOf("SurvivalPlayerCharacter") or {}) do
    if p:IsValid() then
      local q = loc(p)
      if q then local d = dist(q, l); if not bd or d < bd then bd = d; best = p end end
    end
  end
  return best, bd
end

-- recent refund-like spawns (host-side only)
local recent = {}
local watch, watchSet, lastSnap = {}, {}, -100
local snapshot
NotifyOnNewObject("/Script/Maine.SpawnedItem", function(o)
  local born = now()
  ExecuteWithDelay(150, function()
    ExecuteInGameThread(function()
      local ok, e = pcall(function()
        if not o:IsValid() then return end
        local cls = o:GetClass():GetFName():ToString()
        local mat = cls:match("^BP_World_(.+)_C$")
        if not mat or not MATERIALS[mat] then return end
        if not hasAuthority(o) then return end
        local l = loc(o)
        if not l then return end
        recent[#recent + 1] = { obj = o, loc = l, born = born, cls = cls, claimed = false }
        if #recent > RECENT_CAP then table.remove(recent, 1) end
        snapshot(l)
      end)
      if not ok then err("spawn", e) end
    end)
  end)
end)

local halted = false          -- set after a DUPLICATE RISK: later claims are log only
local diagDone = false
local function stillValid(o)
  local ok, v = pcall(function() return o:IsValid() end)
  return ok and v == true
end

local function diagOnce(p, r)
  if diagDone then return end
  diagDone = true
  pcall(function() log("diag player full=" .. tostring(p:GetFullName()) .. " fname=" .. p:GetFName():ToString()) end)
  pcall(function() log("diag item class=" .. r.obj.Item:GetClass():GetFName():ToString() .. " item=" .. tostring(r.obj.Item)) end)
  local okI, inv = pcall(function() return p.InventoryComponent end)
  if okI and inv then
    local names, n = {}, 0
    local okP, eP = pcall(function()
      inv:GetClass():ForEachProperty(function(prop)
        if n < 80 then n = n + 1; names[n] = prop:GetFName():ToString() end
      end)
    end)
    log("diag InventoryComponent props(" .. n .. ")" .. (okP and "" or " ERR " .. tostring(eP)) .. ": " .. table.concat(names, ","))
  else
    log("diag InventoryComponent unreadable: " .. tostring(inv))
  end
end

-- Fallback when TryPickupItem returned but the item stayed on the ground: add via the player's InventoryComponent.
-- Never destroys anything; if the add reports success yet the ground item survives, halt further grants.
local function fallbackAdd(p, r)
  local okI, inv = pcall(function() return p.InventoryComponent end)
  local okN, cn = pcall(function() return inv:GetClass():GetFName():ToString() end)
  log("fallback: p.InventoryComponent pcall=" .. tostring(okI) .. " class=" .. tostring(okN and cn or nil))
  if not (okI and inv) then
    local okC, c = pcall(function() return p:GetComponentByClass(StaticFindObject("/Script/Maine.InventoryComponent")) end)
    log("fallback: GetComponentByClass pcall=" .. tostring(okC) .. " result=" .. tostring(c))
    if okC and c then inv = c end
  end
  if not inv then log("fallback: no InventoryComponent, ground item kept"); return end
  local okA, can = pcall(function() return inv:CanAddItem(r.obj.Item) end)
  log("fallback: CanAddItem pcall=" .. tostring(okA) .. " -> " .. tostring(can))
  local okD, add = pcall(function() return inv:AddItem(r.obj.Item) end)
  log("fallback: AddItem pcall=" .. tostring(okD) .. " -> " .. tostring(add))
  ExecuteWithDelay(PICKUP_VERIFY_MS, function()
    ExecuteInGameThread(function()
      local still = stillValid(r.obj)
      log(string.format("fallback verify %s: still on ground=%s", r.cls, tostring(still)))
      if still and okD and add then
        log("DUPLICATE RISK: AddItem reported success but ground item still valid; halting grants")
        halted = true
      end
    end)
  end)
end

local function claim(bloc)
  local t = now()
  local list = {}
  for i = #recent, 1, -1 do
    local r = recent[i]
    local okv, valid = pcall(function() return r.obj:IsValid() end)
    if t - r.born > 30 or not (okv and valid) then table.remove(recent, i)
    elseif not r.claimed and t - r.born <= CLAIM_BACK_S and dist(r.loc, bloc) <= CLAIM_RADIUS then
      r.claimed = true; list[#list + 1] = r
    end
  end
  if #list == 0 then return end
  local p, d = nearestPlayer(bloc)
  if not p or d > PLAYER_RADIUS then log("claim: " .. #list .. " items, no player within range (vanilla drop kept)"); return end
  log(string.format("claim: %d items near (%.0f,%.0f,%.0f) -> %s dist=%.0f grant=%s", #list, bloc.x, bloc.y, bloc.z, p:GetFName():ToString(), d, tostring(GRANT)))
  if not GRANT then return end
  if halted then log("claim: halted after DUPLICATE RISK, log only"); return end
  for i, r in ipairs(list) do
    ExecuteWithDelay(i * STAGGER_MS, function()
      ExecuteInGameThread(function()
        local ok, e = pcall(function()
          if halted then log("skip " .. r.cls .. ": halted"); return end
          if not r.obj:IsValid() or not p:IsValid() then return end
          diagOnce(p, r)
          local res = p:TryPickupItem(r.obj.Item, false)
          log(string.format("pickup %s -> %s, still on ground=%s", r.cls, tostring(res), tostring(r.obj:IsValid())))
          ExecuteWithDelay(PICKUP_VERIFY_MS, function()
            ExecuteInGameThread(function()
              local ok2, e2 = pcall(function()
                local still = stillValid(r.obj)
                log(string.format("pickup verify %s: still on ground after %d ms=%s", r.cls, PICKUP_VERIFY_MS, tostring(still)))
                if still and p:IsValid() then fallbackAdd(p, r) end
              end)
              if not ok2 then err("pickup-verify", e2) end
            end)
          end)
        end)
        if not ok then err("pickup", e) end
      end)
    end)
  end
end

-- Building watch: no steady-state scanning. Taken once when a refund-like spawn is accepted (host only: authority
-- captured per building), then a cheap poll checks only those few objects for vanishing.
snapshot = function(sl)
  if now() - lastSnap < SNAP_MIN_S then return end
  lastSnap = now()
  local n = 0
  for _, b in ipairs(FindAllOf("Building") or {}) do
    local ok, e = pcall(function()
      if not b:IsValid() then return end
      local a = b:GetAddress()
      if watchSet[a] then return end
      local bl = loc(b)
      if not bl or dist(bl, sl) > WATCH_RADIUS or #watch >= WATCH_CAP then return end
      watchSet[a] = true
      watch[#watch + 1] = { obj = b, addr = a, loc = bl, auth = hasAuthority(b), since = now() }
      n = n + 1
    end)
    if not ok then err("snapshot", e) end
  end
  log("snapshot: watching " .. #watch .. " buildings (+" .. n .. ")")
end

local busy = false
LoopAsync(POLL_MS, function()
  if #watch == 0 or busy then return false end
  busy = true
  ExecuteInGameThread(function()
    local ok, e = pcall(function()
      local t = now()
      for i = #watch, 1, -1 do
        local w = watch[i]
        local okv, valid = pcall(function() return w.obj:IsValid() end)
        if not (okv and valid) then
          table.remove(watch, i); watchSet[w.addr] = nil
          if w.auth then claim(w.loc) end
        elseif t - w.since > WATCH_TTL_S then
          table.remove(watch, i); watchSet[w.addr] = nil
        end
      end
    end)
    busy = false
    if not ok then err("poll", e) end
  end)
  return false
end)
log("loaded GRANT=" .. tostring(GRANT))
