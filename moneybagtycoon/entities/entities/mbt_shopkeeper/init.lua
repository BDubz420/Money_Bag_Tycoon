AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")

include("shared.lua")

function ENT:Initialize()
    local models = {
        "models/Humans/Group01/male_02.mdl",
        "models/Humans/Group01/male_05.mdl",
        "models/Humans/Group01/Female_02.mdl",
    }
    self:SetModel(table.Random(models))
    self:SetHullType(HULL_HUMAN)
    self:SetHullSizeNormal()
    self:SetNPCState(NPC_STATE_SCRIPT)
    self:CapabilitiesAdd(CAP_ANIMATEDFACE + CAP_TURN_HEAD)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX)
    self:SetUseType(SIMPLE_USE)
    self:SetTrigger(true)
    self:SetCollisionGroup(COLLISION_GROUP_WORLD)
    self:SetShopTitle("Shopkeeper")
    self:SetNWBool("MBTShopkeeper", true)
    self:DropToFloor()

    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
        phys:Sleep()
    end

    local sequence = self:LookupSequence("idle_all_01")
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

function ENT:Use(activator)
    if not IsValid(activator) or not activator:IsPlayer() then
        return
    end

    if self:GetNWString("MBTVendorKind", "shop") == "shop" and MBT.EnsureShopStock then
        MBT.EnsureShopStock(activator)
        MBT.SendState(activator)
    end

    net.Start("mbt_action")
    local vendorKind = self:GetNWString("MBTVendorKind", "shop")
    if vendorKind == "trader" then
        net.WriteString("open_trader")
    elseif vendorKind == "cosmetic" then
        net.WriteString("open_cosmetics")
    elseif vendorKind == "credit" then
        net.WriteString("open_credit_shop")
    else
        net.WriteString("open_shop")
    end
    net.Send(activator)
end
