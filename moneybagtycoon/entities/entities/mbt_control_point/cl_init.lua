include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Right(), 90)
    ang:RotateAroundAxis(ang:Up(), -90)

    local orgName = self:GetOrgName() or ""
    local owner = orgName ~= "" and orgName or (self:GetOwnerName() ~= "" and self:GetOwnerName() or (self:GetOwnerSid64() == "" and "Neutral" or "Claimed"))
    local status = self:GetOwnerSid64() == "" and "Unclaimed" or "Claimed"
    local frac = math.Clamp((self:GetControlHealth() or 0) / math.max(self:GetControlMaxHealth() or 1, 1), 0, 1)
    local orgColorVec = self:GetOrgColor()
    local orgColor = Color(math.Clamp(orgColorVec.x or 255, 0, 255), math.Clamp(orgColorVec.y or 226, 0, 255), math.Clamp(orgColorVec.z or 152, 0, 255))

    cam.Start3D2D(self:GetPos() + Vector(0, 0, 44), ang, 0.09)
        draw.RoundedBox(8, -156, -58, 312, 126, Color(14, 18, 22, 235))
        draw.SimpleText(self:GetPointName(), "MBT_Text", 0, -40, orgName ~= "" and orgColor or Color(255, 226, 152), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(status .. " by: " .. owner, "MBT_Small", 0, -18, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Perk: " .. (self:GetPerkText() or "+$85 / 20s"), "MBT_Small", 0, 2, Color(190, 214, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.RoundedBox(6, -112, 22, 224, 12, Color(38, 52, 63))
        draw.RoundedBox(6, -112, 22, math.floor(224 * frac), 12, Color(215, 98, 98))
        draw.SimpleText("Defense: " .. MBT.FormatNumber(self:GetGarrisonCount() or 0) .. " crew", "MBT_Small", 0, 42, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Press E To Send Crew", "MBT_Small", 0, 58, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end
