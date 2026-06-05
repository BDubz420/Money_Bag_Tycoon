MBT = MBT or {}
MBT.ClientState = MBT.ClientState or {
    cash = 0,
    credits = 0,
    level = 1,
    totalSoldCash = 0,
    ownedLotId = "",
    unlockedChunkCount = 1,
    backpack = {},
    resources = {},
    hotbar = {},
    selectedHotbar = 2,
    backpackSlots = 12,
    builderCount = 1,
    weaponLevel = 1,
    weaponUpgradeCost = 8,
    quests = {},
    claimableQuestCount = 0,
    plotChunks = {},
    placedMachines = {},
    autoCollectUnlocked = false,
    autoCollectEnabled = false,
    autoCollectUntil = 0,
    autoSellUntil = 0,
    organization = nil,
    organizationInvite = nil,
    lastDailyRewardAt = 0,
}

MBT.CursorMode = false
MBT.Notifications = MBT.Notifications or {}
MBT.WorldPopups = MBT.WorldPopups or {}
MBT.PendingOfflineRewards = nil
MBT.PendingDailyReward = nil
MBT._F3WasDown = false
MBT._F4WasDown = false
MBT.ThirdPersonEnabled = false

net.Receive("mbt_state", function()
    local len = net.ReadUInt(32)
    local compressed = net.ReadData(len)
    local json = util.Decompress(compressed)
    local tbl = util.JSONToTable(json or "{}") or {}
    MBT.ClientState = tbl
    if MBT.BuildOccupiedMap then
        MBT.BuildOccupiedMap(MBT.ClientState)
    end

    if MBT.RefreshOpenWindows then
        MBT.RefreshOpenWindows()
    end
end)

net.Receive("mbt_notify", function()
    local now = CurTime()
    MBT._NotifyCooldowns = MBT._NotifyCooldowns or {}
    local text = net.ReadString()
    local kind = net.ReadString()
    local key = kind .. "::" .. text
    if (MBT._NotifyCooldowns[key] or 0) > now then
        return
    end

    MBT._NotifyCooldowns[key] = now + 0.8
    MBT.Notifications[#MBT.Notifications + 1] = {
        text = text,
        kind = kind,
        born = now,
    }
end)

net.Receive("mbt_world_popup", function()
    MBT.WorldPopups[#MBT.WorldPopups + 1] = {
        pos = net.ReadVector(),
        text = net.ReadString(),
        kind = net.ReadString(),
        born = CurTime(),
    }
end)

net.Receive("mbt_offline_popup", function()
    MBT.PendingOfflineRewards = net.ReadTable()
    if MBT.OpenOfflinePopup then
        MBT.OpenOfflinePopup()
    end
end)

net.Receive("mbt_daily_reward", function()
    MBT.PendingDailyReward = {
        text = net.ReadString(),
        label = net.ReadString(),
    }

    if MBT.ShowDailyRewardResult then
        MBT.ShowDailyRewardResult(MBT.PendingDailyReward)
    end
end)

net.Receive("mbt_action", function()
    local action = net.ReadString()
    if action == "open_shop" and MBT.OpenShopWindow then
        MBT.OpenShopWindow()
    elseif action == "open_trader" and MBT.OpenTraderWindow then
        MBT.OpenTraderWindow()
    elseif action == "open_cosmetics" and MBT.OpenCosmeticsWindow then
        MBT.OpenCosmeticsWindow()
    elseif action == "open_credit_shop" and MBT.OpenCreditShopWindow then
        MBT.OpenCreditShopWindow()
    elseif action == "open_territory_menu" and MBT.OpenTerritoryWindow then
        MBT.OpenTerritoryWindow(net.ReadEntity())
    end
end)

hook.Add("Think", "MBT_F3CursorToggle", function()
    local down = input.IsKeyDown(KEY_F3)
    if down and not MBT._F3WasDown then
        MBT.CursorMode = not MBT.CursorMode
        gui.EnableScreenClicker(MBT.CursorMode)
        if MBT.RootUI and IsValid(MBT.RootUI) then
            MBT.RootUI:SetMouseInputEnabled(MBT.CursorMode)
            MBT.RootUI:SetKeyboardInputEnabled(MBT.CursorMode)
        end
    end

    MBT._F3WasDown = down
end)

hook.Add("Think", "MBT_F4ThirdPersonToggle", function()
    local down = input.IsKeyDown(KEY_F4)
    if down and not MBT._F4WasDown then
        MBT.ThirdPersonEnabled = not MBT.ThirdPersonEnabled
    end

    MBT._F4WasDown = down
end)
