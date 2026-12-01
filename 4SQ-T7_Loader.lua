local HttpService = game:GetService("HttpService")

local STATUS_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/KillSwitch-4SQ.txt"
local SCRIPT_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/4SQ-T7.lua"

local success, status = pcall(function()
    return game:HttpGet(STATUS_URL)
end)

if not success then
    warn("[4SQ T7] Could not check kill switch.")
    return
end

status = status:gsub("%s+", ""):upper()

if status ~= "ON" then
    warn("[4SQ T7] Execution disabled.")
    return
end

local loaded, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not loaded then
    warn("[4SQ T7] Could not download script.")
    return
end

local compiled, result = loadstring(source)

if not compiled then
    warn("[4SQ T7] Compilation failed: " .. tostring(result))
    return
end

compiled()
