MBT = MBT or {}

function MBT.AssignOrRestorePlot(ply)
    local state = MBT.GetState(ply)
    local savedLot = state.ownedLotId and MBT.GetLotDataById(state.ownedLotId) or nil

    if savedLot then
        MBT.LotOwners[savedLot.id] = ply:SteamID64()
        return true
    end

    for _, lotData in ipairs(MBT.GetMapLotData()) do
        if not MBT.LotOwners[lotData.id] then
            MBT.LotOwners[lotData.id] = ply:SteamID64()
            state.ownedLotId = lotData.id
            state.unlockedChunks = { base = true }
            MBT.Notify(ply, "A home plot was assigned to you.", "good")
            return true
        end
    end

    MBT.Notify(ply, "No free home plots were available on this server.", "bad")
    return false
end

function MBT.GetOwnedLotData(ply)
    local state = MBT.GetState(ply)
    return state and MBT.GetLotDataById(state.ownedLotId) or nil
end

function MBT.TeleportToHomePlot(ply)
    local lotData = MBT.GetOwnedLotData(ply)
    if not lotData then
        MBT.Notify(ply, "You do not own a plot here.", "bad")
        return false
    end

    ply:SetPos(lotData.spawn_pos + Vector(0, 0, 12))
    return true
end

function MBT.GetNextChunk(state)
    local cheapest = nil
    for _, chunk in ipairs(MBT.Config.PlotChunks) do
        if not (state.unlockedChunks and state.unlockedChunks[chunk.id]) then
            if not cheapest or chunk.cost < cheapest.cost then
                cheapest = chunk
            end
        end
    end
    return cheapest
end

function MBT.TryBuyNextChunk(ply)
    return MBT.WithPlayerTransaction(ply, "buy_chunk", 0.35, function()
    local state = MBT.GetState(ply)
    local nextChunk = MBT.GetNextChunk(state)
    if not nextChunk then
        MBT.Notify(ply, "Your plot is fully expanded.", "bad")
        return false
    end

    if not MBT.TakeCash(state, nextChunk.cost) then
        MBT.Notify(ply, "Not enough cash for that land expansion.", "bad")
        return false
    end

    state.unlockedChunks[nextChunk.id] = true
    MBT.SendState(ply)
    MBT.Notify(ply, "Unlocked new plot land for $" .. MBT.FormatNumber(nextChunk.cost) .. ".", "good")
    MBT.SaveState(ply, false)
    return true
    end)
end

function MBT.TryBuyChunkByCell(ply, gx, gy)
    return MBT.WithPlayerTransaction(ply, "buy_chunk", 0.35, function()
    local state = MBT.GetState(ply)
    gx = math.Clamp(math.floor(tonumber(gx) or 0), 1, 255)
    gy = math.Clamp(math.floor(tonumber(gy) or 0), 1, 255)
    local chunk = MBT.GetChunkByCell(gx, gy)
    if not chunk or (state.unlockedChunks and state.unlockedChunks[chunk.id]) then
        return false
    end

    if not MBT.TakeCash(state, chunk.cost) then
        MBT.Notify(ply, "Not enough cash for that land expansion.", "bad")
        return false
    end

    state.unlockedChunks[chunk.id] = true
    MBT.SendState(ply)
    MBT.Notify(ply, "Unlocked " .. chunk.id .. " for $" .. MBT.FormatNumber(chunk.cost) .. ".", "good")
    MBT.SaveState(ply, false)
    return true
    end)
end
