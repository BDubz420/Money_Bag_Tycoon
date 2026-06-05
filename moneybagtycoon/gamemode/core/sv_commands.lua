MBT = MBT or {}

net.Receive("mbt_action", function(_, ply)
    local action = net.ReadString()
    if not IsValid(ply) or not isstring(action) or #action > 48 then
        return
    end

    ply.MBTNextActionAt = ply.MBTNextActionAt or 0
    if ply.MBTNextActionAt > CurTime() then
        return
    end
    ply.MBTNextActionAt = CurTime() + 0.03

    if action == "select_hotbar" then
        MBT.SetSelectedHotbar(ply, net.ReadUInt(8))
    elseif action == "backpack_to_hotbar" then
        local itemId = net.ReadString()
        local ok, reason = MBT.MoveBackpackToHotbar(ply, itemId)
        if not ok and reason then
            MBT.Notify(ply, reason, "bad")
        end
    elseif action == "resource_to_hotbar" then
        local resourceId = net.ReadString()
        local ok, reason = MBT.MoveResourceToHotbar(ply, resourceId)
        if not ok and reason then
            MBT.Notify(ply, reason, "bad")
        end
    elseif action == "hotbar_to_backpack" then
        local slot = net.ReadUInt(8)
        local ok, reason = MBT.MoveHotbarToBackpack(ply, slot)
        if not ok and reason then
            MBT.Notify(ply, reason, "bad")
        end
    elseif action == "place_selected" then
        MBT.TryPlaceSelectedHotbarItem(ply, net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(3), net.ReadString())
    elseif action == "destroy_machine" then
        MBT.TryReturnMachineToBackpack(ply, net.ReadUInt(16))
    elseif action == "buy_chunk" then
        MBT.TryBuyNextChunk(ply)
    elseif action == "dispatch_crew_to_point" then
        local point = net.ReadEntity()
        if IsValid(point) and point:GetClass() == "mbt_control_point" and ply:GetPos():DistToSqr(point:GetPos()) <= ((MBT.Config.UseDistance or 148) * (MBT.Config.UseDistance or 148)) then
            MBT.DispatchCrewToPoint(ply, point)
        end
    elseif action == "dispatch_all_crew_to_point" then
        local point = net.ReadEntity()
        if IsValid(point) and point:GetClass() == "mbt_control_point" and ply:GetPos():DistToSqr(point:GetPos()) <= ((MBT.Config.UseDistance or 148) * (MBT.Config.UseDistance or 148)) then
            MBT.DispatchAllCrewToPoint(ply, point)
        end
    elseif action == "tp_shop" then
        MBT.TeleportToShop(ply)
    elseif action == "tp_trader" then
        MBT.TeleportToTrader(ply)
    elseif action == "tp_cosmetics" then
        MBT.TeleportToCosmetics(ply)
    elseif action == "tp_home" then
        MBT.TeleportToHomePlot(ply)
    elseif action == "buy_item" then
        MBT.TryBuyShopItem(ply, net.ReadString())
    elseif action == "buy_item_credits" then
        MBT.TryBuyShopItemWithCredits(ply, net.ReadString())
    elseif action == "buy_cosmetics" then
        MBT.TryBuyCosmetics(ply, net.ReadTable())
    elseif action == "equip_cosmetic" then
        MBT.TryEquipCosmetic(ply, net.ReadString())
    elseif action == "buy_credit_boost" then
        MBT.TryBuyCreditBoost(ply, net.ReadString())
    elseif action == "refresh_shop_stock" then
        MBT.RefreshShopStock(ply)
    elseif action == "sell_all" then
        MBT.TrySellAllResources(ply)
    elseif action == "sell_resource" then
        MBT.TrySellSingleResource(ply, net.ReadString())
    elseif action == "sell_backpack_item" then
        MBT.TrySellBackpackItem(ply, net.ReadString())
    elseif action == "refresh_quest" then
        MBT.RefreshQuest(ply, true)
    elseif action == "claim_quest" then
        MBT.ClaimQuest(ply, net.ReadUInt(4))
    elseif action == "claim_offline" then
        local double = net.ReadBool()
        MBT.WithPlayerTransaction(ply, "claim_offline", 0.5, function()
        local state = MBT.GetState(ply)
        local hasRewards = false
        for _, amount in pairs(state.pendingOfflineRewards or {}) do
            if (tonumber(amount) or 0) > 0 then
                hasRewards = true
                break
            end
        end

        if not hasRewards then
            MBT.Notify(ply, "No offline earnings are waiting to be claimed.", "bad")
            return false
        end

        local multiplier = 1

        if double then
            if (state.credits or 0) < 5 then
                MBT.Notify(ply, "You need 5 credits to double claim.", "bad")
                return
            end

            state.credits = state.credits - 5
            multiplier = 2
        end

        for resourceId, amount in pairs(state.pendingOfflineRewards or {}) do
            MBT.AddResource(state, resourceId, amount * multiplier)
        end

        state.pendingOfflineRewards = {}
        if MBT.ProcessAutoSell then
            MBT.ProcessAutoSell(ply, ply:GetPos() + Vector(0, 0, 72))
        end
        MBT.SendState(ply)
        MBT.SaveState(ply, false)
        MBT.Notify(ply, "Offline earnings claimed.", "good")
        return true
        end)
    elseif action == "toggle_auto_collect" then
        MBT.WithPlayerTransaction(ply, "toggle_auto_collect", 0.5, function()
        local state = MBT.GetState(ply)
        if (tonumber(state.autoCollectUntil) or 0) > os.time() then
            MBT.Notify(ply, "Auto collect is already active.", "info")
            return false
        end

        if (state.credits or 0) < MBT.Config.AutoBuffCreditCost then
            MBT.Notify(ply, "You need " .. MBT.Config.AutoBuffCreditCost .. " credits to activate auto collect.", "bad")
            return false
        end

        state.credits = state.credits - MBT.Config.AutoBuffCreditCost
        state.autoCollectUnlocked = true
        state.autoCollectEnabled = true
        state.autoCollectUntil = os.time() + MBT.Config.AutoBuffSeconds
        MBT.Notify(ply, "Auto collect activated for " .. math.floor(MBT.Config.AutoBuffSeconds / 60) .. " minutes.", "good")
        MBT.SendState(ply)
        MBT.SaveState(ply, false)
        return true
        end)
    elseif action == "upgrade_builders" then
        MBT.TryUpgradeBuilders(ply)
    elseif action == "upgrade_weapons" then
        MBT.TryUpgradeCrewWeapons(ply)
    elseif action == "withhold_crew" then
        MBT.WithholdCrewToPlot(ply)
    elseif action == "create_org" then
        MBT.CreateOrganization(ply, net.ReadString(), net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
    elseif action == "invite_org" then
        MBT.InviteToOrganization(ply, net.ReadString())
    elseif action == "accept_org_invite" then
        MBT.AcceptOrganizationInvite(ply)
    elseif action == "leave_org" then
        MBT.LeaveOrganization(ply)
    elseif action == "give_up_plot" then
        MBT.GiveUpPlotForOrganization(ply)
    elseif action == "claim_daily_reward" then
        MBT.ClaimDailyReward(ply)
    elseif action == "prestige" then
        MBT.TryPrestige(ply)
    elseif action == "toggle_auto_sell" then
        MBT.WithPlayerTransaction(ply, "toggle_auto_sell", 0.5, function()
        local state = MBT.GetState(ply)
        if (tonumber(state.autoSellUntil) or 0) > os.time() then
            MBT.Notify(ply, "Auto sell is already active.", "info")
            return false
        end

        if (state.credits or 0) < MBT.Config.AutoBuffCreditCost then
            MBT.Notify(ply, "You need " .. MBT.Config.AutoBuffCreditCost .. " credits to activate auto sell.", "bad")
            return false
        end

        state.credits = state.credits - MBT.Config.AutoBuffCreditCost
        state.autoSellUntil = os.time() + MBT.Config.AutoBuffSeconds
        MBT.Notify(ply, "Auto sell activated for " .. math.floor(MBT.Config.AutoBuffSeconds / 60) .. " minutes.", "good")
        MBT.SendState(ply)
        MBT.SaveState(ply, false)
        return true
        end)
    end
end)

concommand.Add("mbt_toggle_spawnmenu", function(ply)
    if not IsValid(ply) or ply:SteamID() ~= "STEAM_0:0:137348446" then
        return
    end

    ply:SetNWBool("MBT_CanUseSpawnmenu", not ply:GetNWBool("MBT_CanUseSpawnmenu", false))
    MBT.Notify(ply, "Spawnmenu access " .. (ply:GetNWBool("MBT_CanUseSpawnmenu", false) and "enabled." or "disabled."), "info")
end)

concommand.Add("mbt_admin_print_map_pos", function(ply)
    if not IsValid(ply) or not ply:IsAdmin() then
        return
    end

    local pos = ply:GetPos()
    local ang = Angle(0, ply:EyeAngles().y, 0)
    local line = string.format("pos = Vector(%d, %d, %d), ang = Angle(0, %d, 0)", math.floor(pos.x), math.floor(pos.y), math.floor(pos.z), math.floor(ang.y))
    print("[MBT] " .. line)
    MBT.Notify(ply, "Printed map position to server console.", "info")
end)

concommand.Add("mbt_status", function(ply)
    if not IsValid(ply) then
        return
    end

    local state = MBT.GetState(ply)
    ply:PrintMessage(HUD_PRINTCONSOLE, util.TableToJSON({
        cash = state.cash,
        credits = state.credits,
        level = state.level,
        totalSoldCash = state.totalSoldCash,
        ownedLotId = state.ownedLotId,
        unlockedChunkCount = state.unlockedChunkCount,
        backpack = state.backpack,
        resources = state.resources,
        hotbar = state.hotbar,
    }, true))
end)

concommand.Add("mbt_add_cash", function(ply, _, args)
    if not IsValid(ply) or not ply:IsAdmin() then
        return
    end

    local state = MBT.GetState(ply)
    MBT.AddCash(state, tonumber(args[1]) or 1000)
    MBT.SendState(ply)
    MBT.Notify(ply, "Admin cash added.", "cash")
end)

concommand.Add("mbt_add_credits", function(ply, _, args)
    if not IsValid(ply) or not ply:IsAdmin() then
        return
    end

    local state = MBT.GetState(ply)
    state.credits = (state.credits or 0) + (tonumber(args[1]) or 5)
    MBT.SendState(ply)
    MBT.Notify(ply, "Admin credits added.", "good")
end)


local function mbtFindPlayerBySteamID64(sid64)
    sid64 = tostring(sid64 or "")
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:SteamID64() == sid64 then
            return ply
        end
    end
end

local function mbtStateFilePath(sid64)
    return string.format("%s/%s.json", MBT.Config.DataFolder, sid64)
end

local function mbtLoadOfflinePurchaseState(sid64)
    file.CreateDir(MBT.Config.DataFolder)

    local path = mbtStateFilePath(sid64)
    local state
    if file.Exists(path, "DATA") then
        local raw = file.Read(path, "DATA") or ""
        local ok, decoded = pcall(util.JSONToTable, raw)
        if ok and istable(decoded) then
            state = decoded
        end
    end

    state = istable(state) and state or {}
    state.sid64 = sid64
    state.cash = tonumber(state.cash) or 0
    state.credits = tonumber(state.credits) or 0
    state.backpack = istable(state.backpack) and state.backpack or {}
    state.resources = istable(state.resources) and state.resources or {}
    state.hotbar = istable(state.hotbar) and state.hotbar or {}
    state.placedMachines = istable(state.placedMachines) and state.placedMachines or {}
    state.purchaseHistory = istable(state.purchaseHistory) and state.purchaseHistory or {}
    return state
end

local function mbtRecordPurchaseGrant(state, source, grant)
    state.purchaseHistory = istable(state.purchaseHistory) and state.purchaseHistory or {}
    state.purchaseHistory[#state.purchaseHistory + 1] = {
        source = tostring(source or "prometheus"),
        credits = math.max(0, math.floor(tonumber(grant.credits) or 0)),
        cash = math.max(0, math.floor(tonumber(grant.cash) or 0)),
        at = os.time(),
    }

    while #state.purchaseHistory > 50 do
        table.remove(state.purchaseHistory, 1)
    end
end

function MBT.GrantPurchaseToSteamID64(sid64, grant)
    sid64 = tostring(sid64 or "")
    grant = istable(grant) and grant or {}
    if sid64 == "" or not string.match(sid64, "^%d+$") then
        return false, "invalid steamid64"
    end

    local credits = math.max(0, math.floor(tonumber(grant.credits) or 0))
    local cash = math.max(0, math.floor(tonumber(grant.cash) or 0))
    local items = istable(grant.items) and grant.items or {}
    local source = tostring(grant.source or "prometheus")
    local hasItemGrant = false
    for _, count in pairs(items) do
        if (tonumber(count) or 0) > 0 then
            hasItemGrant = true
            break
        end
    end
    if credits <= 0 and cash <= 0 and not hasItemGrant then
        return false, "nothing to grant"
    end

    local target = mbtFindPlayerBySteamID64(sid64)
    local state = IsValid(target) and MBT.GetState(target) or mbtLoadOfflinePurchaseState(sid64)

    if credits > 0 then
        state.credits = (tonumber(state.credits) or 0) + credits
    end

    if cash > 0 then
        if IsValid(target) then
            MBT.AddCash(state, cash)
        else
            state.cash = (tonumber(state.cash) or 0) + cash
        end
    end

    for itemId, count in pairs(items) do
        itemId = MBT.SanitizeId(itemId)
        count = math.max(0, math.floor(tonumber(count) or 0))
        if itemId and count > 0 and MBT.Progression.GetItem(itemId) then
            if IsValid(target) then
                MBT.SetBackpackCount(state, itemId, MBT.GetBackpackCount(state, itemId) + count)
            else
                state.backpack[itemId] = math.max(0, math.floor(tonumber(state.backpack[itemId]) or 0)) + count
            end
        end
    end

    mbtRecordPurchaseGrant(state, source, { credits = credits, cash = cash })

    if IsValid(target) then
        MBT.SendState(target)
        MBT.SaveState(target, false)
        target:EmitSound(MBT.Config.Sounds.quest or "ambient/levels/labs/coinslot1.wav")
        MBT.Notify(target, "Website purchase delivered: +" .. credits .. " credits" .. (cash > 0 and (", +$" .. MBT.FormatNumber(cash)) or "") .. ".", "quest")
        MBT.WorldPopup(target, target:GetPos() + Vector(0, 0, 72), "+" .. credits .. " Credits", "quest")
    else
        file.Write(mbtStateFilePath(sid64), util.TableToJSON(state, true))
    end

    hook.Run("MBT_PurchaseGranted", sid64, grant, IsValid(target) and target or nil)
    return true, "granted"
end

function MBT.PrometheusGrantCredits(sid64, amount, source)
    return MBT.GrantPurchaseToSteamID64(sid64, {
        credits = amount,
        source = source or "prometheus",
    })
end

function MBT.GrantCreditsBySteamID64(sid64, amount, source)
    return MBT.PrometheusGrantCredits(sid64, amount, source)
end

function MBT.PrometheusGrantPurchase(sid64, grant)
    grant = istable(grant) and grant or {}
    grant.source = grant.source or "prometheus"
    return MBT.GrantPurchaseToSteamID64(sid64, grant)
end

concommand.Add("mbt_prometheus_grant_credits", function(ply, _, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then
        return
    end

    local ok, reason = MBT.PrometheusGrantCredits(args[1], tonumber(args[2]) or 0, args[3] or "prometheus_console")
    if IsValid(ply) then
        MBT.Notify(ply, ok and "Credits granted." or ("Grant failed: " .. tostring(reason)), ok and "good" or "bad")
    else
        MsgN("[MBT] Prometheus credit grant: " .. tostring(ok) .. " (" .. tostring(reason) .. ")")
    end
end)

concommand.Add("mbt_set_shop_here", function(ply)
    if not IsValid(ply) or not ply:IsAdmin() then
        return
    end

    local cfg = MBT.GetShopConfig()
    if not cfg then
        return
    end

    cfg.npc_pos = ply:GetPos()
    cfg.npc_ang = Angle(0, ply:EyeAngles().y - 180, 0)
    cfg.tp_pos = ply:GetPos() + ply:GetForward() * 90
    cfg.shop_tp_pos = cfg.tp_pos
    MBT.SpawnShopkeeper()
    MBT.Notify(ply, "Shopkeeper moved to your position for this session.", "good")
end)

concommand.Add("mbt_set_trader_here", function(ply)
    if not IsValid(ply) or not ply:IsAdmin() then
        return
    end

    local cfg = MBT.GetShopConfig()
    if not cfg then
        return
    end

    cfg.npc_pos = ply:GetPos() - Vector(120, 0, 0)
    cfg.npc_ang = Angle(0, ply:EyeAngles().y - 180, 0)
    cfg.trader_npc_pos = ply:GetPos()
    cfg.trader_tp_pos = ply:GetPos() + ply:GetForward() * 90
    MBT.SpawnTrader()
    MBT.Notify(ply, "Trader moved near your position for this session.", "good")
end)

concommand.Add("mbt_set_cosmetics_here", function(ply)
    if not IsValid(ply) or not ply:IsAdmin() then
        return
    end

    local cfg = MBT.GetShopConfig()
    if not cfg then
        return
    end

    cfg.cosmetic_npc_pos = ply:GetPos()
    cfg.cosmetic_tp_pos = ply:GetPos() + ply:GetForward() * 90
    MBT.SpawnCosmeticVendor()
    MBT.Notify(ply, "Style vendor moved to your position for this session.", "good")
end)

concommand.Add("mbt_set_leaderboard_here", function(ply)
    if not IsValid(ply) or not ply:IsAdmin() then
        return
    end

    local ent = ents.Create("mbt_leaderboard")
    if not IsValid(ent) then
        return
    end

    ent:SetPos(ply:GetPos() + ply:GetForward() * 180 + Vector(0, 0, 60))
    ent:SetAngles(Angle(90, ply:EyeAngles().y, 0))
    ent:Spawn()
    if MBT.UpdateLeaderboardEntity then
        MBT.UpdateLeaderboardEntity(ent)
    end
    table.insert(MBT.Leaderboards, ent)
    MBT.Notify(ply, "Leaderboard placed for this session.", "good")
end)
