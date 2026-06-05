MBT = MBT or {}

surface.CreateFont("MBT_Title", {
    font = "Trebuchet24",
    size = 24,
    weight = 900,
})

surface.CreateFont("MBT_Text", {
    font = "Trebuchet24",
    size = 19,
    weight = 700,
})

surface.CreateFont("MBT_Small", {
    font = "Trebuchet24",
    size = 16,
    weight = 600,
})

surface.CreateFont("MBT_BoardTitle", {
    font = "Trebuchet24",
    size = 48,
    weight = 900,
})

surface.CreateFont("MBT_BoardText", {
    font = "Trebuchet24",
    size = 32,
    weight = 700,
})

local hudBg = Color(56, 79, 96, 225)
local hudPanel = Color(69, 94, 113, 228)
local hudGold = Color(255, 226, 152)
local hudWhite = Color(244, 246, 248)

local function drawNotificationFeed()
    local now = CurTime()
    local y = 24
    local kept = {}

    for _, note in ipairs(MBT.Notifications) do
        local age = now - note.born
        if age < 6 then
            kept[#kept + 1] = note
            local alpha = math.Clamp(255 - math.max(0, age - 4.6) * 600, 0, 255)
            local color = Color(hudPanel.r, hudPanel.g, hudPanel.b, alpha)
            local textColor = Color(hudWhite.r, hudWhite.g, hudWhite.b, alpha)
            if note.kind == "cash" then
                textColor = Color(170, 255, 170, alpha)
            elseif note.kind == "bad" then
                textColor = Color(255, 150, 150, alpha)
            elseif note.kind == "quest" then
                textColor = Color(255, 226, 152, alpha)
            end

            local textW = surface.GetTextSize(note.text)
            local width = math.max(340, textW + 28)
            draw.RoundedBox(8, ScrW() - width - 24, y, width, 34, color)
            draw.SimpleText(note.text, "MBT_Small", ScrW() - width - 10, y + 8, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            y = y + 40
        end
    end

    MBT.Notifications = kept
end

local function drawWorldPopups()
    local now = CurTime()
    local kept = {}

    for _, popup in ipairs(MBT.WorldPopups) do
        local age = now - popup.born
        if age < 1.2 then
            kept[#kept + 1] = popup
            local screen = popup.pos:ToScreen()
            local rise = age * 36
            local alpha = math.Clamp(255 - (age * 210), 0, 255)
            local color = Color(255, 255, 255, alpha)
            if popup.kind == "cash" then
                color = Color(170, 255, 170, alpha)
            end

            draw.SimpleTextOutlined(popup.text, "MBT_Text", screen.x, screen.y - rise, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, Color(0, 0, 0, alpha))
        end
    end

    MBT.WorldPopups = kept
end

local function drawLevelUpSplash()
    local untilTime = MBT.LevelUpSplashUntil or 0
    if untilTime <= CurTime() then
        return
    end

    local remain = untilTime - CurTime()
    local alpha = math.Clamp(remain / 0.45, 0, 1) * 235
    local lift = (1 - math.Clamp(remain / 1.6, 0, 1)) * 22
    local w, h = 260, 58
    local x = (ScrW() - w) * 0.5
    local y = 116 - lift
    draw.RoundedBox(8, x, y, w, h, Color(56, 79, 96, alpha))
    draw.SimpleText("LEVEL UP", "MBT_Title", x + w * 0.5, y + 10, Color(255, 226, 152, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText("Level " .. tostring(MBT.LevelUpSplashLevel or ""), "MBT_Small", x + w * 0.5, y + 36, Color(244, 246, 248, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

hook.Add("HUDPaint", "MBT_DrawHUD", function()
    local st = MBT.ClientState or {}
    local level, progressInto, progressSpan = MBT.Progression.GetLevelProgress(st.netWorth or st.totalSoldCash or 0)
    local progressFrac = math.Clamp((progressInto or 0) / math.max(progressSpan or 1, 1), 0, 1)

    local stateLevel = tonumber(st.level) or level or 1
    if not MBT.LastHUDLevel then
        MBT.LastHUDLevel = stateLevel
    elseif stateLevel > MBT.LastHUDLevel then
        MBT.LevelUpSplashUntil = CurTime() + 1.8
        MBT.LevelUpSplashLevel = stateLevel
        surface.PlaySound(MBT.Config.Sounds.levelup or "garrysmod/ui_click.wav")
        timer.Simple(0.12, function()
            surface.PlaySound("buttons/button15.wav")
        end)
        timer.Simple(0.28, function()
            surface.PlaySound("garrysmod/content_downloaded.wav")
        end)
        MBT.LastHUDLevel = stateLevel
    elseif stateLevel < MBT.LastHUDLevel then
        MBT.LastHUDLevel = stateLevel
    end

    draw.RoundedBox(8, 24, 24, 336, 198, hudBg)
    draw.SimpleText("Money Bag Tycoon", "MBT_Title", 36, 38, hudGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("Cash: $" .. MBT.FormatNumber(st.cash or 0), "MBT_Text", 36, 72, hudWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("Credits: " .. MBT.FormatNumber(st.credits or 0), "MBT_Text", 36, 96, hudWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("Prestige: " .. MBT.FormatNumber(st.prestigeLevel or 0), "MBT_Text", 36, 120, hudWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("Level: " .. stateLevel, "MBT_Text", 36, 144, hudWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.RoundedBox(6, 36, 174, 292, 14, Color(38, 52, 63))
    draw.RoundedBox(6, 36, 174, math.floor(292 * progressFrac), 14, Color(104, 182, 118))
    draw.SimpleText("Progress " .. MBT.FormatNumber(progressInto or 0) .. " / " .. MBT.FormatNumber(progressSpan or 1), "MBT_Small", 182, 171, Color(18, 20, 24), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    if st.ownedLotId then
        draw.RoundedBox(8, 24, 230, 336, 104, hudPanel)
        local maxBuilders = math.max(tonumber(st.builderCount) or 1, 1)
        local busyBuilders = 0
        for _, machine in ipairs(st.placedMachines or {}) do
            if (tonumber(machine.buildDoneAt) or 0) > os.time() then
                busyBuilders = busyBuilders + 1
            end
        end
        draw.SimpleText("Builders: " .. math.max(maxBuilders - busyBuilders, 0) .. " / " .. maxBuilders, "MBT_Text", 36, 244, hudWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Net Worth: $" .. MBT.FormatNumber(st.netWorth or st.cash or 0), "MBT_Text", 36, 268, hudWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(MBT.Config.F3Hint, "MBT_Small", 36, 294, hudGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Press F4 for third person.", "MBT_Small", 36, 310, Color(190, 214, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    drawLevelUpSplash()
    drawNotificationFeed()
    drawWorldPopups()
end)

hook.Add("PostDrawTranslucentRenderables", "MBT_DrawPlayerOverheadStats", function()
    local localPly = LocalPlayer()
    if not IsValid(localPly) then
        return
    end

    local eyeAng = localPly:EyeAngles()
    local ang = Angle(0, eyeAng.y - 90, 90)

    for _, ply in ipairs(player.GetAll()) do
        if ply ~= localPly and IsValid(ply) and ply:Alive() and localPly:GetPos():DistToSqr(ply:GetPos()) <= 900000 then
            local pos = ply:EyePos() + Vector(0, 0, 16)
            cam.Start3D2D(pos, ang, 0.065)
                local name = ply:Nick()
                local prestige = ply:GetNWInt("MBT_Prestige", 0)
                local levelValue = ply:GetNWInt("MBT_Level", 1)
                local netWorth = ply:GetNWInt("MBT_NetWorth", 0)
                draw.RoundedBox(8, -130, -30, 260, 60, Color(14, 18, 22, 220))
                draw.SimpleText(name, "MBT_Text", 0, -23, hudGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                draw.SimpleText("P" .. prestige .. "  L" .. levelValue .. "  $" .. MBT.FormatNumber(netWorth), "MBT_Small", 0, 4, hudWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            cam.End3D2D()
        end
    end
end)

local hiddenHud = {
    CHudHealth = true,
    CHudBattery = true,
    CHudAmmo = true,
    CHudSecondaryAmmo = true,
    CHudWeaponSelection = true,
    CHudSquadStatus = true,
}

hook.Add("HUDShouldDraw", "MBT_HideDefaultHUD", function(name)
    if hiddenHud[name] then
        return false
    end
end)
