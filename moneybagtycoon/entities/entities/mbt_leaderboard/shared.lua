ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "MBT Leaderboard"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "BoardTitle")
    self:NetworkVar("String", 1, "BoardData")
end
