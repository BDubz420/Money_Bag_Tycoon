GM.Name = "Money Bag Tycoon"
GM.Author = "BDubz420 + OpenAI"
GM.Email = ""
GM.Website = ""

DeriveGamemode("sandbox")

MBT = MBT or {}

include("core/sh_config.lua")
include("core/sh_progression.lua")
include("core/sh_core.lua")

function GM:PhysgunPickup()
    return false
end

function GM:CanPlayerSuicide()
    return false
end

function GM:PlayerSpawnNPC()
    return false
end

function GM:PlayerSpawnSENT()
    return false
end

function GM:PlayerSpawnSWEP()
    return false
end

function GM:PlayerGiveSWEP()
    return false
end

function GM:PlayerSpawnVehicle()
    return false
end

function GM:PlayerNoClip()
    return false
end

function GM:SpawnMenuOpen()
    if CLIENT and IsValid(LocalPlayer()) then
        return LocalPlayer():GetNWBool("MBT_CanUseSpawnmenu", false)
    end
    return false
end

function GM:PlayerSwitchFlashlight()
    return false
end
