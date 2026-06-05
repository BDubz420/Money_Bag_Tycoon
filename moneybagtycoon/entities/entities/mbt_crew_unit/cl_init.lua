include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Right(), 90)
    ang:RotateAroundAxis(ang:Up(), -90)

    local frac = math.Clamp((self:GetUnitHealth() or 0) / math.max(self:GetUnitMaxHealth() or 1, 1), 0, 1)
    cam.Start3D2D(self:GetPos() + Vector(0, 0, 84), ang, 0.08)
        draw.RoundedBox(8, -74, -18, 148, 36, Color(14, 18, 22, 220))
        draw.SimpleText(self:GetCrewName(), "MBT_Small", 0, -8, Color(255, 226, 152), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.RoundedBox(6, -58, 2, 116, 10, Color(38, 52, 63))
        draw.RoundedBox(6, -58, 2, math.floor(116 * frac), 10, Color(120, 220, 120))
    cam.End3D2D()
end
