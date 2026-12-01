--[[
    4SQ T7 PRO
    Public Loader
    Created by WAKAS897
]]

local CONTROL_URL =
    "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/status.txt"

-- Add your hosted client script URL here
local SCRIPT_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/4SQ-T7-Private"

-- Check kill switch
local success, status = pcall(function()
    return game:HttpGet(CONTROL_URL)
end)

if not success then
    warn("[4SQ T7] Could not contact control server.")
    return
end

status = status:gsub("%s+", ""):upper()

if status ~= "ON" then
    warn("[4SQ T7] Access disabled.")
    return
end

print("[4SQ T7] Access granted.")

-- Download client script
local downloaded, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not downloaded or type(source) ~= "string" then
    warn("[4SQ T7] Script download failed.")
    return
end

-- Compile script
if type(loadstring) ~= "function" then
    warn("[4SQ T7] Loadstring unavailable.")
    return
end

local compiled, scriptFunction = pcall(loadstring, source)

if not compiled or type(scriptFunction) ~= "function" then
    warn("[4SQ T7] Compilation failed:", scriptFunction)
    return
end

-- Execute
print("[4SQ T7] Starting...")

local executed, err = pcall(scriptFunction)

if not executed then
    warn("[4SQ T7] Execution failed:", err)
end
