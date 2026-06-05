MBT = MBT or {}

function MBT.CopyVector(v)
    return Vector(v.x, v.y, v.z)
end

function MBT.NormalizeBounds(bounds)
    local a = bounds[1]
    local b = bounds[2]

    return {
        Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z)),
        Vector(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
    }
end

function MBT.GetMapLotData()
    return MBT.Config.LotsByMap[game.GetMap()] or {}
end

function MBT.GetShopConfig()
    return MBT.Config.ShopByMap[game.GetMap()]
end

function MBT.GetLotDataById(lotId)
    for _, lotData in ipairs(MBT.GetMapLotData()) do
        if lotData.id == lotId then
            return lotData
        end
    end

    return nil
end

function MBT.GetLotDataByWorldPos(pos)
    if not isvector(pos) then return nil end
    for _, lotData in ipairs(MBT.GetMapLotData()) do
        local bounds = MBT.NormalizeBounds(lotData.bounds)
        if pos.x >= bounds[1].x and pos.x <= bounds[2].x and pos.y >= bounds[1].y and pos.y <= bounds[2].y then
            return lotData
        end
    end
end

function MBT.GetCellWorldPos(gridOrigin, gx, gy, zOffset)
    local grid = MBT.Config.GridSize
    return Vector(
        gridOrigin.x + ((gx - 1) * grid) + (grid * 0.5),
        gridOrigin.y + ((gy - 1) * grid) + (grid * 0.5),
        gridOrigin.z + (zOffset or 12)
    )
end

function MBT.GetLotSizeInCells(lotData)
    local bounds = MBT.NormalizeBounds(lotData.bounds)
    local grid = MBT.Config.GridSize
    local width = math.floor((bounds[2].x - bounds[1].x) / grid)
    local height = math.floor((bounds[2].y - bounds[1].y) / grid)
    return width, height
end

function MBT.FormatNumber(value)
    local num = math.floor(tonumber(value) or 0)
    local negative = num < 0
    local formatted = tostring(math.abs(num))

    while true do
        formatted, count = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
        if count == 0 then
            break
        end
    end

    if negative then
        formatted = "-" .. formatted
    end

    return formatted
end

function MBT.FormatDuration(seconds)
    local total = math.max(math.ceil(tonumber(seconds) or 0), 0)
    local hours = math.floor(total / 3600)
    local minutes = math.floor((total % 3600) / 60)
    local secs = total % 60

    if hours > 0 then
        return string.format("%dh %dm %ds", hours, minutes, secs)
    elseif minutes > 0 then
        return string.format("%dm %ds", minutes, secs)
    end

    return string.format("%ds", secs)
end

function MBT.NormalizeHotbarEntry(entry)
    if isstring(entry) then
        return {
            itemId = entry,
            count = 1,
        }
    end

    if istable(entry) and entry.resourceId then
        return {
            resourceId = entry.resourceId,
            count = math.max(tonumber(entry.count) or 0, 0),
        }
    end

    if istable(entry) and entry.itemId then
        return {
            itemId = entry.itemId,
            count = math.max(tonumber(entry.count) or 0, 0),
        }
    end

    return nil
end

function MBT.GetHotbarEntry(state, slotIndex)
    if not state or not state.hotbar then
        return nil
    end

    return MBT.NormalizeHotbarEntry(state.hotbar[slotIndex])
end

function MBT.GetHotbarItemId(state, slotIndex)
    local entry = MBT.GetHotbarEntry(state, slotIndex)
    return entry and entry.itemId or nil
end

function MBT.GetHotbarResourceId(state, slotIndex)
    local entry = MBT.GetHotbarEntry(state, slotIndex)
    return entry and entry.resourceId or nil
end

function MBT.GetHotbarStackCount(state, slotIndex)
    local entry = MBT.GetHotbarEntry(state, slotIndex)
    return entry and math.max(tonumber(entry.count) or 0, 0) or 0
end

function MBT.GetFootprintSize(item, rotation)
    if not item or not item.footprint then
        return 0, 0
    end

    local rot = math.abs(math.floor(tonumber(rotation) or 0)) % 4
    if rot % 2 == 1 then
        return item.footprint.h, item.footprint.w
    end

    return item.footprint.w, item.footprint.h
end

function MBT.GetUnlockedChunks(unlockedChunkCount)
    local unlocked = {}
    local count = math.max(tonumber(unlockedChunkCount) or 1, 1)

    for index, chunk in ipairs(MBT.Config.PlotChunks) do
        if index <= count then
            unlocked[#unlocked + 1] = chunk
        end
    end

    return unlocked
end

function MBT.IsCellUnlocked(state, gx, gy)
    local unlockedMap = state.unlockedChunks or { base = true }
    for _, chunk in ipairs(MBT.Config.PlotChunks) do
        if unlockedMap[chunk.id] then
            if gx >= chunk.gx and gx < (chunk.gx + chunk.w) and gy >= chunk.gy and gy < (chunk.gy + chunk.h) then
                return true
            end
        end
    end

    return false
end

function MBT.GetUnlockedChunkCount(state)
    local count = 0
    for _, chunk in ipairs(MBT.Config.PlotChunks) do
        if state.unlockedChunks and state.unlockedChunks[chunk.id] then
            count = count + 1
        end
    end

    return math.max(count, 1)
end

function MBT.GetChunkByCell(gx, gy)
    for _, chunk in ipairs(MBT.Config.PlotChunks) do
        if gx >= chunk.gx and gx < (chunk.gx + chunk.w) and gy >= chunk.gy and gy < (chunk.gy + chunk.h) then
            return chunk
        end
    end

    return nil
end

function MBT.BuildOccupiedMap(state)
    state.occupied = {}

    for _, machine in ipairs(state.placedMachines or {}) do
        local item = MBT.Progression.GetItem(machine.itemId)
        if item then
            local width, height = MBT.GetFootprintSize(item, machine.rot)
            for dx = 0, width - 1 do
                state.occupied[machine.gx + dx] = state.occupied[machine.gx + dx] or {}
                for dy = 0, height - 1 do
                    state.occupied[machine.gx + dx][machine.gy + dy] = true
                end
            end
        end
    end
end

function MBT.CanPlaceRect(state, gx, gy, w, h)
    local lotData = MBT.GetLotDataById(state.ownedLotId)
    if not lotData then
        return false
    end

    local maxW, maxH = MBT.GetLotSizeInCells(lotData)
    if gx < 1 or gy < 1 or gx + w - 1 > maxW or gy + h - 1 > maxH then
        return false
    end

    for dx = 0, w - 1 do
        for dy = 0, h - 1 do
            local tx = gx + dx
            local ty = gy + dy
            if not MBT.IsCellUnlocked(state, tx, ty) then
                return false
            end

            if state.occupied[tx] and state.occupied[tx][ty] then
                return false
            end
        end
    end

    return true
end

function MBT.GetMachineCapacity(machine)
    local item = MBT.Progression.GetItem(machine.itemId)
    local base = item and (tonumber(item.capacity) or 0) or 0
    local bonus = tonumber(machine.capacityBonus) or 0
    return math.max(0, math.floor(base * (1 + bonus)))
end

function MBT.GetMachineStored(machine)
    return math.floor(tonumber(machine.stored) or 0)
end

function MBT.GetMachineProgressFraction(machine)
    local item = MBT.Progression.GetItem(machine.itemId)
    if not item then
        return 0
    end

    local progress = tonumber(machine.progress) or 0
    return math.Clamp(progress / item.growthSeconds, 0, 1)
end

function MBT.CalculateNetWorth(state)
    if not state then
        return 0
    end

    local total = tonumber(state.cash) or 0

    for resourceId, amount in pairs(state.resources or {}) do
        local res = MBT.Progression.GetResource(resourceId)
        if res then
            total = total + ((tonumber(amount) or 0) * (tonumber(res.sellPrice) or 0))
        end
    end

    for itemId, count in pairs(state.backpack or {}) do
        local item = MBT.Progression.GetItem(itemId)
        if item then
            total = total + (math.floor((tonumber(item.shopCost) or 0) * 0.6) * (tonumber(count) or 0))
        end
    end

    for _, machine in ipairs(state.placedMachines or {}) do
        local item = MBT.Progression.GetItem(machine.itemId)
        if item then
            total = total + math.floor((tonumber(item.shopCost) or 0) * 0.75)
            if item.yieldType == "cash" then
                total = total + (tonumber(machine.stored) or 0)
            else
                local res = MBT.Progression.GetResource(item.yieldType)
                total = total + ((tonumber(machine.stored) or 0) * (res and tonumber(res.sellPrice) or 0))
            end
        end
    end

    if SERVER and ents then
        for _, point in ipairs(ents.FindByClass("mbt_control_point")) do
            if IsValid(point) and point:GetOwnerSid64() == state.sid64 then
                total = total + (point:GetPointId() and string.find(point:GetPointId(), "center", 1, true) and 15000 or 5000)
            end
        end
    end

    return math.floor(total)
end

function MBT.GetDeniedSound()
    return MBT.Config.Sounds.denied
end
