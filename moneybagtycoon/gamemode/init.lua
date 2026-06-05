AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")
AddCSLuaFile("core/sh_config.lua")
AddCSLuaFile("core/sh_progression.lua")
AddCSLuaFile("core/sh_core.lua")
AddCSLuaFile("core/cl_state.lua")
AddCSLuaFile("core/cl_hud.lua")
AddCSLuaFile("core/cl_ui.lua")

include("shared.lua")
include("core/sv_state.lua")
include("core/sv_security.lua")
include("core/sv_plots.lua")
include("core/sv_machines.lua")
include("core/sv_shop.lua")
include("core/sv_quests.lua")
include("core/sv_leaderboards.lua")
include("core/sv_control.lua")
include("core/sv_organizations.lua")
include("core/sv_daily.lua")
include("core/sv_commands.lua")

function GM:PlayerInitialSpawn(ply)
    ply:SetTeam(1)
end

function GM:PlayerSpawn(ply)
    self.BaseClass:PlayerSpawn(ply)
    ply:StripWeapons()
    ply:SetupHands()
    ply:SetWalkSpeed(220)
    ply:SetRunSpeed(320)

    timer.Simple(0.1, function()
        if not IsValid(ply) then return end
        local state = MBT.GetState(ply)
        local cosmetic = state and state.equippedCosmetic and MBT.Progression.GetCosmetic(state.equippedCosmetic)
        if cosmetic then
            ply:SetModel(cosmetic.model)
        end
    end)

    timer.Simple(0, function()
        if IsValid(ply) and MBT.TeleportToHomePlot then
            MBT.TeleportToHomePlot(ply)
        end
    end)
end
