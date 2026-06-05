AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")

include("shared.lua")

function ENT:Initialize()
    local models = {
        "models/Humans/Group03/male_01.mdl",
        "models/Humans/Group03/male_03.mdl",
        "models/Humans/Group03/male_04.mdl",
        "models/Humans/Group03/male_07.mdl",
    }
    self:SetModel(table.Random(models))
    self:PhysicsInit(SOLID_BBOX)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX)
    self:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER)

    local sequence = self:LookupSequence("walk_all")
    if sequence and sequence > 0 then
        self:ResetSequence(sequence)
    end
    self:SetPlaybackRate(1)

end

function ENT:Think()
    self:NextThink(CurTime())
    self:FrameAdvance(FrameTime())
    return true
end

local weaponModels = {
    [1] = { model = "models/weapons/w_pistol.mdl", scale = 0.85 },
    [2] = { model = "models/weapons/w_smg1.mdl", scale = 0.9 },
    [3] = { model = "models/weapons/w_irifle.mdl", scale = 0.92 },
    [4] = { model = "models/weapons/w_shotgun.mdl", scale = 1.0 },
    [5] = { model = "models/weapons/w_physics.mdl", scale = 0.85 },
    [6] = { model = "models/weapons/w_rocket_launcher.mdl", scale = 0.85 },
}

function ENT:SetWeaponTier(tier)
    tier = math.Clamp(math.floor(tonumber(tier) or 1), 1, 6)
    local data = weaponModels[tier] or weaponModels[1]
    if IsValid(self.GunProp) then
        self.GunProp:Remove()
    end

    local gun = ents.Create("prop_dynamic")
    if not IsValid(gun) then
        return
    end

    gun:SetModel(data.model)
    local attachId = self:LookupAttachment("anim_attachment_RH")
    local attach = attachId and self:GetAttachment(attachId) or nil
    gun:SetPos(attach and attach.Pos or (self:GetPos() + self:GetForward() * 8 + self:GetRight() * 6 + Vector(0, 0, 36)))
    gun:SetAngles(attach and attach.Ang or self:GetAngles())
    gun:Spawn()
    gun:SetModelScale(data.scale or 1, 0)
    gun:SetParent(self)
    gun:Fire("SetParentAttachment", "anim_attachment_RH", 0)
    self:DeleteOnRemove(gun)
    self.GunProp = gun
end
