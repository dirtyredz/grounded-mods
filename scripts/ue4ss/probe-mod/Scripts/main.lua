-- GroundedProbe: log-only host-safety probe. Touches nothing; only prints to ue4ss\UE4SS.log.
print("[GroundedProbe] loaded\n")
local n = 0
NotifyOnNewObject("/Script/Engine.PlayerController", function(pc)
  n = n + 1
  print(string.format("[GroundedProbe] PlayerController created #%d: %s\n", n, pc:GetFullName()))
end)
