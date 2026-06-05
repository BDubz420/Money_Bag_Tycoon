include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 90)

    local rows = util.JSONToTable(self:GetBoardData() or "[]") or {}

    cam.Start3D2D(self:GetPos() + self:GetUp() * 36, ang, 0.16)
        draw.RoundedBox(8, -440, -280, 880, 560, Color(18, 24, 30, 245))
        draw.SimpleText(self:GetBoardTitle(), "MBT_BoardTitle", 0, -240, Color(255, 226, 152), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local y = -168
        for index, row in ipairs(rows) do
            draw.SimpleText(index .. ".", "MBT_BoardText", -392, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local name = row.name or "Unknown"
            if string.len(name) > 24 then
                name = string.sub(name, 1, 21) .. "..."
            end
            draw.SimpleText(name, "MBT_BoardText", -320, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("$" .. MBT.FormatNumber(row.netWorth or row.cash or 0), "MBT_BoardText", 372, y, Color(170, 255, 170), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            y = y + 48
        end
    cam.End3D2D()
end
