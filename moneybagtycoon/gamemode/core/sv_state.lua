MBT = MBT or {}
MBT.PlayerStates = MBT.PlayerStates or {}
MBT.LotOwners = MBT.LotOwners or {}
MBT.EmptyNotifyUntil = MBT.EmptyNotifyUntil or {}

util.AddNetworkString("mbt_state")
util.AddNetworkString("mbt_notify")
util.AddNetworkString("mbt_action")
util.AddNetworkString("mbt_offline_popup")
util.AddNetworkString("mbt_world_popup")

local function statePath(sid64)
    return string.format("%s/%s.json", MBT.Config.DataFolder, sid64)
end

local function emptyResourceTable()
    return {
        weed_bag = 0,
        premium_weed_bag = 0,
        cash_stack = 0,
        cash_bundle = 0,
        sealed_cash_bundle = 0,
        crew_token = 0,
    }
end

local function defaultBackpack()
    return {
        starter_generator = 1,
        small_weed_pot = 2,
    }
end

local function playerHasStarterKit(state)
    if MBT.GetBackpackCount(state, "starter_generator") > 0 or MBT.GetBackpackCount(state, "small_weed_pot") > 0 then
        return true
    end

    for slot = 4, MBT.Config.InventoryHotbarSlots do
        local entry = MBT.GetHotbarEntry(state, slot)
        if entry and (entry.itemId == "starter_generator" or entry.itemId == "small_weed_pot") and (tonumber(entry.count) or 0) > 0 then
            return true
        end
    end

    for _, machine in ipairs(state.placedMachines or {}) do
        if machine.itemId == "starter_generator" or machine.itemId == "small_weed_pot" then
            return true
        end
    end

    return false
end

local function defaultState(ply)
    return {
        sid64 = ply:SteamID64(),
        cash = MBT.Config.StartingCash,
        credits = MBT.Config.StartingCredits,
        totalSoldCash = 0,
        prestigeLevel = 0,
        level = 1,
        ownedLotId = nil,
        unlockedChunkCount = 1,
        unlockedChunks = { base = true },
        backpack = defaultBackpack(),
        resources = emptyResourceTable(),
        hotbar = {
            [4] = { itemId = "starter_generator", count = 1 },
            [5] = { itemId = "small_weed_pot", count = 2 },
        },
        selectedHotbar = 2,
        placedMachines = {},
        nextMachineId = 0,
        builderCount = MBT.Config.StartingBuilders,
        weaponLevel = 1,
        questStats = {
            soldProducts = 0,
            soldResource_weed_bag = 0,
            soldResource_premium_weed_bag = 0,
            earnedCash = 0,
            machineCollects = 0,
            itemsBought = 0,
            itemsPlaced = 0,
        },
        questClaims = {},
        quests = {
            { template = MBT.Progression.GenerateQuest(1), progress = 0, claimable = false },
            { template = MBT.Progression.GenerateQuest(2), progress = 0, claimable = false },
            { template = MBT.Progression.GenerateQuest(3), progress = 0, claimable = false },
        },
        pendingOfflineRewards = {},
        lastSeenAt = os.time(),
        shopStock = {},
        shopRefreshAt = 0,
        autoCollectUnlocked = false,
        autoCollectEnabled = false,
        autoCollectUntil = 0,
        autoCollectRemainingSeconds = 0,
        autoSellUntil = 0,
        autoSellRemainingSeconds = 0,
        activeTimedBoosts = {},
        activeControlPointId = nil,
        ownedCosmetics = {},
        equippedCosmetic = nil,
        trustedMembers = {},
        organization = nil,
        organizationInvite = nil,
        lastDailyRewardAt = 0,
        permanentProductionBonus = 0,
        prestigeProductionBonus = 0,
        prestigeBuildSpeedBonus = 0,
        permanentCrewHealthBonus = 0,
        permanentCrewDamageBonus = 0,
        permanentTerritoryIncomeBonus = 0,
        permanentStorageBonus = 0,
    }
end

local function ensureTables(state)
    state.backpack = istable(state.backpack) and state.backpack or defaultBackpack()
    state.resources = istable(state.resources) and state.resources or emptyResourceTable()
    state.hotbar = istable(state.hotbar) and state.hotbar or {}
    state.placedMachines = istable(state.placedMachines) and state.placedMachines or {}
    state.pendingOfflineRewards = istable(state.pendingOfflineRewards) and state.pendingOfflineRewards or {}
    state.shopStock = istable(state.shopStock) and state.shopStock or {}
    state.unlockedChunks = istable(state.unlockedChunks) and state.unlockedChunks or { base = true }
    state.ownedCosmetics = istable(state.ownedCosmetics) and state.ownedCosmetics or {}
    state.questStats = istable(state.questStats) and state.questStats or {}
    state.questClaims = istable(state.questClaims) and state.questClaims or {}
    state.quests = istable(state.quests) and state.quests or {
        { template = MBT.Progression.GenerateQuest(1), progress = 0, claimable = false },
        { template = MBT.Progression.GenerateQuest(2), progress = 0, claimable = false },
        { template = MBT.Progression.GenerateQuest(3), progress = 0, claimable = false },
    }
    state.trustedMembers = istable(state.trustedMembers) and state.trustedMembers or {}
    state.activeTimedBoosts = istable(state.activeTimedBoosts) and state.activeTimedBoosts or {}
    state.organization = istable(state.organization) and state.organization or nil
    state.organizationInvite = istable(state.organizationInvite) and state.organizationInvite or nil
    state.lastDailyRewardAt = tonumber(state.lastDailyRewardAt) or 0
    state.weaponLevel = math.max(tonumber(state.weaponLevel) or 1, 1)
    state.permanentProductionBonus = math.max(tonumber(state.permanentProductionBonus) or 0, 0)
    state.prestigeProductionBonus = math.max(tonumber(state.prestigeProductionBonus) or 0, 0)
    state.prestigeBuildSpeedBonus = math.max(tonumber(state.prestigeBuildSpeedBonus) or 0, 0)
    state.permanentCrewHealthBonus = math.max(tonumber(state.permanentCrewHealthBonus) or 0, 0)
    state.permanentCrewDamageBonus = math.max(tonumber(state.permanentCrewDamageBonus) or 0, 0)
    state.permanentTerritoryIncomeBonus = math.max(tonumber(state.permanentTerritoryIncomeBonus) or 0, 0)
    state.permanentStorageBonus = math.max(tonumber(state.permanentStorageBonus) or 0, 0)
    state.prestigeLevel = math.max(tonumber(state.prestigeLevel) or tonumber(state.prestige) or 0, 0)

    for slot = 4, MBT.Config.InventoryHotbarSlots do
        local entry = MBT.NormalizeHotbarEntry(state.hotbar[slot])
        state.hotbar[slot] = entry
    end
    state.hotbar[3] = nil

    state.questStats.soldProducts = tonumber(state.questStats.soldProducts) or 0
    state.questStats.soldResource_weed_bag = tonumber(state.questStats.soldResource_weed_bag) or 0
    state.questStats.soldResource_premium_weed_bag = tonumber(state.questStats.soldResource_premium_weed_bag) or 0
    state.questStats.earnedCash = tonumber(state.questStats.earnedCash) or tonumber(state.totalSoldCash) or 0
    state.questStats.machineCollects = tonumber(state.questStats.machineCollects) or 0
    state.questStats.itemsBought = tonumber(state.questStats.itemsBought) or 0
    state.questStats.itemsPlaced = tonumber(state.questStats.itemsPlaced) or 0
end

function MBT.NormalizeHotbarLayout(state)
    local entries = {}
    for slot = 3, MBT.Config.InventoryHotbarSlots do
        local entry = MBT.GetHotbarEntry(state, slot)
        if entry then
            entries[#entries + 1] = {
                itemId = entry.itemId,
                resourceId = entry.resourceId,
                count = entry.count,
            }
        end
        state.hotbar[slot] = nil
    end

    for index, entry in ipairs(entries) do
        state.hotbar[index + 3] = entry
    end

    if (tonumber(state.selectedHotbar) or 2) > MBT.Config.InventoryHotbarSlots or ((tonumber(state.selectedHotbar) or 2) >= 4 and not MBT.GetHotbarEntry(state, state.selectedHotbar)) then
        state.selectedHotbar = 2
    end
end

function MBT.Notify(ply, text, kind)
    if not IsValid(ply) then
        return
    end

    net.Start("mbt_notify")
    net.WriteString(text or "")
    net.WriteString(kind or "info")
    net.Send(ply)
end

function MBT.WorldPopup(ply, worldPos, text, kind)
    if not IsValid(ply) then
        return
    end

    net.Start("mbt_world_popup")
    net.WriteVector(worldPos)
    net.WriteString(text or "")
    net.WriteString(kind or "good")
    net.Send(ply)
end

function MBT.SendState(ply)
    if not IsValid(ply) then
        return
    end

    local state = MBT.PlayerStates[ply:SteamID64()]
    if not state then
        return
    end

    local previousLevel = tonumber(state.level) or 1
    state.netWorth = MBT.CalculateNetWorth and MBT.CalculateNetWorth(state) or (state.cash or 0)
    state.level = MBT.Progression.GetLevelFromLifetimeCash(state.netWorth)
    if state.MBTLevelNotifyReady and state.level > previousLevel then
        MBT.Notify(ply, "Level up! You reached level " .. MBT.FormatNumber(state.level) .. ".", "quest")
    end
    state.MBTLevelNotifyReady = true
    if MBT.SyncHotbarCounts then
        MBT.SyncHotbarCounts(state)
    end
    state.crewCapacity = MBT.GetCrewCapacity and MBT.GetCrewCapacity(state) or 0
    local prestigeLevel = tonumber(state.prestigeLevel) or 0
    local nextPrestigeTier = MBT.Progression.GetPrestigeTier(prestigeLevel + 1)
    if MBT.SyncQuests then
        MBT.SyncQuests(state)
    end

    local payload = {
        cash = state.cash,
        credits = state.credits,
        totalSoldCash = state.totalSoldCash,
        netWorth = state.netWorth,
        crewCapacity = state.crewCapacity,
        prestigeLevel = tonumber(prestigeLevel) or 0,
        prestigeMultiplier = MBT.Progression.GetPrestigeMultiplier(prestigeLevel),
        nextPrestigeCost = nextPrestigeTier.cost,
        nextPrestigeTitle = nextPrestigeTier.title,
        nextPrestigeBoost = nextPrestigeTier.boost,
        level = state.level,
        ownedLotId = state.ownedLotId,
        unlockedChunkCount = MBT.GetUnlockedChunkCount(state),
        unlockedChunks = state.unlockedChunks,
        backpack = state.backpack,
        resources = state.resources,
        hotbar = state.hotbar,
        selectedHotbar = state.selectedHotbar,
        builderCount = state.builderCount,
        weaponLevel = state.weaponLevel or 1,
        weaponUpgradeCost = MBT.GetWeaponUpgradeCost and MBT.GetWeaponUpgradeCost(state) or 0,
        builderUpgradeCost = MBT.GetBuilderUpgradeCost and MBT.GetBuilderUpgradeCost(state) or 0,
        questStats = state.questStats,
        questClaims = state.questClaims,
        quests = state.quests,
        claimableQuestCount = MBT.GetClaimableQuestCount and MBT.GetClaimableQuestCount(state) or 0,
        backpackSlots = MBT.Progression.GetBackpackSlots(state.level),
        plotChunks = MBT.Config.PlotChunks,
        shopStock = state.shopStock,
        shopRefreshAt = state.shopRefreshAt or 0,
        autoCollectUnlocked = state.autoCollectUnlocked or false,
        autoCollectEnabled = state.autoCollectEnabled or false,
        autoCollectUntil = state.autoCollectUntil or 0,
        autoCollectRemainingSeconds = math.max(0, (tonumber(state.autoCollectUntil) or 0) - os.time()),
        autoSellUntil = state.autoSellUntil or 0,
        autoSellRemainingSeconds = math.max(0, (tonumber(state.autoSellUntil) or 0) - os.time()),
        activeTimedBoosts = state.activeTimedBoosts,
        activeControlPointId = state.activeControlPointId,
        ownedCosmetics = state.ownedCosmetics,
        equippedCosmetic = state.equippedCosmetic,
        trustedMembers = state.trustedMembers,
        organization = state.organization,
        organizationInvite = state.organizationInvite,
        lastDailyRewardAt = state.lastDailyRewardAt or 0,
        permanentProductionBonus = state.permanentProductionBonus or 0,
        prestigeProductionBonus = state.prestigeProductionBonus or 0,
        prestigeBuildSpeedBonus = state.prestigeBuildSpeedBonus or 0,
        permanentCrewHealthBonus = state.permanentCrewHealthBonus or 0,
        permanentCrewDamageBonus = state.permanentCrewDamageBonus or 0,
        permanentTerritoryIncomeBonus = state.permanentTerritoryIncomeBonus or 0,
        permanentStorageBonus = state.permanentStorageBonus or 0,
        placedMachines = {},
    }

    for _, machine in ipairs(state.placedMachines or {}) do
        payload.placedMachines[#payload.placedMachines + 1] = {
            id = machine.id,
            itemId = machine.itemId,
            gx = machine.gx,
            gy = machine.gy,
            stored = machine.stored or 0,
            progress = machine.progress or 0,
            rot = machine.rot or 0,
            buildDoneAt = machine.buildDoneAt or 0,
            capacityBonus = machine.capacityBonus or 0,
        }
    end

    local json = util.TableToJSON(payload)
    local compressed = util.Compress(json)
    net.Start("mbt_state")
    net.WriteUInt(#compressed, 32)
    net.WriteData(compressed, #compressed)
    net.Send(ply)

    ply:SetNWInt("MBT_Cash", state.cash or 0)
    ply:SetNWInt("MBT_NetWorth", state.netWorth or state.cash or 0)
    ply:SetNWInt("MBT_Level", state.level or 1)
    ply:SetNWInt("MBT_Prestige", prestigeLevel)
    ply:SetNWString("MBT_OrgName", state.organization and state.organization.name or "")
    ply:SetNWVector("MBT_OrgColor", state.organization and Vector(state.organization.r or 255, state.organization.g or 226, state.organization.b or 152) or Vector(255, 226, 152))
end

function MBT.SaveState(ply, showToast)
    if not IsValid(ply) then
        return
    end

    local state = MBT.PlayerStates[ply:SteamID64()]
    if not state then
        return
    end

    state.lastSeenAt = os.time()
    local now = os.time()
    local autoCollectRemaining = math.max(0, (tonumber(state.autoCollectUntil) or 0) - now)
    local autoSellRemaining = math.max(0, (tonumber(state.autoSellUntil) or 0) - now)
    local activeTimedBoosts = {}
    for boostId, expiry in pairs(state.activeTimedBoosts or {}) do
        local remaining = math.max(0, (tonumber(expiry) or 0) - now)
        if remaining > 0 then
            activeTimedBoosts[boostId] = remaining
        end
    end
    local netWorth = MBT.CalculateNetWorth and MBT.CalculateNetWorth(state) or (state.cash or 0)
    state.level = MBT.Progression.GetLevelFromLifetimeCash(netWorth)

    local payload = {
        sid64 = state.sid64,
        lastKnownName = ply:Nick(),
        cash = state.cash,
        credits = state.credits,
        totalSoldCash = state.totalSoldCash,
        prestigeLevel = tonumber(state.prestigeLevel) or tonumber(state.prestige) or 0,
        netWorth = netWorth,
        crewCapacity = MBT.GetCrewCapacity and MBT.GetCrewCapacity(state) or 0,
        level = state.level,
        ownedLotId = state.ownedLotId,
        unlockedChunkCount = MBT.GetUnlockedChunkCount(state),
        unlockedChunks = state.unlockedChunks,
        backpack = state.backpack,
        resources = state.resources,
        hotbar = state.hotbar,
        selectedHotbar = state.selectedHotbar,
        builderCount = state.builderCount,
        weaponLevel = state.weaponLevel or 1,
        placedMachines = {},
        nextMachineId = state.nextMachineId,
        questStats = state.questStats,
        questClaims = state.questClaims,
        quests = state.quests,
        pendingOfflineRewards = state.pendingOfflineRewards,
        lastSeenAt = state.lastSeenAt,
        shopStock = state.shopStock,
        shopRefreshAt = state.shopRefreshAt or 0,
        autoCollectUnlocked = state.autoCollectUnlocked or false,
        autoCollectEnabled = state.autoCollectEnabled or false,
        autoCollectUntil = autoCollectRemaining > 0 and (now + autoCollectRemaining) or 0,
        autoCollectRemainingSeconds = autoCollectRemaining,
        autoSellUntil = autoSellRemaining > 0 and (now + autoSellRemaining) or 0,
        autoSellRemainingSeconds = autoSellRemaining,
        activeTimedBoosts = activeTimedBoosts,
        activeControlPointId = state.activeControlPointId,
        ownedCosmetics = state.ownedCosmetics,
        equippedCosmetic = state.equippedCosmetic,
        trustedMembers = state.trustedMembers,
        organization = state.organization,
        organizationInvite = state.organizationInvite,
        lastDailyRewardAt = state.lastDailyRewardAt or 0,
        permanentProductionBonus = state.permanentProductionBonus or 0,
        prestigeProductionBonus = state.prestigeProductionBonus or 0,
        prestigeBuildSpeedBonus = state.prestigeBuildSpeedBonus or 0,
        permanentCrewHealthBonus = state.permanentCrewHealthBonus or 0,
        permanentCrewDamageBonus = state.permanentCrewDamageBonus or 0,
        permanentTerritoryIncomeBonus = state.permanentTerritoryIncomeBonus or 0,
        permanentStorageBonus = state.permanentStorageBonus or 0,
    }

    for _, machine in ipairs(state.placedMachines or {}) do
        payload.placedMachines[#payload.placedMachines + 1] = {
            id = machine.id,
            itemId = machine.itemId,
            gx = machine.gx,
            gy = machine.gy,
            stored = machine.stored or 0,
            progress = machine.progress or 0,
            rot = machine.rot or 0,
            buildDoneAt = machine.buildDoneAt or 0,
            capacityBonus = machine.capacityBonus or 0,
        }
    end

    file.CreateDir(MBT.Config.DataFolder)
    file.Write(statePath(ply:SteamID64()), util.TableToJSON(payload, true))

    if showToast then
        MBT.Notify(ply, "Autosaved.", "save")
    end
end

function MBT.SyncHotbarCounts(state)
    for slot = 4, MBT.Config.InventoryHotbarSlots do
        local entry = MBT.GetHotbarEntry(state, slot)
        if entry and entry.itemId then
            local count = MBT.GetBackpackCount(state, entry.itemId)
            state.hotbar[slot] = count > 0 and { itemId = entry.itemId, count = count } or nil
        elseif entry and entry.resourceId then
            local count = MBT.GetResourceCount(state, entry.resourceId)
            state.hotbar[slot] = count > 0 and { resourceId = entry.resourceId, count = count } or nil
        end
    end
end

function MBT.GetBuilderUpgradeCost(state)
    local builders = math.max(tonumber(state.builderCount) or 1, 1)
    local costs = { 10, 20, 38, 64, 98 }
    return costs[builders] or math.floor(98 + ((builders - 5) ^ 2 * 22))
end

function MBT.TryUpgradeBuilders(ply)
    return MBT.WithPlayerTransaction(ply, "upgrade_builders", 0.5, function()
    local state = MBT.GetState(ply)
    local cost = MBT.GetBuilderUpgradeCost(state)
    if (state.credits or 0) < cost then
        MBT.Notify(ply, "You need " .. cost .. " credits for another builder.", "bad")
        return false
    end

    state.credits = state.credits - cost
    state.builderCount = math.max(tonumber(state.builderCount) or 1, 1) + 1
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, "Builder crew upgraded to " .. state.builderCount .. ".", "good")
    return true
    end)
end

function MBT.GetWeaponUpgradeCost(state)
    return 8 + ((math.max(tonumber(state.weaponLevel) or 1, 1) - 1) * 6)
end

function MBT.TryUpgradeCrewWeapons(ply)
    return MBT.WithPlayerTransaction(ply, "upgrade_weapons", 0.5, function()
    local state = MBT.GetState(ply)
    local cost = MBT.GetWeaponUpgradeCost(state)
    if (state.credits or 0) < cost then
        MBT.Notify(ply, "You need " .. cost .. " credits for the next weapon upgrade.", "bad")
        return false
    end

    state.credits = state.credits - cost
    state.weaponLevel = math.max(tonumber(state.weaponLevel) or 1, 1) + 1
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, "Crew weapons upgraded to tier " .. state.weaponLevel .. ".", "good")
    return true
    end)
end

function MBT.SetBackpackCount(state, itemId, count)
    if count <= 0 then
        state.backpack[itemId] = nil
        return
    end

    state.backpack[itemId] = count
end

function MBT.GetBackpackCount(state, itemId)
    return tonumber(state.backpack[itemId]) or 0
end

function MBT.GetResourceCount(state, resourceId)
    return tonumber(state.resources[resourceId]) or 0
end

function MBT.AddResource(state, resourceId, amount)
    state.resources[resourceId] = MBT.GetResourceCount(state, resourceId) + amount
end

function MBT.TakeResource(state, resourceId, amount)
    local current = MBT.GetResourceCount(state, resourceId)
    if current < amount then
        return false
    end

    state.resources[resourceId] = current - amount
    return true
end

function MBT.AddCash(state, amount)
    local multiplier = MBT.Progression.GetPrestigeMultiplier and MBT.Progression.GetPrestigeMultiplier(state.prestigeLevel) or (1 + ((tonumber(state.prestigeLevel) or 0) * 0.1))
    local productionBoost = math.max(0, (tonumber(state.permanentProductionBonus) or 0) + (tonumber(state.prestigeProductionBonus) or 0))
    state.cash = math.max(0, math.floor((state.cash or 0) + (amount * multiplier * (1 + productionBoost))))
end

function MBT.TryPrestige(ply)
    return MBT.WithPlayerTransaction(ply, "prestige", 1, function()
    local state = MBT.GetState(ply)
    local keptBuilders = math.max(tonumber(state.builderCount) or MBT.Config.StartingBuilders, MBT.Config.StartingBuilders)
    local keptWeaponLevel = math.max(tonumber(state.weaponLevel) or 1, 1)
    local netWorth = MBT.CalculateNetWorth and MBT.CalculateNetWorth(state) or 0
    local nextLevel = (tonumber(state.prestigeLevel) or 0) + 1
    local tier = MBT.Progression.GetPrestigeTier(nextLevel)
    local required = tier.cost
    if netWorth < required then
        MBT.Notify(ply, "Prestige requires $" .. MBT.FormatNumber(required) .. " net worth.", "bad")
        return false
    end

    for _, machine in ipairs(state.placedMachines or {}) do
        if IsValid(machine.entity) then
            machine.entity:Remove()
        end
    end

    local sid64 = ply:SteamID64()
    for _, point in ipairs(ents.FindByClass("mbt_control_point")) do
        if IsValid(point) and point:GetOwnerSid64() == sid64 then
            point:SetOwnerSid64("")
            point:SetOwnerName("Neutral")
            point:SetControlHealth(point:GetControlMaxHealth())
            point:SetGarrisonCount(0)
        end
    end

    for _, unit in ipairs(ents.FindByClass("mbt_crew_unit")) do
        if IsValid(unit) and unit:GetOwnerSid64() == sid64 then
            unit:Remove()
        end
    end

    local keptProductionBonus = math.max(tonumber(state.permanentProductionBonus) or 0, 0)
    local keptCrewHealthBonus = math.max(tonumber(state.permanentCrewHealthBonus) or 0, 0)
    local keptCrewDamageBonus = math.max(tonumber(state.permanentCrewDamageBonus) or 0, 0)
    local keptTerritoryIncomeBonus = math.max(tonumber(state.permanentTerritoryIncomeBonus) or 0, 0)
    local keptStorageBonus = math.max(tonumber(state.permanentStorageBonus) or 0, 0)

    state.prestigeLevel = nextLevel
    state.cash = MBT.Config.StartingCash
    state.totalSoldCash = 0
    state.level = 1
    state.resources = emptyResourceTable()
    state.backpack = defaultBackpack()
    state.hotbar = {
        [4] = { itemId = "starter_generator", count = 1 },
        [5] = { itemId = "small_weed_pot", count = 2 },
    }
    state.placedMachines = {}
    state.nextMachineId = 0
    state.unlockedChunks = { base = true }
    state.builderCount = keptBuilders
    state.weaponLevel = keptWeaponLevel
    state.permanentProductionBonus = keptProductionBonus
    state.prestigeProductionBonus = 0
    state.prestigeBuildSpeedBonus = 0
    state.permanentCrewHealthBonus = keptCrewHealthBonus
    state.permanentCrewDamageBonus = keptCrewDamageBonus
    state.permanentTerritoryIncomeBonus = keptTerritoryIncomeBonus
    state.permanentStorageBonus = keptStorageBonus
    state.activeControlPointId = nil
    state.questStats = {}
    state.questClaims = {}
    state.quests = {}
    MBT.SetBackpackCount(state, "starter_generator", 1)
    MBT.SetBackpackCount(state, "small_weed_pot", 2)
    MBT.BuildOccupiedMap(state)
    MBT.RefreshQuest(ply, false)
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, "Prestige " .. state.prestigeLevel .. " reached: " .. tier.title .. ". Builder and weapon upgrades persisted.", "quest")
    return true
    end)
end

function MBT.TakeCash(state, amount)
    amount = math.floor(amount)
    if (state.cash or 0) < amount then
        return false
    end

    state.cash = state.cash - amount
    return true
end

function MBT.SetSelectedHotbar(ply, slotIndex)
    local state = MBT.PlayerStates[ply:SteamID64()]
    if not state then
        return
    end

    state.selectedHotbar = math.Clamp(tonumber(slotIndex) or 2, 1, MBT.Config.InventoryHotbarSlots)
    MBT.SendState(ply)
end

function MBT.MoveBackpackToHotbar(ply, itemId)
    local state = MBT.PlayerStates[ply:SteamID64()]
    if not state then
        return false, "No state."
    end

    if MBT.GetBackpackCount(state, itemId) <= 0 then
        return false, "Item not in backpack."
    end

    local existingSlot = nil
    for slot = 4, MBT.Config.InventoryHotbarSlots do
        local entry = MBT.GetHotbarEntry(state, slot)
        if entry and entry.itemId == itemId then
            existingSlot = slot
            break
        end
    end

    if existingSlot then
        state.hotbar[existingSlot] = {
            itemId = itemId,
            count = MBT.GetBackpackCount(state, itemId),
        }
        MBT.SetSelectedHotbar(ply, existingSlot)
        return true
    end

    local freeSlot = nil
    for slot = 4, MBT.Config.InventoryHotbarSlots do
        if not MBT.GetHotbarEntry(state, slot) then
            freeSlot = slot
            break
        end
    end

    if not freeSlot then
        return false, "Hotbar is full."
    end

    state.hotbar[freeSlot] = {
        itemId = itemId,
        count = MBT.GetBackpackCount(state, itemId),
    }
    MBT.NormalizeHotbarLayout(state)
    MBT.SetSelectedHotbar(ply, freeSlot)
    return true
end

function MBT.MoveResourceToHotbar(ply, resourceId)
    local state = MBT.PlayerStates[ply:SteamID64()]
    if not state then
        return false, "No state."
    end

    local res = MBT.Progression.GetResource(resourceId)
    if not res then
        return false, "Unknown resource."
    end

    local count = MBT.GetResourceCount(state, resourceId)
    if count <= 0 then
        return false, "Resource not in backpack."
    end

    local existingSlot = nil
    for slot = 4, MBT.Config.InventoryHotbarSlots do
        local entry = MBT.GetHotbarEntry(state, slot)
        if entry and entry.resourceId == resourceId then
            existingSlot = slot
            break
        end
    end

    if existingSlot then
        state.hotbar[existingSlot] = { resourceId = resourceId, count = count }
        MBT.SetSelectedHotbar(ply, existingSlot)
        return true
    end

    local freeSlot = nil
    for slot = 4, MBT.Config.InventoryHotbarSlots do
        if not MBT.GetHotbarEntry(state, slot) then
            freeSlot = slot
            break
        end
    end

    if not freeSlot then
        return false, "Hotbar is full."
    end

    state.hotbar[freeSlot] = { resourceId = resourceId, count = count }
    MBT.NormalizeHotbarLayout(state)
    MBT.SetSelectedHotbar(ply, freeSlot)
    return true
end

function MBT.MoveHotbarToBackpack(ply, slotIndex)
    local state = MBT.PlayerStates[ply:SteamID64()]
    if not state then
        return false, "No state."
    end

    if slotIndex <= 3 then
        return false, "That slot stays equipped."
    end

    local entry = MBT.GetHotbarEntry(state, slotIndex)
    if not entry then
        return false, "Slot is empty."
    end

    state.hotbar[slotIndex] = nil
    MBT.NormalizeHotbarLayout(state)
    MBT.SendState(ply)
    return true
end

function MBT.GetState(ply)
    if not IsValid(ply) then
        return nil
    end

    local sid64 = ply:SteamID64()
    if MBT.PlayerStates[sid64] then
        return MBT.PlayerStates[sid64]
    end

    file.CreateDir(MBT.Config.DataFolder)
    local saved = nil
    if file.Exists(statePath(sid64), "DATA") then
        saved = util.JSONToTable(file.Read(statePath(sid64), "DATA") or "")
    end

    local state = saved or defaultState(ply)
    state.sid64 = sid64
    state.lastKnownName = ply:Nick()
    state.cash = tonumber(state.cash) or MBT.Config.StartingCash
    state.credits = tonumber(state.credits) or MBT.Config.StartingCredits
    state.totalSoldCash = tonumber(state.totalSoldCash) or 0
    state.prestigeLevel = tonumber(state.prestigeLevel) or tonumber(state.prestige) or 0
    state.level = tonumber(state.level) or 1
    state.selectedHotbar = tonumber(state.selectedHotbar) or 2
    state.nextMachineId = tonumber(state.nextMachineId) or 0
    state.builderCount = math.max(tonumber(state.builderCount) or MBT.Config.StartingBuilders, 1)
    state.lastSeenAt = tonumber(state.lastSeenAt) or os.time()
    state.shopRefreshAt = tonumber(state.shopRefreshAt) or 0
    state.autoCollectUnlocked = state.autoCollectUnlocked == true
    state.autoCollectEnabled = state.autoCollectEnabled == true
    local now = os.time()
    local collectRemaining = tonumber(state.autoCollectRemainingSeconds) or 0
    local sellRemaining = tonumber(state.autoSellRemainingSeconds) or 0
    state.autoCollectUntil = collectRemaining > 0 and (now + collectRemaining) or (tonumber(state.autoCollectUntil) or 0)
    state.autoSellUntil = sellRemaining > 0 and (now + sellRemaining) or (tonumber(state.autoSellUntil) or 0)
    state.autoCollectRemainingSeconds = math.max(0, (tonumber(state.autoCollectUntil) or 0) - now)
    state.autoSellRemainingSeconds = math.max(0, (tonumber(state.autoSellUntil) or 0) - now)
    ensureTables(state)
    local restoredTimedBoosts = {}
    for boostId, value in pairs(state.activeTimedBoosts or {}) do
        local numericValue = tonumber(value) or 0
        local remaining = numericValue > now and (numericValue - now) or numericValue
        if remaining > 0 then
            restoredTimedBoosts[boostId] = now + remaining
        end
    end
    state.activeTimedBoosts = restoredTimedBoosts
    if state.quest then
        local oldProgress = tonumber(state.questProgress) or 0
        if istable(state.quest) then
            if state.quest.targetResource and oldProgress > 0 then
                state.questStats["soldResource_" .. state.quest.targetResource] = math.max(tonumber(state.questStats["soldResource_" .. state.quest.targetResource]) or 0, oldProgress)
                state.questStats.soldProducts = math.max(tonumber(state.questStats.soldProducts) or 0, oldProgress)
            elseif state.quest.targetMoney and oldProgress > 0 then
                state.questStats.earnedCash = math.max(tonumber(state.questStats.earnedCash) or 0, oldProgress)
            end
        end
        state.quests = {}
        state.quest = nil
        state.questProgress = nil
    end
    MBT.NormalizeHotbarLayout(state)
    if not playerHasStarterKit(state) then
        MBT.SetBackpackCount(state, "starter_generator", 1)
        MBT.SetBackpackCount(state, "small_weed_pot", 2)
        state.hotbar[4] = { itemId = "starter_generator", count = 1 }
        state.hotbar[5] = { itemId = "small_weed_pot", count = 2 }
    end

    if not MBT.GetHotbarEntry(state, 3) and not MBT.GetHotbarEntry(state, 4) then
        if MBT.GetBackpackCount(state, "starter_generator") > 0 then
            state.hotbar[4] = { itemId = "starter_generator", count = MBT.GetBackpackCount(state, "starter_generator") }
        end
        if MBT.GetBackpackCount(state, "small_weed_pot") > 0 then
            state.hotbar[5] = { itemId = "small_weed_pot", count = MBT.GetBackpackCount(state, "small_weed_pot") }
        end
        MBT.NormalizeHotbarLayout(state)
    end
    if not state.unlockedChunks.base then
        state.unlockedChunks.base = true
    end
    if tonumber(state.unlockedChunkCount) and tonumber(state.unlockedChunkCount) > 1 then
        for index = 1, tonumber(state.unlockedChunkCount) do
            local chunk = MBT.Config.PlotChunks[index]
            if chunk then
                state.unlockedChunks[chunk.id] = true
            end
        end
    end
    MBT.BuildOccupiedMap(state)

    MBT.PlayerStates[sid64] = state
    return state
end

function MBT.SendOfflinePopup(ply, rewards)
    if not IsValid(ply) or not rewards or table.Count(rewards) == 0 then
        return
    end

    net.Start("mbt_offline_popup")
    net.WriteTable(rewards)
    net.Send(ply)
end

hook.Add("PlayerInitialSpawn", "MBT_LoadState", function(ply)
    timer.Simple(0, function()
        if not IsValid(ply) then
            return
        end

        local state = MBT.GetState(ply)
        if MBT.AssignOrRestorePlot then
            MBT.AssignOrRestorePlot(ply)
        end

        if MBT.RespawnMachines then
            MBT.RespawnMachines(ply)
        end

        if MBT.ApplyOfflineProgress then
            MBT.ApplyOfflineProgress(ply, state)
        end

        MBT.SendState(ply)
    end)
end)

hook.Add("PlayerDisconnected", "MBT_SaveOnDisconnect", function(ply)
    MBT.SaveState(ply, false)
end)

hook.Add("ShutDown", "MBT_SaveAll", function()
    for _, ply in ipairs(player.GetAll()) do
        MBT.SaveState(ply, false)
    end
end)

timer.Create("MBT_Autosave", MBT.Config.AutoSaveSeconds, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        MBT.SaveState(ply, true)
    end
end)
