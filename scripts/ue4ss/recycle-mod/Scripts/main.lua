-- RecycleToInventory v1 (prototype). Host/solo only: every action is gated on the actor having network authority;
-- on a joined client nothing is touched. Failure of any step leaves the vanilla drop on the ground (never deletes items).
-- Evidence (probe 3b, 2026-11-30): a deconstruct spawns the refund SpawnedItems at once, and the Building actors vanish
-- ~4-6 s later; refunds sit within ~500 cm of the vanished Building. So: remember recent refund-like spawns, and when a
-- Building vanishes, hand the matching ones to the nearest player via the game's own TryPickupItem.
local GRANT = true            -- false = log only
local POLL_MS = 500
local CLAIM_BACK_S = 10       -- spawns this recent (s) before the vanish are candidates
local CLAIM_RADIUS = 550      -- cm from the vanished building
local PLAYER_RADIUS = 2500    -- cm: ignore if no player this close
local STAGGER_MS = 150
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
      end)
      if not ok then err("spawn", e) end
    end)
  end)
end)

local function claim(bloc)
  local t = now()
  local list = {}
  for i = #recent, 1, -1 do
    local r = recent[i]
    if t - r.born > 30 or not r.obj:IsValid() then table.remove(recent, i)
    elseif not r.claimed and t - r.born <= CLAIM_BACK_S and dist(r.loc, bloc) <= CLAIM_RADIUS then
      r.claimed = true; list[#list + 1] = r
    end
  end
  if #list == 0 then return end
  local p, d = nearestPlayer(bloc)
  if not p or d > PLAYER_RADIUS then log("claim: " .. #list .. " items, no player within range (vanilla drop kept)"); return end
  log(string.format("claim: %d items near (%.0f,%.0f,%.0f) -> %s dist=%.0f grant=%s", #list, bloc.x, bloc.y, bloc.z, p:GetFName():ToString(), d, tostring(GRANT)))
  if not GRANT then return end
  for i, r in ipairs(list) do
    ExecuteWithDelay(i * STAGGER_MS, function()
      ExecuteInGameThread(function()
        local ok, e = pcall(function()
          if not r.obj:IsValid() or not p:IsValid() then return end
          local res = p:TryPickupItem(r.obj.Item, false)
          log(string.format("pickup %s -> %s, still on ground=%s", r.cls, tostring(res), tostring(r.obj:IsValid())))
        end)
        if not ok then err("pickup", e) end
      end)
    end)
  end
end

-- Building vanish poll (host only: authority captured when first seen)
local known = {}
LoopAsync(POLL_MS, function()
  ExecuteInGameThread(function()
    local ok, e = pcall(function()
      local seen = {}
      for _, b in ipairs(FindAllOf("Building") or {}) do
        if b:IsValid() then
          local a = b:GetAddress()
          seen[a] = true
          if not known[a] then known[a] = { loc = loc(b), auth = hasAuthority(b) } end
        end
      end
      for a, k in pairs(known) do
        if not seen[a] then
          known[a] = nil
          if k.auth and k.loc then claim(k.loc) end
        end
      end
    end)
    if not ok then err("poll", e) end
  end)
  return false
end)
log("loaded GRANT=" .. tostring(GRANT))
