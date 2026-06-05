include("shared.lua")

function ENT:Draw()
    local item = MBT.Progression.GetItem(self:GetMachineItemId())
    if not item then
        self:DrawModel()
        return
    end

    local copies = math.max(tonumber(item.displayCopies) or 1, 1)
    if copies > 1 then
        local spacing = tonumber(item.copySpacing) or 18
        local angModel = self:GetAngles()
        local right = angModel:Right()
        local start = -((copies - 1) * spacing * 0.5)
        local scale = tonumber(item.modelScale) or 1
        for i = 1, copies do
            local pos = self:GetPos() + (right * (start + ((i - 1) * spacing)))
            if scale ~= 1 then
                local matrix = Matrix()
                matrix:Translate(pos)
                matrix:Rotate(angModel)
                matrix:Scale(Vector(scale, scale, scale))
                cam.PushModelMatrix(matrix)
                render.Model({ model = item.model, pos = vector_origin, angle = angle_zero })
                cam.PopModelMatrix()
            else
                render.Model({ model = item.model, pos = pos, angle = angModel })
            end
        end
    else
        self:DrawModel()
    end

    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Right(), 90)
    ang:RotateAroundAxis(ang:Up(), -90)

    local stored = self:GetStoredAmount()
    local maxAmount = self:GetMaxAmount()
    local detail = ""

    if self:GetUnderConstruction() then
        local remaining = self:GetBuildDoneAt() - os.time()
        detail = "Building: " .. (MBT.FormatDuration and MBT.FormatDuration(remaining) or (math.max(math.ceil(remaining), 0) .. "s"))
    elseif item.yieldType == "cash" then
        detail = "$" .. stored .. " / $" .. maxAmount
    else
        local res = MBT.Progression.GetResource(item.yieldType)
        detail = stored .. " / " .. maxAmount .. " " .. (res and res.name or item.yieldType)
    end

    local mins, maxs = self:GetRenderBounds()
    local height = math.max(maxs.z - mins.z, 34)
    local offset = Vector(0, 0, math.min(height + 12, 92))
    cam.Start3D2D(self:GetPos() + offset, ang, 0.1)
        draw.RoundedBox(8, -112, -36, 224, 72, Color(14, 18, 22, 220))
        draw.SimpleText(item.name, "MBT_Small", 0, -12, Color(255, 226, 152), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(detail, "MBT_Small", 0, 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if self:GetUnderConstruction() then
            draw.SimpleText("UNDER CONSTRUCTION", "MBT_Small", 0, 30, Color(255, 226, 152), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif stored >= maxAmount and maxAmount > 0 then
            draw.SimpleText("FULL", "MBT_Small", 0, 30, Color(170, 255, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif stored > 0 and self:GetOwnerSid64() ~= LocalPlayer():SteamID64() then
            draw.SimpleText("PRESS E TO RAID", "MBT_Small", 0, 30, Color(255, 150, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif stored > 0 then
            draw.SimpleText("PRESS E TO COLLECT", "MBT_Small", 0, 30, Color(170, 255, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    cam.End3D2D()
end
