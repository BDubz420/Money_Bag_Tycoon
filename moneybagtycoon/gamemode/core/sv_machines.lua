MBT = MBT or {}

local function machineEntityById(state, machineId)
    for _, machine in ipairs(state.placedMachines) do
        if machine.id == machineId then
            return machine
        end
    end

    return nil
end

local function statesShareOrganization(a, b)
    if not a or not b or not istable(a.organization) or not istable(b.organization) then return false end
    return tostring(a.organization.id or a.organization.name or "") ~= "" and tostring(a.organization.id or a.organization.name or "") == tostring(b.organization.id or b.organization.name or "")
end

local function playerBySid64(sid64)
    for _, ply in ipairs(player.GetAll()) do
        if ply:SteamID64() == sid64 then return ply end
    end
end

local function machineEntityByOwnerAndId(ownerSid64, machineId)
    local state = MBT.PlayerStates and MBT.PlayerStates[ownerSid64]
    if not state then
        return nil, nil
    end

    return machineEntityById(state, machineId), state
end

local function findCrewSpawnPos(ply, state, point)
    local lotData = MBT.GetOwnedLotData(ply)
    local fallback = lotData and (lotData.spawn_pos + Vector(0, 0, 12)) or (ply:GetPos() + Vector(0, 0, 12))
    local bestPos = fallback
    local bestDist = math.huge

    for _, machine in ipairs(state.placedMachines or {}) do
        local item = MBT.Progression.GetItem(machine.itemId)
        if item and item.yieldType == "crew_token" and IsValid(machine.entity) and (tonumber(machine.buildDoneAt) or 0) <= os.time() then
            local pos = machine.entity:GetPos() + Vector(0, 0, 18)
            local dist = IsValid(point) and pos:DistToSqr(point:GetPos()) or 0
            if dist < bestDist then
                bestDist = dist
                bestPos = pos
            end
        end
    end

    return bestPos + Vector(math.random(-34, 34), math.random(-34, 34), 0)
end

function MBT.GetCrewSpawnPos(ply, point)
    return findCrewSpawnPos(ply, MBT.GetState(ply), point)
end

function MBT.SpawnMachineEntity(ply, machine)
    local state = MBT.GetState(ply)
    local lotData = MBT.GetLotDataById(state.ownedLotId)
    local item = MBT.Progression.GetItem(machine.itemId)
    if not lotData or not item then
        return nil
    end

    local ent = ents.Create("mbt_machine")
    if not IsValid(ent) then
        return nil
    end

    ent:SetMachineItemId(machine.itemId)
    ent:SetMachineId(machine.id)
    ent:SetOwnerSid64(ply:SteamID64())
    ent:SetUnderConstruction((tonumber(machine.buildDoneAt) or 0) > os.time())
    ent:SetBuildDoneAt(tonumber(machine.buildDoneAt) or 0)
    local width, height = MBT.GetFootprintSize(item, machine.rot)
    local pos = MBT.GetCellWorldPos(lotData.grid_origin, machine.gx, machine.gy, item.zOffset or 10)
    pos = pos + Vector((width - 1) * MBT.Config.GridSize * 0.5, (height - 1) * MBT.Config.GridSize * 0.5, 0)
    ent:SetPos(pos)
    ent:SetAngles(Angle(0, ((machine.rot or 0) * 90) + (tonumber(item.modelYaw) or 0), 0))
    ent:Spawn()
    if ent.ApplyConstructionState then
        ent:ApplyConstructionState()
    end
    ent:SetStoredAmount(MBT.GetMachineStored(machine))
    ent:SetMaxAmount(MBT.GetMachineCapacity(machine))
    ent:SetProgressFraction(MBT.GetMachineProgressFraction(machine))
    ent.MBTMachineOwner = ply:SteamID64()
    machine.entity = ent
    return ent
end

function MBT.RespawnMachines(ply)
    local state = MBT.GetState(ply)
    for _, machine in ipairs(state.placedMachines) do
        if IsValid(machine.entity) then
            machine.entity:Remove()
        end

        machine.entity = nil
        MBT.SpawnMachineEntity(ply, machine)
    end
end

function MBT.GetSelectedItemId(state)
    if (state.selectedHotbar or 1) == 1 then
        return "wrench"
    elseif (state.selectedHotbar or 2) == 2 then
        return nil
    end

    return MBT.GetHotbarItemId(state, state.selectedHotbar)
end

function MBT.TryPlaceSelectedHotbarItem(ply, gx, gy, rot, targetLotId)
    local state = MBT.GetState(ply)
    local targetState = state
    local targetPly = ply
    targetLotId = isstring(targetLotId) and targetLotId ~= "" and targetLotId or state.ownedLotId
    if targetLotId ~= state.ownedLotId then
        local ownerSid64 = MBT.LotOwners and MBT.LotOwners[targetLotId] or nil
        local ownerPly = ownerSid64 and playerBySid64(ownerSid64) or nil
        local ownerState = IsValid(ownerPly) and MBT.GetState(ownerPly) or nil
        if not ownerState or not statesShareOrganization(state, ownerState) then
            MBT.Notify(ply, "You can only build in organization members' plots.", "bad")
            return false
        end
        targetState = ownerState
        targetPly = ownerPly
    end
    local itemId = MBT.GetSelectedItemId(state)
    if not itemId or itemId == "wrench" then
        MBT.Notify(ply, "Select a placeable item first.", "bad")
        return false
    end

    local item = MBT.Progression.GetItem(itemId)
    if not item then
        return false
    end

    local width, height = MBT.GetFootprintSize(item, rot)
    if not MBT.CanPlaceRect(targetState, gx, gy, width, height) then
        MBT.Notify(ply, "That spot is blocked or still locked.", "bad")
        return false
    end

    local activeBuilders = 0
    for _, placed in ipairs(targetState.placedMachines or {}) do
        if (tonumber(placed.buildDoneAt) or 0) > os.time() then
            activeBuilders = activeBuilders + 1
        end
    end

    if activeBuilders >= math.max(tonumber(state.builderCount) or 1, 1) then
        MBT.Notify(ply, "All builders are busy. Upgrade builders with credits or wait for one to finish.", "bad")
        return false
    end

    local slot = state.selectedHotbar
    local entry = MBT.GetHotbarEntry(state, slot)
    if not entry or entry.count <= 0 then
        state.hotbar[slot] = nil
        MBT.SendState(ply)
        return false
    end

    local remaining = entry.count - 1
    if remaining <= 0 then
        state.hotbar[slot] = nil
        MBT.SetBackpackCount(state, itemId, 0)
        state.selectedHotbar = 2
    else
        state.hotbar[slot] = {
            itemId = itemId,
            count = remaining,
        }
        MBT.SetBackpackCount(state, itemId, remaining)
    end

    targetState.nextMachineId = (tonumber(targetState.nextMachineId) or 0) + 1
    local buildSeconds = math.max(0, MBT.Progression.GetBuildSeconds and MBT.Progression.GetBuildSeconds(item) or tonumber(item.buildSeconds) or math.ceil((item.level or 1) * 8))
    local buildSpeedBonus = math.Clamp(tonumber(state.prestigeBuildSpeedBonus) or 0, 0, 0.75)
    if buildSpeedBonus > 0 then
        buildSeconds = math.max(0, math.ceil(buildSeconds * (1 - buildSpeedBonus)))
    end
    if #(targetState.placedMachines or {}) <= 0 then
        buildSeconds = 0
    end

    local machine = {
        id = targetState.nextMachineId,
        itemId = itemId,
        gx = gx,
        gy = gy,
        rot = math.abs(math.floor(tonumber(rot) or 0)) % 4,
        stored = 0,
        progress = 0,
        buildDoneAt = os.time() + buildSeconds,
        capacityBonus = tonumber(state.permanentStorageBonus) or 0,
    }

    table.insert(targetState.placedMachines, machine)
    MBT.BuildOccupiedMap(targetState)
    MBT.SpawnMachineEntity(targetPly, machine)
    if MBT.AddQuestStat then
        MBT.AddQuestStat(ply, "itemsPlaced", 1)
    end
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    if targetPly ~= ply then
        MBT.SendState(targetPly)
        MBT.SaveState(targetPly, false)
        MBT.Notify(targetPly, ply:Nick() .. " placed " .. item.name .. " in your organization plot.", "info")
    end
    ply:EmitSound(MBT.Config.Sounds.place)
    MBT.Notify(ply, buildSeconds <= 0 and (item.name .. " built instantly.") or (item.name .. " construction started."), "good")
    return true
end

function MBT.TryReturnMachineToBackpack(ply, machineId)
    local state = MBT.GetState(ply)
    for index, machine in ipairs(state.placedMachines) do
        if machine.id == machineId then
            local item = MBT.Progression.GetItem(machine.itemId)
            if IsValid(machine.entity) then
                machine.entity:Remove()
            end

            table.remove(state.placedMachines, index)
            local existingSlot = nil
            for slot = 4, MBT.Config.InventoryHotbarSlots do
                local entry = MBT.GetHotbarEntry(state, slot)
                if entry and entry.itemId == machine.itemId then
                    existingSlot = slot
                    state.hotbar[slot] = {
                        itemId = machine.itemId,
                        count = entry.count + 1,
                    }
                    break
                end
            end

            if not existingSlot then
                MBT.SetBackpackCount(state, machine.itemId, MBT.GetBackpackCount(state, machine.itemId) + 1)
            else
                MBT.SetBackpackCount(state, machine.itemId, MBT.GetHotbarStackCount(state, existingSlot))
            end
            MBT.BuildOccupiedMap(state)
            MBT.SendState(ply)
            MBT.SaveState(ply, false)
            ply:EmitSound(MBT.Config.Sounds.destroy)
            MBT.Notify(ply, "Picked up " .. item.name .. ".", "info")
            return true
        end
    end

    return false
end

function MBT.TryCollectMachine(ply, machineId)
    local state = MBT.GetState(ply)
    local machine = machineEntityById(state, machineId)
    if not machine then
        return false
    end

    local item = MBT.Progression.GetItem(machine.itemId)
    if (tonumber(machine.buildDoneAt) or 0) > os.time() then
        MBT.Notify(ply, "That machine is still being built.", "bad")
        return false
    end
    if not item or MBT.GetMachineStored(machine) <= 0 then
        MBT.Notify(ply, "That machine is empty.", "bad")
        return false
    end

    local amount = MBT.GetMachineStored(machine)
    if item.yieldType == "crew_token" then
        local cap = MBT.GetCrewCapacity and MBT.GetCrewCapacity(state) or 0
        local current = tonumber((state.resources or {}).crew_token) or 0
        if cap > 0 then
            amount = math.min(amount, math.max(cap - current, 0))
        end

        if amount <= 0 then
            MBT.Notify(ply, "Your crew is already at capacity.", "bad")
            return false
        end
    end
    machine.stored = 0
    if MBT.AddQuestStat then
        MBT.AddQuestStat(ply, "machineCollects", 1)
    end

    if item.yieldType == "cash" then
        MBT.AddCash(state, amount)
        if IsValid(machine.entity) then
            MBT.WorldPopup(ply, machine.entity:GetPos() + Vector(0, 0, 48), "+$" .. MBT.FormatNumber(amount), "cash")
        end
    else
        MBT.AddResource(state, item.yieldType, amount)
        if IsValid(machine.entity) then
            MBT.WorldPopup(ply, machine.entity:GetPos() + Vector(0, 0, 48), "+" .. MBT.FormatNumber(amount) .. " " .. MBT.Progression.GetResource(item.yieldType).name, "good")
        end
    end

    if IsValid(machine.entity) then
        machine.entity:SetStoredAmount(0)
        machine.entity:SetProgressFraction(0)
        machine.entity.MBTFlashUntil = CurTime() + 0.25
    end

    if MBT.ProcessAutoSell then
        MBT.ProcessAutoSell(ply, IsValid(machine.entity) and (machine.entity:GetPos() + Vector(0, 0, 48)) or (ply:GetPos() + Vector(0, 0, 72)))
    end
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    ply:EmitSound(MBT.Config.Sounds.collect)
    return true
end

function MBT.TryRaidMachine(ply, machineEnt)
    return MBT.WithPlayerTransaction(ply, "raid_machine", 0.5, function()
    if not IsValid(ply) or not IsValid(machineEnt) or machineEnt:GetClass() ~= "mbt_machine" then
        return false
    end

    local ownerSid64 = machineEnt:GetOwnerSid64()
    if ownerSid64 == "" or ownerSid64 == ply:SteamID64() then
        return false
    end

    local now = CurTime()
    if (ply.MBTNextRaidUse or 0) > now then
        MBT.Notify(ply, "You need a moment before raiding again.", "bad")
        return false
    end

    if ply:GetPos():DistToSqr(machineEnt:GetPos()) > (MBT.Config.UseDistance * MBT.Config.UseDistance) then
        return false
    end

    local machine, victimState = machineEntityByOwnerAndId(ownerSid64, machineEnt:GetMachineId())
    if not machine or not victimState then
        MBT.Notify(ply, "That machine is not raidable right now.", "bad")
        return false
    end

    local item = MBT.Progression.GetItem(machine.itemId)
    if not item then
        return false
    end

    if (tonumber(machine.buildDoneAt) or 0) > os.time() then
        MBT.Notify(ply, "That machine is still under construction.", "bad")
        return false
    end

    local stored = MBT.GetMachineStored(machine)
    if stored <= 0 then
        MBT.Notify(ply, "There is nothing stored to raid.", "bad")
        return false
    end

    local raiderState = MBT.GetState(ply)
    local raidCost = math.max(0, tonumber(MBT.Config.RaidCreditCost) or 0)
    if raidCost > 0 and (tonumber(raiderState.credits) or 0) < raidCost then
        MBT.Notify(ply, "You need " .. raidCost .. " credit" .. (raidCost == 1 and "" or "s") .. " to raid another player's machine.", "bad")
        return false
    end

    local stolen = math.max(1, math.floor(stored * (tonumber(MBT.Config.RaidStealFraction) or 0.35)))
    stolen = math.min(stolen, stored)

    if item.yieldType == "cash" then
        machine.stored = stored - stolen
        MBT.AddCash(raiderState, stolen)
        MBT.WorldPopup(ply, machineEnt:GetPos() + Vector(0, 0, 54), "+$" .. MBT.FormatNumber(stolen) .. " raided", "cash")
    else
        if item.yieldType == "crew_token" then
            local cap = MBT.GetCrewCapacity and MBT.GetCrewCapacity(raiderState) or 0
            local current = tonumber((raiderState.resources or {}).crew_token) or 0
            if cap > 0 then
                stolen = math.min(stolen, math.max(cap - current, 0))
            end

            if stolen <= 0 then
                MBT.Notify(ply, "Your crew storage is already full.", "bad")
                return false
            end
        end

        machine.stored = stored - stolen
        MBT.AddResource(raiderState, item.yieldType, stolen)
        local res = MBT.Progression.GetResource(item.yieldType)
        MBT.WorldPopup(ply, machineEnt:GetPos() + Vector(0, 0, 54), "+" .. MBT.FormatNumber(stolen) .. " " .. (res and res.name or item.yieldType) .. " raided", "good")
    end

    if raidCost > 0 then
        raiderState.credits = math.max(0, (tonumber(raiderState.credits) or 0) - raidCost)
    end

    ply.MBTNextRaidUse = now + 8

    machineEnt:SetStoredAmount(MBT.GetMachineStored(machine))
    machineEnt.MBTFlashUntil = CurTime() + 0.35

    MBT.Notify(ply, "Raid successful. Stole " .. MBT.FormatNumber(stolen) .. " from " .. item.name .. ".", "good")

    local victim = nil
    for _, other in ipairs(player.GetAll()) do
        if other:SteamID64() == ownerSid64 then
            victim = other
            break
        end
    end

    if IsValid(victim) then
        MBT.Notify(victim, ply:Nick() .. " raided your " .. item.name .. ".", "bad")
        MBT.SendState(victim)
        MBT.SaveState(victim, false)
    end

    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    ply:EmitSound(MBT.Config.Sounds.collect)
    return true
    end)
end

function MBT.GetUseTargetMachine(ply)
    local state = MBT.GetState(ply)
    local nearest = nil
    local nearestDist = math.huge
    local eyePos = ply:EyePos()
    local aim = ply:GetAimVector()

    for _, machine in ipairs(state.placedMachines) do
        if IsValid(machine.entity) and MBT.GetMachineStored(machine) > 0 then
            local to = machine.entity:WorldSpaceCenter() - eyePos
            local dist = to:Length()
            if dist <= MBT.Config.UseDistance then
                local dot = aim:Dot(to:GetNormalized())
                if dot > 0.75 and dist < nearestDist then
                    nearest = machine
                    nearestDist = dist
                end
            end
        end
    end

    return nearest
end

function MBT.StepMachine(machine, seconds)
    local item = MBT.Progression.GetItem(machine.itemId)
    if not item then
        return {}
    end

    if item.decorative then
        machine.progress = 0
        machine.stored = 0
        return {}
    end

    if (tonumber(machine.buildDoneAt) or 0) > os.time() then
        return {}
    end

    local rewards = {}
    local stored = MBT.GetMachineStored(machine)
    local progress = tonumber(machine.progress) or 0
    local remaining = math.max(0, seconds)

    local capacity = MBT.GetMachineCapacity(machine)
    while remaining > 0 and stored < capacity do
        local needed = item.growthSeconds - progress
        local step = math.min(remaining, needed)
        progress = progress + step
        remaining = remaining - step

        if progress >= item.growthSeconds then
            progress = 0
            local add = math.min(item.yieldAmount, capacity - stored)
            stored = stored + add
            if item.yieldType ~= "cash" then
                rewards[item.yieldType] = (rewards[item.yieldType] or 0) + add
            end
        end
    end

    machine.progress = progress
    machine.stored = stored
    return rewards
end

local function crewProductionBlocked(state, machine, item)
    if not item or item.yieldType ~= "crew_token" then
        return false
    end

    local cap = MBT.GetCrewCapacity and MBT.GetCrewCapacity(state) or 0
    if cap <= 0 then return false end

    local ready = tonumber((state.resources or {}).crew_token) or 0
    local stored = MBT.GetMachineStored(machine)
    return (ready + stored) >= cap
end

function MBT.ApplyOfflineProgress(ply, state)
    local now = os.time()
    local elapsed = math.max(0, now - (state.lastSeenAt or now))
    local maxSeconds = MBT.Config.OfflineHoursCap * 3600
    elapsed = math.min(elapsed, maxSeconds)

    if elapsed <= 10 then
        return
    end

    local rewards = {}
    for _, machine in ipairs(state.placedMachines) do
        local gained = MBT.StepMachine(machine, elapsed)
        for resourceId, amount in pairs(gained) do
            rewards[resourceId] = (rewards[resourceId] or 0) + amount
        end
    end

    state.pendingOfflineRewards = rewards
    state.lastSeenAt = now

    for _, machine in ipairs(state.placedMachines) do
        if IsValid(machine.entity) then
            machine.entity:SetStoredAmount(MBT.GetMachineStored(machine))
            machine.entity:SetProgressFraction(MBT.GetMachineProgressFraction(machine))
        end
    end

    MBT.SendOfflinePopup(ply, rewards)
end

hook.Add("KeyPress", "MBT_UseCollect", function(ply, key)
    if key ~= IN_USE then
        return
    end

    local state = MBT.GetState(ply)
    if not state or not state.ownedLotId then
        return
    end

    local machine = MBT.GetUseTargetMachine(ply)
    if machine then
        MBT.TryCollectMachine(ply, machine.id)
        return
    end

    local lotData = MBT.GetOwnedLotData(ply)
    if not lotData then
        return
    end

end)

hook.Add("PlayerButtonDown", "MBT_FExpandChunk", function(ply, button)
    if button ~= KEY_F then
        return
    end

    local state = MBT.GetState(ply)
    if not state or not state.ownedLotId then
        return
    end

    local lotData = MBT.GetOwnedLotData(ply)
    if not lotData then
        return
    end

    local tr = ply:GetEyeTrace()
    local localPos = tr.HitPos - lotData.grid_origin
    local gx = math.floor(localPos.x / MBT.Config.GridSize) + 1
    local gy = math.floor(localPos.y / MBT.Config.GridSize) + 1
    if gx >= 1 and gy >= 1 then
        MBT.TryBuyChunkByCell(ply, gx, gy)
    end
end)

hook.Add("PlayerUse", "MBT_SuppressEmptyMachineSpam", function(ply, ent)
    if not IsValid(ent) or ent:GetClass() ~= "mbt_machine" then
        return
    end

    if ent:GetStoredAmount() <= 0 then
        local sid64 = ply:SteamID64()
        local now = CurTime()
        if (MBT.EmptyNotifyUntil[sid64] or 0) > now then
            return false
        end

        MBT.EmptyNotifyUntil[sid64] = now + 1.2
        return false
    end
end)

timer.Create("MBT_MachineTick", 1, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        local state = MBT.GetState(ply)
        local changed = false

        for _, machine in ipairs(state.placedMachines) do
            local before = MBT.GetMachineStored(machine)
            local item = MBT.Progression.GetItem(machine.itemId)
            if crewProductionBlocked(state, machine, item) then
                machine.progress = 0
            else
                MBT.StepMachine(machine, 1)
            end
            if before ~= MBT.GetMachineStored(machine) or (tonumber(machine.progress) or 0) > 0 then
                changed = true
            end

            if MBT.GetMachineStored(machine) > before then
                local item = MBT.Progression.GetItem(machine.itemId)
                if item and item.yieldType == "crew_token" and state.activeControlPointId and MBT.GetMachineStored(machine) > 0 then
                    local point = MBT.GetControlPointById and MBT.GetControlPointById(state.activeControlPointId) or nil
                    if IsValid(point) then
                        local cap = MBT.GetCrewCapacity and MBT.GetCrewCapacity(state) or 0
                        local current = tonumber((state.resources or {}).crew_token) or 0
                        local add = MBT.GetMachineStored(machine)
                        if cap > 0 then
                            add = math.min(add, math.max(cap - current, 0))
                        end
                        if add > 0 then
                            MBT.AddResource(state, "crew_token", add)
                        end
                        machine.stored = 0
                        if add > 0 then
                            MBT.SendCrewUnitToPoint(ply, point)
                        end
                        changed = true
                    end
                end
            end

            if (tonumber(machine.buildDoneAt) or 0) > 0 and machine.buildDoneAt <= os.time() then
                machine.buildDoneAt = 0
                local finishedItem = MBT.Progression.GetItem(machine.itemId)
                if IsValid(machine.entity) then
                    machine.entity:SetUnderConstruction(false)
                    machine.entity:SetBuildDoneAt(0)
                    if machine.entity.ApplyConstructionState then
                        machine.entity:ApplyConstructionState()
                    end
                end
                if finishedItem then
                    MBT.Notify(ply, finishedItem.name .. " finished building.", "good")
                end
                changed = true
            end

            if MBT.IsAutoCollectActive and MBT.IsAutoCollectActive(state) and MBT.GetMachineStored(machine) > 0 then
                local item = MBT.Progression.GetItem(machine.itemId)
                local amount = MBT.GetMachineStored(machine)
                machine.stored = 0
                machine.progress = 0
                if MBT.AddQuestStat then
                    MBT.AddQuestStat(ply, "machineCollects", 1)
                end
                if item and item.yieldType == "cash" then
                    MBT.AddCash(state, amount)
                elseif item then
                    MBT.AddResource(state, item.yieldType, amount)
                end
                changed = true
            end

            if IsValid(machine.entity) then
                machine.entity:SetStoredAmount(MBT.GetMachineStored(machine))
                machine.entity:SetMaxAmount(MBT.GetMachineCapacity(machine))
                machine.entity:SetProgressFraction(MBT.GetMachineProgressFraction(machine))
            end
        end

        if changed then
            if MBT.ProcessAutoSell then
                MBT.ProcessAutoSell(ply, ply:GetPos() + Vector(0, 0, 72))
            end
            MBT.SendState(ply)
        end
    end
end)
