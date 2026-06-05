MBT = MBT or {}
MBT.ControlPoints = MBT.ControlPoints or {}

local CREW_TICK_SECONDS = 0.12
local CREW_MOVE_SPEED = 145

local function playerBySid64(sid64)
    for _, ply in ipairs(player.GetAll()) do
        if ply:SteamID64() == sid64 then
            return ply
        end
    end
    return nil
end

MBT.MapDecor = MBT.MapDecor or {}

function MBT.SpawnMapDecor()
    for _, ent in ipairs(MBT.MapDecor) do
        if IsValid(ent) then
            ent:Remove()
        end
    end
    MBT.MapDecor = {}

    local decor = (MBT.Config.MapDecorByMap or {})[game.GetMap()] or {}
    for _, data in ipairs(decor) do
        local ent = ents.Create("prop_dynamic")
        if not IsValid(ent) then continue end
        ent:SetModel(data.model)
        ent:SetPos(data.pos)
        ent:SetAngles(data.ang or angle_zero)
        ent:Spawn()
        ent:SetModelScale(data.scale or 1, 0)
        ent:SetCollisionGroup(COLLISION_GROUP_WORLD)
        table.insert(MBT.MapDecor, ent)
    end
end

function MBT.GetMapControlPointData()
    return MBT.Config.ControlPointsByMap[game.GetMap()] or {}
end

function MBT.GetControlPointById(pointId)
    for _, ent in ipairs(ents.FindByClass("mbt_control_point")) do
        if IsValid(ent) and ent:GetPointId() == pointId then
            return ent
        end
    end
end

function MBT.GetCrewCapacity(state)
    local total = 0
    for _, machine in ipairs(state.placedMachines or {}) do
        local item = MBT.Progression.GetItem(machine.itemId)
        if item and item.yieldType == "crew_token" then
            total = total + (tonumber(item.crewCapacity) or 2)
        end
    end

    return total
end

function MBT.SpawnControlPoints()
    for _, ent in ipairs(MBT.ControlPoints) do
        if IsValid(ent) then
            ent:Remove()
        end
    end
    MBT.ControlPoints = {}

    for _, point in ipairs(MBT.GetMapControlPointData()) do
        local ent = ents.Create("mbt_control_point")
        if IsValid(ent) then
            ent:SetPos(point.pos)
            ent:SetAngles(point.ang)
            if point.model then
                ent:SetModel(point.model)
            end
            ent:Spawn()
            if point.model then
                ent:SetModel(point.model)
                ent:PhysicsInit(SOLID_VPHYSICS)
                ent:SetMoveType(MOVETYPE_NONE)
                ent:SetSolid(SOLID_VPHYSICS)
            end
            if point.modelScale then
                ent:SetModelScale(point.modelScale, 0)
            end
            ent:SetPointId(point.id)
            ent:SetPointName(point.name)
            ent:SetOwnerSid64("")
            ent:SetOwnerName("Neutral")
            ent:SetOrgName("")
            ent:SetOrgColor(Vector(255, 226, 152))
            ent:SetPerkText(point.perk or "+$85 / 20s territory payout")
            ent:SetControlHealth(120)
            ent:SetControlMaxHealth(120)
            ent:SetGarrisonCount(0)
            table.insert(MBT.ControlPoints, ent)
        end
    end
end

function MBT.GetPlayerNameBySid64(sid64)
    if not sid64 or sid64 == "" then
        return "Neutral"
    end

    for _, ply in ipairs(player.GetAll()) do
        if ply:SteamID64() == sid64 then
            return ply:Nick()
        end
    end

    local path = string.format("%s/%s.json", MBT.Config.DataFolder, sid64)
    if file.Exists(path, "DATA") then
        local data = util.JSONToTable(file.Read(path, "DATA") or "")
        if istable(data) and data.lastKnownName then
            return data.lastKnownName
        end
    end

    return "Neutral"
end

local function applyOrganizationToPoint(point, ownerSid64)
    local org = MBT.GetOrganizationForSid64 and MBT.GetOrganizationForSid64(ownerSid64) or nil
    if org then
        point:SetOrgName(org.name or "")
        point:SetOrgColor(Vector(org.r or 255, org.g or 226, org.b or 152))
    else
        point:SetOrgName("")
        point:SetOrgColor(Vector(255, 226, 152))
    end
end

local function crewDamageFor(unit)
    local base = 22 + ((tonumber(unit.WeaponLevel) or 1) - 1) * 5
    local owner = playerBySid64(unit:GetOwnerSid64())
    if IsValid(owner) then
        local state = MBT.GetState(owner)
        base = base + (tonumber(state.permanentCrewDamageBonus) or 0)
    end
    return math.max(1, base)
end

local function emitCrewBlood(pos)
    local effect = EffectData()
    effect:SetOrigin(pos + Vector(math.random(-8, 8), math.random(-8, 8), 36))
    effect:SetScale(1)
    util.Effect("BloodImpact", effect, true, true)
end

local function dispatchDefenders(point)
    if not IsValid(point) or point:GetOwnerSid64() == "" then
        return
    end

    if (point.MBTNextDefenderDispatch or 0) > CurTime() then
        return
    end
    point.MBTNextDefenderDispatch = CurTime() + 4

    local owner = playerBySid64(point:GetOwnerSid64())
    if not IsValid(owner) then
        return
    end

    local state = MBT.GetState(owner)
    local available = tonumber((state.resources or {}).crew_token) or 0
    if available <= 0 then
        return
    end

    local count = math.min(available, 3)
    for _ = 1, count do
        MBT.SendCrewUnitToPoint(owner, point, true)
    end
    MBT.Notify(owner, "Your base sent crew to defend " .. point:GetPointName() .. ".", "info")
end

local function getActiveCrewUnits(sid64)
    local units = {}
    for _, unit in ipairs(ents.FindByClass("mbt_crew_unit")) do
        if IsValid(unit) and unit:GetOwnerSid64() == sid64 then
            units[#units + 1] = unit
        end
    end
    return units
end

local function retargetActiveCrew(ply, point, allUnits)
    if not IsValid(point) then
        return 0
    end

    local sid64 = ply:SteamID64()
    local changed = 0
    for _, unit in ipairs(getActiveCrewUnits(sid64)) do
        if IsValid(unit) and (allUnits or unit.TargetPoint ~= point) then
            unit.TargetPoint = point
            unit.MBTMoveOffset = Vector(math.random(-56, 56), math.random(-56, 56), 0)
            unit.MBTNextWanderAt = 0
            changed = changed + 1
            if not allUnits then
                break
            end
        end
    end
    return changed
end

function MBT.DispatchCrewToPoint(ply, point)
    if not IsValid(point) then
        return false
    end

    local state = MBT.GetState(ply)
    local crewCount = tonumber(state.resources.crew_token) or 0
    local capacity = MBT.GetCrewCapacity(state)
    if capacity > 0 and crewCount > capacity then
        state.resources.crew_token = capacity
        crewCount = capacity
    end

    state.activeControlPointId = point:GetPointId()

    local redirected = retargetActiveCrew(ply, point, false)
    if redirected > 0 then
        MBT.Notify(ply, "Redirected crew to " .. point:GetPointName() .. ".", "info")
        MBT.SendState(ply)
        MBT.SaveState(ply, false)
        return true
    end

    if crewCount <= 0 then
        MBT.Notify(ply, "You need Street Crew ready before you can claim or contest a territory.", "bad")
        return false
    end

    if not MBT.SendCrewUnitToPoint(ply, point) then
        MBT.Notify(ply, "You need Street Crew ready before you can contest a corner.", "bad")
        return false
    end
    return true
end

function MBT.DispatchAllCrewToPoint(ply, point)
    if not IsValid(point) then
        return false
    end

    return MBT.WithPlayerTransaction(ply, "dispatch_all_crew:" .. tostring(point:EntIndex()), 0.5, function()
    local state = MBT.GetState(ply)
    state.activeControlPointId = point:GetPointId()
    local count = math.max(0, tonumber((state.resources or {}).crew_token) or 0)
    local redirected = retargetActiveCrew(ply, point, true)

    local sent = 0
    local limit = math.min(count, 16)
    for _ = 1, limit do
        if MBT.SendCrewUnitToPoint(ply, point, true) then
            sent = sent + 1
        end
    end

    if sent > 0 or redirected > 0 then
        MBT.Notify(ply, "Sent " .. MBT.FormatNumber(sent) .. " crew and redirected " .. MBT.FormatNumber(redirected) .. " to " .. point:GetPointName() .. ".", "info")
        MBT.SendState(ply)
        MBT.SaveState(ply, false)
        return true
    end

    MBT.Notify(ply, "You do not have crew ready.", "bad")
    return false
    end)
end

function MBT.WithholdCrewToPlot(ply)
    return MBT.WithPlayerTransaction(ply, "withhold_crew", 0.5, function()
    local state = MBT.GetState(ply)
    state.activeControlPointId = nil
    local returned = 0
    local cap = MBT.GetCrewCapacity(state)
    for _, unit in ipairs(ents.FindByClass("mbt_crew_unit")) do
        if IsValid(unit) and unit:GetOwnerSid64() == ply:SteamID64() then
            returned = returned + 1
            unit:Remove()
        end
    end
    state.resources.crew_token = math.min(cap > 0 and cap or 9999, (tonumber(state.resources.crew_token) or 0) + returned)
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, returned > 0 and ("Withheld " .. MBT.FormatNumber(returned) .. " active crew to your plot.") or "Crew will stay at your plot.", "info")
    return true
    end)
end

function MBT.SendCrewUnitToPoint(ply, point, defending)
    if not IsValid(point) then
        return false
    end

    local state = MBT.GetState(ply)
    local crewCount = tonumber(state.resources.crew_token) or 0
    if crewCount <= 0 then
        return false
    end

    state.resources.crew_token = crewCount - 1

    local spawnPos = (MBT.GetCrewSpawnPos and MBT.GetCrewSpawnPos(ply, point)) or (ply:GetPos() + Vector(0, 0, 12))
    spawnPos = spawnPos + Vector(math.random(-34, 34), math.random(-34, 34), 0)
    local unit = ents.Create("mbt_crew_unit")
    if not IsValid(unit) then
        state.resources.crew_token = crewCount
        return false
    end

    spawnPos.z = point:GetPos().z + 4
    unit:SetPos(spawnPos)
    unit:SetAngles(Angle(0, 0, 0))
    unit:Spawn()
    unit:SetModelScale(0.6, 0)
    unit:SetOwnerSid64(ply:SteamID64())
    unit:SetCrewName("Street Crew")
    local weaponLevel = math.max(tonumber(state.weaponLevel) or 1, 1)
    local health = 100 + ((weaponLevel - 1) * 10) + (tonumber(state.permanentCrewHealthBonus) or 0)
    unit.WeaponLevel = weaponLevel
    if unit.SetWeaponTier then
        unit:SetWeaponTier(weaponLevel)
    end
    unit.MBTMoveOffset = Vector(math.random(-56, 56), math.random(-56, 56), 0)
    unit.MBTNextWanderAt = CurTime() + math.Rand(0.8, 1.6)
    unit:SetUnitHealth(health)
    unit:SetUnitMaxHealth(health)
    unit.TargetPoint = point
    unit.PointDamageCooldown = 0
    point:SetGarrisonCount(math.max(0, (point:GetGarrisonCount() or 0) - 1))

    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    if not defending then
        MBT.Notify(ply, "Street Crew dispatched to " .. point:GetPointName() .. ".", "info")
    end
    return true
end

local function spawnGarrisonDefender(point, attacker)
    if not IsValid(point) or not IsValid(attacker) or point:GetOwnerSid64() == "" then return end
    local unit = ents.Create("mbt_crew_unit")
    if not IsValid(unit) then return end
    local owner = playerBySid64(point:GetOwnerSid64())
    local ownerState = IsValid(owner) and MBT.GetState(owner) or nil
    local weaponLevel = ownerState and math.max(tonumber(ownerState.weaponLevel) or 1, 1) or 1
    local health = 90 + ((weaponLevel - 1) * 10) + (ownerState and (tonumber(ownerState.permanentCrewHealthBonus) or 0) or 0)
    unit:SetPos(point:GetPos() + Vector(math.random(-42, 42), math.random(-42, 42), 4))
    unit:SetAngles(Angle(0, 0, 0))
    unit:Spawn()
    unit:SetModelScale(0.6, 0)
    unit:SetOwnerSid64(point:GetOwnerSid64())
    unit:SetCrewName("Defender")
    unit.WeaponLevel = weaponLevel
    if unit.SetWeaponTier then unit:SetWeaponTier(weaponLevel) end
    unit:SetUnitHealth(health)
    unit:SetUnitMaxHealth(health)
    unit.AttackTarget = attacker
    unit.PointDamageCooldown = 0
end

local function getPathInterceptPoint(unit, targetPoint)
    local ownerSid64 = unit:GetOwnerSid64()
    local pos = unit:GetPos()
    local bestPoint = nil
    local bestDist = 999999
    for _, point in ipairs(ents.FindByClass("mbt_control_point")) do
        if IsValid(point) and point ~= targetPoint and point:GetOwnerSid64() ~= ownerSid64 then
            local dist = pos:DistToSqr(point:GetPos())
            if dist < bestDist and dist <= (86 * 86) then
                bestDist = dist
                bestPoint = point
            end
        end
    end
    return bestPoint
end

function MBT.TickCrewUnits()
    for _, unit in ipairs(ents.FindByClass("mbt_crew_unit")) do
        if not IsValid(unit) then
            continue
        end

        if IsValid(unit.AttackTarget) then
            local target = unit.AttackTarget
            local offset = target:GetPos() - unit:GetPos()
            local dist = offset:Length()
            if dist > 48 then
                local step = math.min(dist, CREW_MOVE_SPEED * CREW_TICK_SECONDS)
                unit:SetPos(unit:GetPos() + offset:GetNormalized() * step)
                unit:SetAngles(Angle(0, offset:Angle().y, 0))
            elseif (unit.PointDamageCooldown or 0) <= CurTime() then
                unit.PointDamageCooldown = CurTime() + 0.9
                target:SetUnitHealth(math.max(0, target:GetUnitHealth() - crewDamageFor(unit)))
                unit:SetUnitHealth(math.max(0, unit:GetUnitHealth() - crewDamageFor(target)))
                sound.Play("Weapon_Pistol.Single", unit:GetPos(), 70, math.random(92, 108), 0.45)
                emitCrewBlood(target:GetPos())
                emitCrewBlood(unit:GetPos())
                if target:GetUnitHealth() <= 0 then target:Remove() end
                if unit:GetUnitHealth() <= 0 then unit:Remove() end
            end
            continue
        end

        local point = unit.TargetPoint
        if not IsValid(point) then
            unit:Remove()
            continue
        end

        local intercept = getPathInterceptPoint(unit, point)
        if IsValid(intercept) then
            unit.TargetPoint = intercept
            point = intercept
            unit.MBTMoveOffset = Vector(math.random(-42, 42), math.random(-42, 42), 0)
            unit.MBTNextWanderAt = 0
        end

        if (unit.MBTNextWanderAt or 0) <= CurTime() then
            local current = unit.MBTMoveOffset or vector_origin
            unit.MBTMoveOffset = (current * 0.55) + Vector(math.random(-42, 42), math.random(-42, 42), 0)
            unit.MBTNextWanderAt = CurTime() + math.Rand(0.7, 1.4)
        end
        local targetPos = point:GetPos() + (unit.MBTMoveOffset or vector_origin) + Vector(0, 0, 4)
        local offset = targetPos - unit:GetPos()
        local dist = offset:Length()

        if dist > 44 then
            local step = math.min(dist, CREW_MOVE_SPEED * CREW_TICK_SECONDS)
            unit:SetPos(unit:GetPos() + offset:GetNormalized() * step)
            unit:SetAngles(Angle(0, offset:Angle().y, 0))
        else
            if point:GetOwnerSid64() == "" then
                point:SetOwnerSid64(unit:GetOwnerSid64())
                point:SetOwnerName(MBT.GetPlayerNameBySid64(unit:GetOwnerSid64()))
                applyOrganizationToPoint(point, unit:GetOwnerSid64())
                point:SetControlHealth(point:GetControlMaxHealth())
                point:SetGarrisonCount((point:GetGarrisonCount() or 0) + 1)

                local owner = playerBySid64(unit:GetOwnerSid64())
                if IsValid(owner) then
                    MBT.Notify(owner, "Your crew claimed neutral territory: " .. point:GetPointName() .. ".", "good")
                end

                unit:Remove()
                continue
            end

            if point:GetOwnerSid64() == unit:GetOwnerSid64() then
                point:SetGarrisonCount((point:GetGarrisonCount() or 0) + 1)
                unit:Remove()
                continue
            end

            dispatchDefenders(point)

            local now = CurTime()
            if unit.PointDamageCooldown <= now then
                unit.PointDamageCooldown = now + 1

                local garrison = point:GetGarrisonCount() or 0
                local newUnitHealth = math.max(0, unit:GetUnitHealth() - 14 - math.floor((tonumber(unit.WeaponLevel) or 1) * 0.5))
                local newPointHealth = point:GetControlHealth()
                if garrison > 0 then
                    point:SetGarrisonCount(garrison - 1)
                    spawnGarrisonDefender(point, unit)
                    sound.Play("Weapon_Pistol.Single", unit:GetPos(), 70, math.random(92, 108), 0.45)
                    local effect = EffectData()
                    effect:SetStart(unit:GetPos() + Vector(0, 0, 42))
                    effect:SetOrigin(point:GetPos() + Vector(math.random(-28, 28), math.random(-28, 28), 28))
                    effect:SetScale(1)
                    util.Effect("Tracer", effect, true, true)
                    emitCrewBlood(unit:GetPos())
                else
                    newPointHealth = math.max(0, point:GetControlHealth() - crewDamageFor(unit))
                    point:SetControlHealth(newPointHealth)
                    sound.Play("Weapon_SMG1.Single", unit:GetPos(), 70, math.random(92, 108), 0.35)
                    local effect = EffectData()
                    effect:SetStart(unit:GetPos() + Vector(0, 0, 42))
                    effect:SetOrigin(point:GetPos() + Vector(math.random(-28, 28), math.random(-28, 28), 30))
                    effect:SetScale(1)
                    util.Effect("Tracer", effect, true, true)
                end
                point:SetControlHealth(newPointHealth)
                unit:SetUnitHealth(newUnitHealth)

                if newUnitHealth <= 0 then
                    local owner = playerBySid64(unit:GetOwnerSid64())
                    if IsValid(owner) then
                        MBT.Notify(owner, "Your crew was wiped out at " .. point:GetPointName() .. ".", "bad")
                    end
                    unit:Remove()
                    continue
                end

                if newPointHealth <= 0 then
                    point:SetOwnerSid64(unit:GetOwnerSid64())
                    point:SetOwnerName(MBT.GetPlayerNameBySid64(unit:GetOwnerSid64()))
                    applyOrganizationToPoint(point, unit:GetOwnerSid64())
                    point:SetControlHealth(point:GetControlMaxHealth())
                    local owner = playerBySid64(unit:GetOwnerSid64())
                    if IsValid(owner) then
                        MBT.Notify(owner, "You captured " .. point:GetPointName() .. ".", "good")
                    end
                    unit:Remove()
                end
            end
        end
    end
end

timer.Create("MBT_ControlUnitTick", CREW_TICK_SECONDS, 0, function()
    MBT.TickCrewUnits()
end)

timer.Create("MBT_ControlPointPayout", 20, 0, function()
    for _, point in ipairs(ents.FindByClass("mbt_control_point")) do
        if IsValid(point) and point:GetOwnerSid64() ~= "" then
            for _, ply in ipairs(player.GetAll()) do
                if ply:SteamID64() == point:GetOwnerSid64() then
                    local state = MBT.GetState(ply)
                    local dataPayout = 85
                    for _, pointData in ipairs(MBT.GetMapControlPointData()) do
                        if pointData.id == point:GetPointId() then
                            dataPayout = tonumber(pointData.payout) or dataPayout
                            break
                        end
                    end
                    local payout = dataPayout + (MBT.GetCrewCapacity(state) >= 10 and 35 or 0)
                    payout = math.floor(payout * (1 + (tonumber(state.permanentTerritoryIncomeBonus) or 0)))
                    MBT.AddCash(state, payout)
                    MBT.WorldPopup(ply, point:GetPos() + Vector(0, 0, 72), "+$" .. MBT.FormatNumber(payout), "cash")
                    MBT.Notify(ply, point:GetPointName() .. " paid out $" .. MBT.FormatNumber(payout) .. ".", "cash")
                    MBT.SendState(ply)
                    break
                end
            end
        end
    end
end)

hook.Add("InitPostEntity", "MBT_SpawnControlPoints", function()
    MBT.SpawnControlPoints()
    MBT.SpawnMapDecor()
end)
