ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "MBT Control Point"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "PointId")
    self:NetworkVar("String", 1, "PointName")
    self:NetworkVar("String", 2, "OwnerSid64")
    self:NetworkVar("String", 3, "OwnerName")
    self:NetworkVar("String", 4, "PerkText")
    self:NetworkVar("String", 5, "OrgName")
    self:NetworkVar("Int", 0, "ControlHealth")
    self:NetworkVar("Int", 1, "ControlMaxHealth")
    self:NetworkVar("Int", 2, "GarrisonCount")
    self:NetworkVar("Vector", 0, "OrgColor")
end
