ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "MBT Machine"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "OwnerSid64")
    self:NetworkVar("String", 1, "MachineItemId")
    self:NetworkVar("Int", 0, "MachineId")
    self:NetworkVar("Int", 1, "StoredAmount")
    self:NetworkVar("Int", 2, "MaxAmount")
    self:NetworkVar("Int", 3, "BuildDoneAt")
    self:NetworkVar("Float", 0, "ProgressFraction")
    self:NetworkVar("Bool", 0, "UnderConstruction")
end
