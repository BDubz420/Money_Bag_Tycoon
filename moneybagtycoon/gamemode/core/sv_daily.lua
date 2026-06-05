MBT = MBT or {}

util.AddNetworkString("mbt_daily_reward")

local rewards = {
    { id = "cash_small", label = "Cash Drop", kind = "cash", weight = 42, cash = 1500 },
    { id = "cash_big", label = "Big Cash Drop", kind = "cash", weight = 18, cash = 6500 },
    { id = "credits", label = "Credit Pack", kind = "credits", weight = 16, credits = 3 },
    { id = "builders", label = "Builder Boost", kind = "builder", weight = 6, builders = 1 },
    { id = "generator", label = "Starter Generator", kind = "item", weight = 10, itemId = "starter_generator", count = 1 },
    { id = "weed_pot", label = "Small Weed Pot", kind = "item", weight = 8, itemId = "small_weed_pot", count = 2 },
}

local function pickReward()
    local total = 0
    for _, reward in ipairs(rewards) do
        total = total + (reward.weight or 1)
    end

    local roll = math.Rand(0, total)
    for _, reward in ipairs(rewards) do
        roll = roll - (reward.weight or 1)
        if roll <= 0 then
            return reward
        end
    end

    return rewards[1]
end

local function rewardText(reward)
    if reward.kind == "cash" then
        return "+$" .. MBT.FormatNumber(reward.cash or 0)
    elseif reward.kind == "credits" then
        return "+" .. MBT.FormatNumber(reward.credits or 0) .. " Credits"
    elseif reward.kind == "builder" then
        return "+1 Builder"
    elseif reward.kind == "item" then
        local item = MBT.Progression.GetItem(reward.itemId)
        return "+" .. MBT.FormatNumber(reward.count or 1) .. " " .. (item and item.name or reward.itemId)
    end

    return reward.label or "Reward"
end

function MBT.ClaimDailyReward(ply)
    return MBT.WithPlayerTransaction(ply, "claim_daily_reward", 0.75, function()
    local state = MBT.GetState(ply)
    local now = os.time()
    local waitSeconds = math.max(0, (tonumber(state.lastDailyRewardAt) or 0) + (MBT.Config.DailyRewardSeconds or 86400) - now)
    if waitSeconds > 0 then
        MBT.Notify(ply, "Daily crate ready in " .. (MBT.FormatDuration and MBT.FormatDuration(waitSeconds) or (waitSeconds .. "s")) .. ".", "bad")
        return false
    end

    local reward = pickReward()
    if reward.kind == "cash" then
        MBT.AddCash(state, reward.cash or 0)
    elseif reward.kind == "credits" then
        state.credits = (tonumber(state.credits) or 0) + (reward.credits or 0)
    elseif reward.kind == "builder" then
        state.builderCount = math.max(tonumber(state.builderCount) or 1, 1) + (reward.builders or 1)
    elseif reward.kind == "item" then
        MBT.SetBackpackCount(state, reward.itemId, MBT.GetBackpackCount(state, reward.itemId) + (reward.count or 1))
    end

    state.lastDailyRewardAt = now
    MBT.SendState(ply)
    MBT.SaveState(ply, false)

    local text = rewardText(reward)
    net.Start("mbt_daily_reward")
    net.WriteString(text)
    net.WriteString(reward.label or "Daily Reward")
    net.Send(ply)
    MBT.Notify(ply, "Daily crate opened: " .. text .. ".", "good")
    return true
    end)
end
