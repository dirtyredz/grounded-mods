-- RecycleProbe v3b: log-only. Correlates vanished Buildings with SpawnedItem spawns. Touches nothing.
local t0 = os.clock()
local function T() return string.format("%.3f", os.clock() - t0) end
local function log(s) print("[RecycleProbe] t=" .. T() .. " " .. s .. "\n") end
local errSeen = {}
local function err(tag, e) if not errSeen[tag] then errSeen[tag] = true; log("ERR " .. tag .. ": " .. tostring(e)) end end

local function loc(o)
  local ok, r = pcall(function()
    local l = o:K2_GetActorLocation()
    return { x = l.X, y = l.Y, z = l.Z }
  end)
  if ok and r then return r end
  err("loc", r)
  return nil
end
local function fmt(l) return l and string.format("(%.0f,%.0f,%.0f)", l.x, l.y, l.z) or "(?)" end
local function nearest(l)
  if not l then return "?" end
  local ok, r = pcall(function()
    local best, bd
    for _, p in ipairs(FindAllOf("SurvivalPlayerCharacter") or {}) do
      if p:IsValid() then
        local q = p:K2_GetActorLocation()
        local d = math.sqrt((q.X - l.x) ^ 2 + (q.Y - l.y) ^ 2 + (q.Z - l.z) ^ 2)
        if not bd or d < bd then bd = d; best = p:GetFName():ToString() end
      end
    end
    return string.format("%s dist=%.0f", tostring(best), bd or -1)
  end)
  if not ok then err("nearest", r) end
  return ok and r or "?"
end

-- 1) destroy hooks: count classes of every destroyed actor, flag Buildings
local destroyed = {}
local function hookDestroy(path)
  local ok, e = pcall(function()
    RegisterHook(path, function(self)
      local ok2, e2 = pcall(function()
        local o = self:get()
        local cn = o:GetClass():GetFName():ToString()
        local isB = o:IsA("/Script/Maine.Building")
        local key = path:match(":(.+)$") .. ":" .. cn .. (isB and " [Building]" or "")
        destroyed[key] = (destroyed[key] or 0) + 1
        if isB then log("DESTROYED " .. key .. " at " .. fmt(loc(o))) end
      end)
      if not ok2 then err("hook " .. path, e2) end
    end)
  end)
  log("hook " .. path .. " -> " .. (ok and "registered" or ("FAILED " .. tostring(e))))
end
hookDestroy("/Script/Engine.Actor:ReceiveDestroyed")
hookDestroy("/Script/Engine.Actor:ReceiveEndPlay")
hookDestroy("/Script/Engine.Actor:K2_DestroyActor")

-- 2) poll Buildings for vanishing (every 500 ms, on the game thread)
local known, nKnown = {}, 0
LoopAsync(500, function()
  ExecuteInGameThread(function()
    local ok, e = pcall(function()
      local list = FindAllOf("Building") or {}
      local now = {}
      for _, b in ipairs(list) do
        if b:IsValid() then
          local a = b:GetAddress()
          now[a] = true
          if not known[a] then
            known[a] = { name = b:GetClass():GetFName():ToString(), loc = loc(b) }
            nKnown = nKnown + 1
          end
        end
      end
      for a, k in pairs(known) do
        if not now[a] then
          log("VANISHED Building " .. k.name .. " last at " .. fmt(k.loc))
          known[a] = nil; nKnown = nKnown - 1
        end
      end
    end)
    if not ok then err("poll", e) end
  end)
  return false
end)

-- 3) spawns: read location after a short delay
NotifyOnNewObject("/Script/Maine.SpawnedItem", function(o)
  local ok0, cn = pcall(function() return o:GetClass():GetFName():ToString() end)
  local t = T()
  ExecuteWithDelay(150, function()
    ExecuteInGameThread(function()
      local ok, e = pcall(function()
        if not o:IsValid() then log("SPAWN " .. tostring(cn) .. " (gone before read) born=" .. t); return end
        local l = loc(o)
        log("SPAWN " .. tostring(cn) .. " at " .. fmt(l) .. " nearest=" .. nearest(l) .. " born=" .. t)
      end)
      if not ok then err("spawn", e) end
    end)
  end)
end)

-- 4) heartbeat
LoopAsync(10000, function()
  local parts = {}
  for k, v in pairs(destroyed) do parts[#parts + 1] = k .. "=" .. v end
  table.sort(parts)
  log("HEARTBEAT buildings=" .. nKnown .. " destroyed{" .. table.concat(parts, "; ") .. "}")
  destroyed = {}
  return false
end)
log("v3b loaded")
