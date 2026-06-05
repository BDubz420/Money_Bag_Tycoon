ENT.Type = "ai"
ENT.Base = "base_ai"
ENT.PrintName = "MBT Shopkeeper"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "ShopTitle")
end
