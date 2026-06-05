MBT = MBT or {}
MBT.Shopkeepers = MBT.Shopkeepers or {}
MBT.Traders = MBT.Traders or {}
MBT.CosmeticVendors = MBT.CosmeticVendors or {}
MBT.CreditVendors = MBT.CreditVendors or {}
MBT.ShopRefreshSeconds = 180

function MBT.IsAutoCollectActive(state)
    return (tonumber(state.autoCollectUntil) or 0) > os.time()
end

function MBT.IsAutoSellActive(state)
    return (tonumber(state.autoSellUntil) or 0) > os.time()
end

function MBT.TrySellResourceDirect(ply, state, resourceId, popupPos)
    local res = MBT.Progression.GetResource(resourceId)
    local amount = tonumber(state.resources[resourceId]) or 0
    if not res or res.sellPrice <= 0 or amount <= 0 then
        return 0
    end

    local payout = amount * res.sellPrice
    state.resources[resourceId] = 0
    MBT.AddCash(state, payout)
    state.totalSoldCash = (state.totalSoldCash or 0) + payout
    state.level = MBT.Progression.GetLevelFromLifetimeCash(state.totalSoldCash)
    if MBT.HandleQuestProgress then
        MBT.HandleQuestProgress(ply, resourceId, amount, payout)
    end
    if popupPos then
        MBT.WorldPopup(ply, popupPos, "+$" .. MBT.FormatNumber(payout), "cash")
    end
    return payout
end

function MBT.ProcessAutoSell(ply, popupPos)
    local state = MBT.GetState(ply)
    if not MBT.IsAutoSellActive(state) then
        return 0
    end

    local total = 0
    for resourceId, _ in pairs(state.resources or {}) do
        total = total + MBT.TrySellResourceDirect(ply, state, resourceId, nil)
    end

    if total > 0 then
        if popupPos then
            MBT.WorldPopup(ply, popupPos, "+$" .. MBT.FormatNumber(total), "cash")
        end
        ply:EmitSound(MBT.Config.Sounds.sell)
        MBT.Notify(ply, "Auto sold goods for $" .. MBT.FormatNumber(total) .. ".", "cash")
        MBT.SendState(ply)
        MBT.SaveState(ply, false)
    end

    return total
end

function MBT.GenerateShopStock()
    local stock = {}

    for _, itemId in ipairs(MBT.Progression.ItemOrder or {}) do
        local item = MBT.Progression.GetItem(itemId)
        if item then
            if (item.level or 1) <= 2 then
                stock[itemId] = math.random(2, 7)
            elseif (item.level or 1) <= 6 then
                stock[itemId] = math.random(1, 4)
            elseif (item.level or 1) <= 12 then
                stock[itemId] = math.random(0, 3)
            else
                stock[itemId] = math.random(0, 2)
            end
        end
    end

    return stock
end

function MBT.EnsureShopStock(ply)
    local state = MBT.GetState(ply)
    if not next(state.shopStock or {}) or (state.shopRefreshAt or 0) <= os.time() then
        state.shopStock = MBT.GenerateShopStock()
        state.shopRefreshAt = os.time() + MBT.ShopRefreshSeconds
        MBT.SendState(ply)
    end
end

function MBT.SpawnShopkeeper()
    local cfg = MBT.GetShopConfig()
    if not cfg then
        return
    end

    for _, ent in ipairs(MBT.Shopkeepers) do
        if IsValid(ent) then
            ent:Remove()
        end
    end
    MBT.Shopkeepers = {}

    local npc = ents.Create("mbt_shopkeeper")
    if not IsValid(npc) then
        return
    end

    npc:SetPos(cfg.npc_pos)
    npc:SetAngles(cfg.npc_ang)
    npc:Spawn()
    npc:SetNWString("MBTVendorKind", "shop")
    table.insert(MBT.Shopkeepers, npc)
end

function MBT.SpawnTrader()
    local cfg = MBT.GetShopConfig()
    if not cfg then
        return
    end

    for _, ent in ipairs(MBT.Traders) do
        if IsValid(ent) then
            ent:Remove()
        end
    end
    MBT.Traders = {}

    local trader = ents.Create("mbt_shopkeeper")
    if not IsValid(trader) then
        return
    end

    trader:SetPos(cfg.trader_npc_pos or (cfg.npc_pos + Vector(120, 0, 0)))
    trader:SetAngles(cfg.npc_ang)
    trader:Spawn()
    trader:SetShopTitle("Trader")
    trader:SetNWString("MBTVendorKind", "trader")
    table.insert(MBT.Traders, trader)
end

function MBT.SpawnCosmeticVendor()
    local cfg = MBT.GetShopConfig()
    if not cfg then
        return
    end

    for _, ent in ipairs(MBT.CosmeticVendors) do
        if IsValid(ent) then
            ent:Remove()
        end
    end
    MBT.CosmeticVendors = {}

    local vendor = ents.Create("mbt_shopkeeper")
    if not IsValid(vendor) then
        return
    end

    vendor:SetPos(cfg.cosmetic_npc_pos or (cfg.npc_pos + Vector(-120, 0, 0)))
    vendor:SetAngles(cfg.npc_ang)
    vendor:Spawn()
    vendor:SetShopTitle("Cosmetics")
    vendor:SetNWString("MBTVendorKind", "cosmetic")
    table.insert(MBT.CosmeticVendors, vendor)
end


function MBT.SpawnCreditVendor()
    local cfg = MBT.GetShopConfig()
    if not cfg then
        return
    end

    for _, ent in ipairs(MBT.CreditVendors) do
        if IsValid(ent) then
            ent:Remove()
        end
    end
    MBT.CreditVendors = {}

    local vendor = ents.Create("mbt_shopkeeper")
    if not IsValid(vendor) then
        return
    end

    vendor:SetPos(cfg.credit_npc_pos or (cfg.npc_pos + Vector(0, -120, 0)))
    vendor:SetAngles(cfg.npc_ang)
    vendor:Spawn()
    vendor:SetShopTitle("Credit Dealer")
    vendor:SetNWString("MBTVendorKind", "credit")
    table.insert(MBT.CreditVendors, vendor)
end

function MBT.TryBuyShopItem(ply, itemId)
    itemId = MBT.SanitizeId(itemId)
    if not itemId or not MBT.RequireVendorAccess(ply, "shop") then
        return false
    end

    return MBT.WithPlayerTransaction(ply, "buy_item:" .. itemId, 0.25, function()
    local state = MBT.GetState(ply)
    local item = MBT.Progression.GetItem(itemId)
    if not item then
        MBT.Notify(ply, "That item does not exist.", "bad")
        return false
    end

    local unlocked, reason = MBT.Progression.IsItemUnlocked(state.level, 0, itemId)
    if not unlocked then
        MBT.Notify(ply, reason, "bad")
        return false
    end

    MBT.EnsureShopStock(ply)
    local stock = tonumber(state.shopStock[itemId]) or 0
    if stock <= 0 then
        MBT.Notify(ply, item.name .. " is out of stock.", "bad")
        return false
    end

    if not MBT.TakeCash(state, item.shopCost) then
        MBT.Notify(ply, "Not enough cash.", "bad")
        return false
    end

    state.shopStock[itemId] = stock - 1
    MBT.SetBackpackCount(state, itemId, MBT.GetBackpackCount(state, itemId) + 1)
    if MBT.AddQuestStat then
        MBT.AddQuestStat(ply, "itemsBought", 1)
    end
    local movedToHotbar = MBT.MoveBackpackToHotbar(ply, itemId)
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    ply:EmitSound(MBT.Config.Sounds.buy)
    if movedToHotbar then
        MBT.Notify(ply, "Bought " .. item.name .. " and moved it to your hotbar.", "good")
    else
        MBT.Notify(ply, "Bought " .. item.name .. " and sent it to your backpack.", "good")
    end
    return true
    end)
end

function MBT.TryBuyShopItemWithCredits(ply, itemId)
    itemId = MBT.SanitizeId(itemId)
    if not itemId or not MBT.RequireVendorAccess(ply, "shop") then
        return false
    end

    return MBT.WithPlayerTransaction(ply, "buy_item_credits:" .. itemId, 0.25, function()
    local state = MBT.GetState(ply)
    local item = MBT.Progression.GetItem(itemId)
    if not item then
        MBT.Notify(ply, "That item does not exist.", "bad")
        return false
    end

    local unlocked, reason = MBT.Progression.IsItemUnlocked(state.level, 0, itemId)
    if not unlocked then
        MBT.Notify(ply, reason, "bad")
        return false
    end

    MBT.EnsureShopStock(ply)
    local stock = tonumber(state.shopStock[itemId]) or 0
    if stock <= 0 then
        MBT.Notify(ply, item.name .. " is out of stock.", "bad")
        return false
    end

    local creditCost = MBT.Progression.GetItemCreditCost(itemId)
    if (state.credits or 0) < creditCost then
        MBT.Notify(ply, "Not enough credits.", "bad")
        return false
    end

    state.credits = (state.credits or 0) - creditCost
    state.shopStock[itemId] = stock - 1
    MBT.SetBackpackCount(state, itemId, MBT.GetBackpackCount(state, itemId) + 1)
    if MBT.AddQuestStat then
        MBT.AddQuestStat(ply, "itemsBought", 1)
    end
    local movedToHotbar = MBT.MoveBackpackToHotbar(ply, itemId)
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    ply:EmitSound(MBT.Config.Sounds.buy)
    timer.Simple(0.08, function()
        if IsValid(ply) then
            ply:EmitSound(MBT.Config.Sounds.quest or "ambient/levels/labs/coinslot1.wav")
        end
    end)
    MBT.WorldPopup(ply, ply:GetPos() + Vector(0, 0, 72), "-" .. creditCost .. " Credits", "quest")
    MBT.Notify(ply, "Credit purchase complete: " .. item.name .. (movedToHotbar and " moved to your hotbar." or " added to your backpack."), "quest")
    return true
    end)
end

function MBT.RefreshShopStock(ply)
    if not MBT.RequireVendorAccess(ply, "shop") then
        return false
    end

    local state = MBT.GetState(ply)
    if (state.shopRefreshAt or 0) > os.time() and next(state.shopStock or {}) then
        MBT.Notify(ply, "Shop stock is not ready to refresh yet.", "bad")
        return false
    end

    state.shopStock = MBT.GenerateShopStock()
    state.shopRefreshAt = os.time() + MBT.ShopRefreshSeconds
    MBT.SendState(ply)
    MBT.Notify(ply, "Shop stock refreshed.", "info")
    return true
end

function MBT.TrySellAllResources(ply)
    if not MBT.RequireVendorAccess(ply, "trader") then
        return false
    end

    return MBT.WithPlayerTransaction(ply, "sell_all", 0.25, function()
    local state = MBT.GetState(ply)
    local soldAnything = false
    local totalCash = 0
    local soldByResource = {}

    for resourceId, amount in pairs(state.resources) do
        amount = tonumber(amount) or 0
        if amount > 0 then
            local res = MBT.Progression.GetResource(resourceId)
            if not res or (res.sellPrice or 0) <= 0 then
                continue
            end
            local payout = amount * res.sellPrice
            totalCash = totalCash + payout
            soldByResource[#soldByResource + 1] = { resourceId = resourceId, amount = amount, payout = payout }
            state.resources[resourceId] = 0
            soldAnything = true
        end
    end

    if not soldAnything then
        MBT.Notify(ply, "You have nothing to sell.", "bad")
        return false
    end

    MBT.AddCash(state, totalCash)
    state.totalSoldCash = (state.totalSoldCash or 0) + totalCash
    state.level = MBT.Progression.GetLevelFromLifetimeCash(state.totalSoldCash)
    if MBT.HandleQuestProgress then
        for _, sale in ipairs(soldByResource) do
            MBT.HandleQuestProgress(ply, sale.resourceId, sale.amount, sale.payout)
        end
    end
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    ply:EmitSound(MBT.Config.Sounds.sell)
    MBT.Notify(ply, "Sold your goods for $" .. MBT.FormatNumber(totalCash) .. ".", "cash")
    MBT.WorldPopup(ply, ply:GetPos() + Vector(0, 0, 72), "+$" .. MBT.FormatNumber(totalCash), "cash")
    return true
    end)
end

function MBT.TrySellSingleResource(ply, resourceId)
    resourceId = MBT.SanitizeId(resourceId)
    if not resourceId or not MBT.RequireVendorAccess(ply, "trader") then
        return false
    end

    return MBT.WithPlayerTransaction(ply, "sell_resource:" .. resourceId, 0.25, function()
    local state = MBT.GetState(ply)
    local amount = tonumber(state.resources[resourceId]) or 0
    if amount <= 0 then
        MBT.Notify(ply, "You have none of that product to sell.", "bad")
        return false
    end

    local res = MBT.Progression.GetResource(resourceId)
    if not res or (res.sellPrice or 0) <= 0 then
        MBT.Notify(ply, "That resource cannot be sold here.", "bad")
        return false
    end
    local payout = amount * res.sellPrice
    state.resources[resourceId] = 0
    MBT.AddCash(state, payout)
    state.totalSoldCash = (state.totalSoldCash or 0) + payout
    state.level = MBT.Progression.GetLevelFromLifetimeCash(state.totalSoldCash)
    if MBT.HandleQuestProgress then
        MBT.HandleQuestProgress(ply, resourceId, amount, payout)
    end
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    ply:EmitSound(MBT.Config.Sounds.sell)
    MBT.Notify(ply, "Sold " .. MBT.FormatNumber(amount) .. " " .. res.name .. " for $" .. MBT.FormatNumber(payout) .. ".", "cash")
    MBT.WorldPopup(ply, ply:GetPos() + Vector(0, 0, 72), "+$" .. MBT.FormatNumber(payout), "cash")
    return true
    end)
end

function MBT.TrySellBackpackItem(ply, itemId)
    itemId = MBT.SanitizeId(itemId)
    if not itemId or not MBT.RequireVendorAccess(ply, "trader") then
        return false
    end

    return MBT.WithPlayerTransaction(ply, "sell_backpack_item:" .. itemId, 0.25, function()
    local state = MBT.GetState(ply)
    local count = MBT.GetBackpackCount(state, itemId)
    if count <= 0 then
        MBT.Notify(ply, "You do not have that item in your backpack.", "bad")
        return false
    end

    local item = MBT.Progression.GetItem(itemId)
    if not item then
        return false
    end

    MBT.SetBackpackCount(state, itemId, 0)
    for slot = 2, MBT.Config.InventoryHotbarSlots do
        local entry = MBT.GetHotbarEntry(state, slot)
        if entry and entry.itemId == itemId then
            state.hotbar[slot] = nil
        end
    end
    local payout = math.floor((item.shopCost or 0) * 0.6) * count
    MBT.AddCash(state, payout)
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    ply:EmitSound(MBT.Config.Sounds.sell)
    MBT.Notify(ply, "Sold " .. MBT.FormatNumber(count) .. " " .. item.name .. " for $" .. MBT.FormatNumber(payout) .. ".", "cash")
    MBT.WorldPopup(ply, ply:GetPos() + Vector(0, 0, 72), "+$" .. MBT.FormatNumber(payout), "cash")
    return true
    end)
end

local function teleportNearVendor(ply, list, fallbackPos)
    local ent = list and list[1]
    if IsValid(ent) then
        ply:SetPos(ent:GetPos() + ent:GetForward() * 90 + Vector(0, 0, 12))
        ply:SetEyeAngles(Angle(0, (ent:GetPos() - ply:GetPos()):Angle().y, 0))
        return true
    end

    if fallbackPos then
        ply:SetPos(fallbackPos + Vector(0, 0, 12))
        return true
    end

    return false
end

function MBT.TeleportToShop(ply)
    local cfg = MBT.GetShopConfig()
    if not cfg then
        return false
    end

    return teleportNearVendor(ply, MBT.Shopkeepers, cfg.shop_tp_pos or (cfg.npc_pos + cfg.npc_ang:Forward() * 90))
end

function MBT.TeleportToTrader(ply)
    local cfg = MBT.GetShopConfig()
    if not cfg then
        return false
    end

    return teleportNearVendor(ply, MBT.Traders, cfg.trader_tp_pos or (cfg.npc_pos + Vector(120, 0, 0) + cfg.npc_ang:Forward() * 90))
end

function MBT.TeleportToCosmetics(ply)
    local cfg = MBT.GetShopConfig()
    if not cfg then
        return false
    end

    return teleportNearVendor(ply, MBT.CosmeticVendors, cfg.cosmetic_tp_pos or (cfg.npc_pos + Vector(-120, 0, 0) + cfg.npc_ang:Forward() * 90))
end

function MBT.TryBuyCosmetics(ply, cosmeticIds)
    if not MBT.RequireVendorAccess(ply, "cosmetic") then
        return false
    end

    return MBT.WithPlayerTransaction(ply, "buy_cosmetics", 0.5, function()
    local state = MBT.GetState(ply)
    if not istable(cosmeticIds) or #cosmeticIds <= 0 then
        MBT.Notify(ply, "Your cart is empty.", "bad")
        return false
    end

    if #cosmeticIds > 20 then
        MBT.Notify(ply, "That cosmetic cart is too large.", "bad")
        return false
    end

    local totalCash = 0
    local totalCredits = 0
    local cart = {}
    local seen = {}
    for _, cosmeticId in ipairs(cosmeticIds) do
        cosmeticId = MBT.SanitizeId(cosmeticId)
        if not cosmeticId or seen[cosmeticId] then
            continue
        end

        seen[cosmeticId] = true
        local cosmetic = MBT.Progression.GetCosmetic(cosmeticId)
        if cosmetic and not state.ownedCosmetics[cosmeticId] then
            cart[#cart + 1] = cosmeticId
            totalCash = totalCash + (cosmetic.cashCost or 0)
            totalCredits = totalCredits + (cosmetic.creditCost or 0)
        end
    end

    if totalCash <= 0 and totalCredits <= 0 then
        MBT.Notify(ply, "You already own those cosmetics.", "bad")
        return false
    end

    if (state.cash or 0) < totalCash then
        MBT.Notify(ply, "Not enough cash for that cart.", "bad")
        return false
    end

    if (state.credits or 0) < totalCredits then
        MBT.Notify(ply, "Not enough credits for that cart.", "bad")
        return false
    end

    state.cash = (state.cash or 0) - totalCash
    state.credits = (state.credits or 0) - totalCredits
    for _, cosmeticId in ipairs(cart) do
        local cosmetic = MBT.Progression.GetCosmetic(cosmeticId)
        if cosmetic then
            state.ownedCosmetics[cosmeticId] = true
            state.equippedCosmetic = cosmeticId
            ply:SetModel(cosmetic.model)
        end
    end
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, "Bought " .. #cart .. " cosmetic item(s).", "good")
    return true
    end)
end

function MBT.TryEquipCosmetic(ply, cosmeticId)
    cosmeticId = MBT.SanitizeId(cosmeticId)
    if not cosmeticId or not MBT.RequireVendorAccess(ply, "cosmetic") then
        return false
    end

    local state = MBT.GetState(ply)
    local cosmetic = MBT.Progression.GetCosmetic(cosmeticId)
    if not cosmetic or not state.ownedCosmetics[cosmeticId] then
        MBT.Notify(ply, "You do not own that cosmetic.", "bad")
        return false
    end

    if state.equippedCosmetic == cosmeticId then
        state.equippedCosmetic = nil
        ply:SetModel("models/player/Group01/male_07.mdl")
        MBT.Notify(ply, "Cosmetic unequipped.", "info")
    else
        state.equippedCosmetic = cosmeticId
        ply:SetModel(cosmetic.model)
        MBT.Notify(ply, "Equipped " .. cosmetic.name .. ".", "good")
    end

    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    return true
end

function MBT.TryBuyCreditBoost(ply, boostId)
    boostId = MBT.SanitizeId(boostId)
    return MBT.WithPlayerTransaction(ply, "credit_boost:" .. tostring(boostId), 0.5, function()
    local state = MBT.GetState(ply)
    local boost = MBT.Progression.GetCreditBoost and MBT.Progression.GetCreditBoost(boostId) or nil
    if not boost then
        MBT.Notify(ply, "That boost does not exist.", "bad")
        return false
    end

    local cost = math.max(0, tonumber(boost.creditCost) or 0)
    if (tonumber(state.credits) or 0) < cost then
        MBT.Notify(ply, "You need " .. cost .. " credits for that boost.", "bad")
        return false
    end

    local amount = math.max(0, tonumber(boost.amount) or 0)
    state.credits = (tonumber(state.credits) or 0) - cost
    local duration = math.max(0, tonumber(boost.durationSeconds) or 0)
    if duration > 0 then
        state.activeTimedBoosts = istable(state.activeTimedBoosts) and state.activeTimedBoosts or {}
        state.activeTimedBoosts[boost.id] = os.time() + duration
    end

    if boost.kind == "production_prestige" then
        state.prestigeProductionBonus = (tonumber(state.prestigeProductionBonus) or 0) + amount
    elseif boost.kind == "production_permanent" then
        state.permanentProductionBonus = (tonumber(state.permanentProductionBonus) or 0) + amount
    elseif boost.kind == "build_speed_prestige" then
        state.prestigeBuildSpeedBonus = math.min(0.75, (tonumber(state.prestigeBuildSpeedBonus) or 0) + amount)
    elseif boost.kind == "crew_hp_permanent" then
        state.permanentCrewHealthBonus = (tonumber(state.permanentCrewHealthBonus) or 0) + amount
    elseif boost.kind == "crew_damage_permanent" then
        state.permanentCrewDamageBonus = (tonumber(state.permanentCrewDamageBonus) or 0) + amount
    elseif boost.kind == "territory_income_permanent" then
        state.permanentTerritoryIncomeBonus = (tonumber(state.permanentTerritoryIncomeBonus) or 0) + amount
    elseif boost.kind == "storage_permanent" then
        state.permanentStorageBonus = (tonumber(state.permanentStorageBonus) or 0) + amount
        for _, machine in ipairs(state.placedMachines or {}) do
            machine.capacityBonus = state.permanentStorageBonus
            if IsValid(machine.entity) then
                machine.entity:SetMaxAmount(MBT.GetMachineCapacity(machine))
            end
        end
    else
        state.credits = state.credits + cost
        MBT.Notify(ply, "That boost is not available yet.", "bad")
        return false
    end

    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    ply:EmitSound(MBT.Config.Sounds.buy)
    timer.Simple(0.08, function()
        if IsValid(ply) then
            ply:EmitSound(MBT.Config.Sounds.quest or "ambient/levels/labs/coinslot1.wav")
        end
    end)
    MBT.WorldPopup(ply, ply:GetPos() + Vector(0, 0, 72), "-" .. cost .. " Credits", "quest")
    MBT.Notify(ply, "Credit boost active: " .. boost.name .. ".", "quest")
    return true
    end)
end

hook.Add("InitPostEntity", "MBT_SpawnShopkeeper", function()
    MBT.SpawnShopkeeper()
    MBT.SpawnTrader()
    MBT.SpawnCosmeticVendor()
    MBT.SpawnCreditVendor()
end)
