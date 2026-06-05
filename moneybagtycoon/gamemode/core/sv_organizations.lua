MBT = MBT or {}

local blockedWords = {
    "fuck", "shit", "bitch", "nigger", "faggot", "cunt", "retard",
}

local function cleanName(name)
    name = string.Trim(tostring(name or ""))
    name = string.gsub(name, "[^%w%s%-_']", "")
    return string.sub(name, 1, 28)
end

local function nameIsAllowed(name)
    local lower = string.lower(name or "")
    if #string.Trim(name or "") < 3 then
        return false, "Organization name needs at least 3 characters."
    end

    for _, word in ipairs(blockedWords) do
        if string.find(lower, word, 1, true) then
            return false, "Pick a cleaner organization name."
        end
    end

    return true
end

local function playerBySid64(sid64)
    for _, ply in ipairs(player.GetAll()) do
        if ply:SteamID64() == sid64 then
            return ply
        end
    end
end

function MBT.CreateOrganization(ply, name, r, g, b)
    return MBT.WithPlayerTransaction(ply, "create_org", 0.75, function()
    local state = MBT.GetState(ply)
    if state.organization then
        MBT.Notify(ply, "You are already in an organization.", "bad")
        return false
    end

    name = cleanName(name)
    local ok, reason = nameIsAllowed(name)
    if not ok then
        MBT.Notify(ply, reason, "bad")
        return false
    end

    local cost = MBT.Config.OrganizationCreateCost or 25000
    if not MBT.TakeCash(state, cost) then
        MBT.Notify(ply, "Creating an organization costs $" .. MBT.FormatNumber(cost) .. ".", "bad")
        return false
    end

    state.organization = {
        id = ply:SteamID64(),
        name = name,
        ownerSid64 = ply:SteamID64(),
        r = math.Clamp(math.floor(tonumber(r) or 255), 0, 255),
        g = math.Clamp(math.floor(tonumber(g) or 226), 0, 255),
        b = math.Clamp(math.floor(tonumber(b) or 152), 0, 255),
    }

    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, "Organization created: " .. name .. ".", "good")
    return true
    end)
end

function MBT.InviteToOrganization(ply, targetSid64)
    local state = MBT.GetState(ply)
    if not state.organization then
        MBT.Notify(ply, "Create an organization first.", "bad")
        return false
    end

    local target = playerBySid64(targetSid64)
    if not IsValid(target) then
        MBT.Notify(ply, "That player is not online.", "bad")
        return false
    end

    local targetState = MBT.GetState(target)
    targetState.organizationInvite = table.Copy(state.organization)
    targetState.organizationInvite.expiresAt = os.time() + 120
    MBT.SendState(target)
    MBT.SaveState(target, false)
    MBT.Notify(target, ply:Nick() .. " invited you to " .. state.organization.name .. ".", "info")
    MBT.Notify(target, "Open Org to accept the invite.", "good")
    MBT.Notify(ply, "Invite sent to " .. target:Nick() .. ".", "good")
    return true
end

function MBT.AcceptOrganizationInvite(ply)
    local state = MBT.GetState(ply)
    local invite = state.organizationInvite
    if not invite or (tonumber(invite.expiresAt) or 0) < os.time() then
        state.organizationInvite = nil
        MBT.Notify(ply, "You do not have an active organization invite.", "bad")
        MBT.SendState(ply)
        return false
    end

    invite.expiresAt = nil
    state.organization = invite
    state.organizationInvite = nil
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, "Joined " .. state.organization.name .. ".", "good")
    return true
end

function MBT.LeaveOrganization(ply)
    local state = MBT.GetState(ply)
    if not state.organization then
        MBT.Notify(ply, "You are not in an organization.", "bad")
        return false
    end

    state.organization = nil
    state.organizationInvite = nil
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, "You left your organization.", "info")
    return true
end

function MBT.GiveUpPlotForOrganization(ply)
    local state = MBT.GetState(ply)
    if not state.organization then
        MBT.Notify(ply, "Join an organization before giving up your plot.", "bad")
        return false
    end

    if state.ownedLotId then
        MBT.LotOwners[state.ownedLotId] = nil
    end

    for _, machine in ipairs(state.placedMachines or {}) do
        if IsValid(machine.entity) then
            machine.entity:Remove()
        end
    end

    state.ownedLotId = nil
    state.placedMachines = {}
    state.unlockedChunks = { base = true }
    MBT.BuildOccupiedMap(state)
    MBT.SendState(ply)
    MBT.SaveState(ply, false)
    MBT.Notify(ply, "You gave up your plot and are now playing through your organization.", "info")
    return true
end

function MBT.GetOrganizationForSid64(sid64)
    local ply = playerBySid64(sid64)
    if IsValid(ply) then
        return MBT.GetState(ply).organization
    end
end
