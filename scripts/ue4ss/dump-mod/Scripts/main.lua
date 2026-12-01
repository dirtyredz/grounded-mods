-- GroundedDump: read-only. At menu, lists UFunctions/UProperties whose names look recycle/deconstruct/refund related,
-- with owning class, function flags and net flags. Prints to ue4ss\UE4SS.log. Touches nothing.
local pat = { "recycl", "deconstr", "refund", "ingredient", "dropitem", "spawnitem", "haul", "carry", "grantitem", "trypickup", "additem", "pickup", "reward" }
local function match(n) n = n:lower(); for _, p in ipairs(pat) do if n:find(p, 1, true) then return true end end return false end
local done = false
ExecuteWithDelay(25000, function()
  if done then return end
  done = true
  ExecuteInGameThread(function()
    print("[GroundedDump] begin\n")
    local nf, np = 0, 0
    ForEachUObject(function(obj)
      local ok, err = pcall(function()
        if not obj:IsValid() then return end
        local cls = obj:GetClass():GetFName():ToString()
        if cls == "Function" then
          local name = obj:GetFName():ToString()
          local full = obj:GetFullName()
          if full:find("/Script/Maine", 1, true) and match(name) then
            local fl = "?"
            pcall(function() fl = string.format("0x%X", obj:GetFunctionFlags()) end)
            print(string.format("[GroundedDump] FN %s flags=%s\n", full, fl)); nf = nf + 1
          end
        elseif cls:find("Property", 1, true) then
          local name = obj:GetFName():ToString()
          local full = obj:GetFullName()
          if full:find("/Script/Maine", 1, true) and match(name) then print("[GroundedDump] PR " .. full .. "\n"); np = np + 1 end
        end
      end)
      if not ok then end
    end)
    print(string.format("[GroundedDump] done fn=%d prop=%d\n", nf, np))
  end)
end)
print("[GroundedDump] armed\n")
