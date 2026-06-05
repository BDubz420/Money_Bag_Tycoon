MBT = MBT or {}

local QUEST_SLOT_COUNT = 3

local function getQuestProgress(state, quest)
    if not state or not quest then
        return 0
    end

    local stats = state.questStats or {}
    if quest.stat == "earnedCash" then
        return tonumber(stats.earnedCash) or tonumber(state.totalSoldCash) or 0
    end

    return tonumber(stats[quest.stat or ""]) or 0
end

local function isQuestComplete(state, quest)
    local target = tonumber(quest and (quest.targetCount or quest.targetMoney)) or 0
    return target > 0 and getQuestProgress(state, quest) >= target
end

local function refreshQuestEntryState(state, questEntry)
    local quest = questEntry and questEntry.template
    if not quest then
        return
    end

    questEntry.progress = math.min(tonumber(quest.targetCount or quest.targetMoney) or 0, getQuestProgress(state, quest))
    questEntry.claimable = isQuestComplete(state, quest)
end

function MBT.SyncQuests(state)
    if not state then
        return
    end

    state.quests = istable(state.quests) and state.quests or {}
    local usedLines = {}

    for index = 1, QUEST_SLOT_COUNT do
        local entry = state.quests[index]
        local quest = entry and entry.template
        local lineId = quest and (quest.lineId or quest.id)

        if not quest or not lineId or not MBT.Progression.QuestLines[lineId] or usedLines[lineId] then
            local seed = os.time() + index + math.random(1, 9999)
            quest = MBT.Progression.GenerateQuest(seed, state)
            entry = quest and { template = quest, progress = 0, claimable = false } or nil
            state.quests[index] = entry
        end

        if entry and entry.template then
            usedLines[entry.template.lineId or entry.template.id] = true
            refreshQuestEntryState(state, entry)
        end
    end

    for index = #state.quests, QUEST_SLOT_COUNT + 1, -1 do
        table.remove(state.quests, index)
    end
end

function MBT.GetClaimableQuestCount(state)
    MBT.SyncQuests(state)

    local count = 0
    for _, questEntry in ipairs(state.quests or {}) do
        if questEntry.claimable then
            count = count + 1
        end
    end
    return count
end

function MBT.AddQuestStat(ply, statName, amount)
    local state = MBT.GetState(ply)
    if not state then
        return false
    end

    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then
        return false
    end

    state.questStats = state.questStats or {}
    for _, questEntry in ipairs(state.quests or {}) do
        local quest = questEntry.template
        if quest and quest.stat == statName and not questEntry.claimable then
            state.questStats[statName] = (tonumber(state.questStats[statName]) or 0) + amount
        end
    end
    MBT.SyncQuests(state)
    return true
end

function MBT.RefreshQuest(ply, paidRefresh)
    return MBT.WithPlayerTransaction(ply, "refresh_quest", 0.5, function()
    local state = MBT.GetState(ply)
    if paidRefresh then
        if (state.credits or 0) < 1 then
            MBT.Notify(ply, "You need 1 credit to refresh quests.", "bad")
            return false
        end

        state.credits = state.credits - 1
    end

    state.quests = {}
    for index = 1, QUEST_SLOT_COUNT do
        local quest = MBT.Progression.GenerateQuest(os.time() + math.random(1, 9999) + index, state)
        if quest then
            state.quests[index] = { template = quest, progress = 0, claimable = false }
        end
    end

    MBT.SyncQuests(state)
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, "Quest list refreshed.", "info")
    return true
    end)
end

function MBT.HandleQuestProgress(ply, resourceId, soldAmount, soldCash)
    local state = MBT.GetState(ply)
    if not state then
        return
    end

    soldAmount = math.floor(tonumber(soldAmount) or 0)
    soldCash = math.floor(tonumber(soldCash) or 0)
    if soldAmount <= 0 and soldCash <= 0 then
        return
    end

    state.questStats = state.questStats or {}
    local readyBefore = MBT.GetClaimableQuestCount(state)

    for _, questEntry in ipairs(state.quests or {}) do
        local quest = questEntry.template
        if quest and not questEntry.claimable then
            if soldAmount > 0 and quest.stat == "soldProducts" then
                state.questStats.soldProducts = (tonumber(state.questStats.soldProducts) or 0) + soldAmount
            elseif soldAmount > 0 and quest.stat == ("soldResource_" .. resourceId) then
                state.questStats[quest.stat] = (tonumber(state.questStats[quest.stat]) or 0) + soldAmount
            elseif soldAmount > 0 and resourceId == "premium_weed_bag" and quest.stat == "soldResource_weed_bag" then
                state.questStats.soldResource_weed_bag = (tonumber(state.questStats.soldResource_weed_bag) or 0) + soldAmount
            elseif soldCash > 0 and quest.stat == "earnedCash" then
                state.questStats.earnedCash = (tonumber(state.questStats.earnedCash) or 0) + soldCash
            end
        end
    end

    MBT.SyncQuests(state)
    local readyAfter = MBT.GetClaimableQuestCount(state)
    if readyAfter > readyBefore then
        ply:EmitSound(MBT.Config.Sounds.quest)
        MBT.Notify(ply, "A quest tier is ready to claim.", "quest")
    end
end

function MBT.ClaimQuest(ply, questIndex)
    questIndex = math.Clamp(math.floor(tonumber(questIndex) or 0), 1, 3)
    return MBT.WithPlayerTransaction(ply, "claim_quest:" .. questIndex, 0.5, function()
    local state = MBT.GetState(ply)
    MBT.SyncQuests(state)

    local questEntry = state.quests and state.quests[questIndex]
    if not questEntry or not questEntry.template then
        MBT.Notify(ply, "That quest is not available.", "bad")
        return false
    end

    refreshQuestEntryState(state, questEntry)
    if not questEntry.claimable then
        MBT.Notify(ply, "That quest tier is not ready to claim.", "bad")
        return false
    end

    local quest = questEntry.template
    local lineId = quest.lineId or quest.id
    local tier = tonumber(quest.tier) or 1

    state.questClaims = state.questClaims or {}
    state.questClaims[lineId] = math.max(tonumber(state.questClaims[lineId]) or 0, tier)
    if quest.stat then
        state.questStats = state.questStats or {}
        state.questStats[quest.stat] = 0
    end

    MBT.AddCash(state, quest.rewardCash or 0)
    state.credits = (state.credits or 0) + (quest.rewardCredits or 0)

    local nextQuest = MBT.Progression.BuildQuestEntry(lineId, tier + 1)
    state.quests[questIndex] = nextQuest and { template = nextQuest, progress = 0, claimable = false } or nil
    MBT.SyncQuests(state)

    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    ply:EmitSound(MBT.Config.Sounds.quest or "ambient/levels/labs/coinslot1.wav")
    timer.Simple(0.12, function() if IsValid(ply) then ply:EmitSound("garrysmod/content_downloaded.wav") end end)
    MBT.Notify(ply, "Claimed " .. quest.title .. " reward.", "cash")
    return true
    end)
end
