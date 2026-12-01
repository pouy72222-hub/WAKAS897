-- 4SQ T7 Loader

local STATUS_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/KillSwitch-4SQ.txt"
local SCRIPT_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/4SQ-T7.lua"

local function log(message)
    warn("[4SQ T7 Loader] " .. message)
end

local success, status = pcall(function()
    return game:HttpGet(STATUS_URL)
end)

if not success then
    log("Unable to reach GitHub. Execution cancelled.")
    return
end

status = status:gsub("%s+", ""):upper()

if status ~= "ON" then
    log("SCRIPT DISABLED BY WAKAS897")
    return
end

local downloaded, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not downloaded then
    log("Script download failed.")
    return
end

local compiled, result = loadstring(source)

if not compiled then
    log("Compilation failed: " .. tostring(result))
    return
end

log("Starting 4SQ T7.")
local executed, err = pcall(compiled)

if not executed then
    log("Execution error: " .. tostring(err))
end
