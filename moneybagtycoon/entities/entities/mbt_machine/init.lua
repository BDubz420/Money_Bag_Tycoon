AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")

include("shared.lua")

function ENT:Initialize()
    local item = MBT.Progression.GetItem(self:GetMachineItemId())
    self:SetModel(self:GetUnderConstruction() and "models/props_junk/wood_crate001a.mdl" or (item and item.model or "models/props_junk/wood_crate001a.mdl"))
    if item and item.modelScale and not self:GetUnderConstruction() then
        self:SetModelScale(item.modelScale, 0)
    end
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    self:SetUseType(SIMPLE_USE)

    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
        phys:Sleep()
    end
end

function ENT:ApplyConstructionState()
    local item = MBT.Progression.GetItem(self:GetMachineItemId())
    local building = self:GetUnderConstruction()
    self:SetModel(building and "models/props_junk/wood_crate001a.mdl" or (item and item.model or "models/props_junk/wood_crate001a.mdl"))
    self:SetModelScale((not building and item and item.modelScale) or 1, 0)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
        phys:Sleep()
    end
end

function ENT:Use(activator)
    if not IsValid(activator) or not activator:IsPlayer() then
        return
    end

    if activator:SteamID64() ~= self:GetOwnerSid64() then
        if MBT.TryRaidMachine and MBT.TryRaidMachine(activator, self) then
            return
        end

        activator:EmitSound(MBT.Config.Sounds.denied)
        return
    end

    MBT.TryCollectMachine(activator, self:GetMachineId())
end
