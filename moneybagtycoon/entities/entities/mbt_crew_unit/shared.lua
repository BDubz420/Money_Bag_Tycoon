ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "MBT Crew Unit"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "OwnerSid64")
    self:NetworkVar("String", 1, "CrewName")
    self:NetworkVar("Int", 0, "UnitHealth")
    self:NetworkVar("Int", 1, "UnitMaxHealth")
end
