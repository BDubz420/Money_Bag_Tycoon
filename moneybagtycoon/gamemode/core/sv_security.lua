MBT = MBT or {}
MBT.Security = MBT.Security or {}

local vendorKeys = {
    shop = { npc = "npc_pos", tp = "shop_tp_pos", fallback = Vector(0, 0, 0) },
    trader = { npc = "trader_npc_pos", tp = "trader_tp_pos", fallback = Vector(120, 0, 0) },
    cosmetic = { npc = "cosmetic_npc_pos", tp = "cosmetic_tp_pos", fallback = Vector(-120, 0, 0) },
    credit = { npc = "credit_npc_pos", tp = "credit_tp_pos", fallback = Vector(0, -120, 0) },
}

function MBT.SanitizeId(value, maxLength)
    if not isstring(value) then
        return nil
    end

    maxLength = maxLength or 64
    if #value <= 0 or #value > maxLength then
        return nil
    end

    if not string.match(value, "^[%w_]+$") then
        return nil
    end

    return value
end

function MBT.IsPlayerNearPos(ply, pos, distance)
    if not IsValid(ply) or not isvector(pos) then
        return false
    end

    local maxDistance = distance or MBT.Config.UseDistance or 148
    return ply:GetPos():DistToSqr(pos) <= (maxDistance * maxDistance)
end

function MBT.IsNearVendor(ply, vendorKind)
    local cfg = MBT.GetShopConfig and MBT.GetShopConfig() or nil
    local keys = vendorKeys[vendorKind]
    if not cfg or not keys then
        return false
    end

    local npcPos = cfg[keys.npc] or (cfg.npc_pos and (cfg.npc_pos + keys.fallback))
    local tpPos = cfg[keys.tp] or cfg.tp_pos or npcPos
    local maxDistance = math.max((MBT.Config.UseDistance or 148) * 2.25, 320)
    return MBT.IsPlayerNearPos(ply, npcPos, maxDistance) or MBT.IsPlayerNearPos(ply, tpPos, maxDistance)
end

function MBT.RequireVendorAccess(ply, vendorKind)
    if MBT.IsNearVendor(ply, vendorKind) then
        return true
    end

    MBT.Notify(ply, "Move closer to that vendor first.", "bad")
    return false
end

function MBT.WithPlayerTransaction(ply, key, cooldown, callback)
    if not IsValid(ply) or not isfunction(callback) then
        return false
    end

    key = tostring(key or "default")
    cooldown = tonumber(cooldown) or 0.15
    ply.MBTTransactionLocks = ply.MBTTransactionLocks or {}
    ply.MBTTransactionCooldowns = ply.MBTTransactionCooldowns or {}

    if ply.MBTTransactionLocks[key] then
        return false
    end

    local now = CurTime()
    if (ply.MBTTransactionCooldowns[key] or 0) > now then
        return false
    end

    ply.MBTTransactionLocks[key] = true
    local ok, result = pcall(callback)
    ply.MBTTransactionLocks[key] = nil
    ply.MBTTransactionCooldowns[key] = now + cooldown

    if not ok then
        ErrorNoHalt("[MBT] transaction failed: " .. tostring(result) .. "\n")
        return false
    end

    return result
end
