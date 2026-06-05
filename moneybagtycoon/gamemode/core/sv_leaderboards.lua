MBT = MBT or {}
MBT.Leaderboards = MBT.Leaderboards or {}

function MBT.GetMapLeaderboardData()
    local configured = MBT.Config.LeaderboardsByMap and MBT.Config.LeaderboardsByMap[game.GetMap()]
    if configured and #configured > 0 then
        return configured
    end

    local cfg = MBT.GetShopConfig and MBT.GetShopConfig() or nil
    if not cfg then
        return {}
    end

    return {
        {
            pos = cfg.npc_pos + Vector(0, 230, 78),
            ang = Angle(90, cfg.npc_ang.y, 0),
        },
    }
end

function MBT.BuildLeaderboardRows()
    local rows = {}
    local files = file.Find(MBT.Config.DataFolder .. "/*.json", "DATA")

    for _, name in ipairs(files or {}) do
        local path = MBT.Config.DataFolder .. "/" .. name
        local data = util.JSONToTable(file.Read(path, "DATA") or "")
        if istable(data) then
            rows[#rows + 1] = {
                name = data.lastKnownName or string.gsub(name, "%.json$", ""),
                netWorth = tonumber(data.netWorth) or tonumber(data.cash) or 0,
            }
        end
    end

    table.sort(rows, function(a, b)
        return (a.netWorth or 0) > (b.netWorth or 0)
    end)

    while #rows > 10 do
        table.remove(rows)
    end

    return rows
end

function MBT.UpdateLeaderboardEntity(ent)
    if not IsValid(ent) then
        return
    end

    ent:SetBoardTitle("Top Net Worth")
    ent:SetBoardData(util.TableToJSON(MBT.BuildLeaderboardRows()))
end

function MBT.SpawnLeaderboards()
    for _, ent in ipairs(MBT.Leaderboards) do
        if IsValid(ent) then
            ent:Remove()
        end
    end
    MBT.Leaderboards = {}

    for _, data in ipairs(MBT.GetMapLeaderboardData()) do
        local ent = ents.Create("mbt_leaderboard")
        if IsValid(ent) then
            ent:SetPos(data.pos)
            ent:SetAngles(data.ang)
            ent:Spawn()
            MBT.UpdateLeaderboardEntity(ent)
            table.insert(MBT.Leaderboards, ent)
        end
    end
end

timer.Create("MBT_RefreshLeaderboards", 30, 0, function()
    for _, ent in ipairs(ents.FindByClass("mbt_leaderboard")) do
        MBT.UpdateLeaderboardEntity(ent)
    end
end)

hook.Add("InitPostEntity", "MBT_SpawnLeaderboards", function()
    MBT.SpawnLeaderboards()
end)
