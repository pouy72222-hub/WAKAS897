-- 4SQ T7 Loader

local STATUS_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/KillSwitch-4SQ.txt"
local SCRIPT_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/4SQ-T7.lua"

local function log(message)
    warn("[4SQ T7 Loader] " .. tostring(message))
end

local function download(url)
    local cacheBuster = "?t=" .. tostring(os.time()) .. tostring(math.random(1000, 9999))
    return game:HttpGet(url .. cacheBuster)
end

-- Check GitHub status
local success, status = pcall(function()
    return download(STATUS_URL)
end)

if not success then
    log("Could not reach GitHub. Execution cancelled.")
    return
end

status = tostring(status):gsub("%s+", ""):upper()

if status ~= "ON" then
    log("SCRIPT DISABLED BY WAKAS897.")
    return
end

-- Download main script
local downloaded, source = pcall(function()
    return download(SCRIPT_URL)
end)

if not downloaded then
    log("Script download failed.")
    return
end

if type(source) ~= "string" or source == "" then
    log("Downloaded script is empty.")
    return
end

-- Compile script
if type(loadstring) ~= "function" then
    log("Your executor does not support loadstring.")
    return
end

local compiled, result = loadstring(source)

if not compiled then
    log("Compilation failed: " .. tostring(result))
    return
end

-- Execute script
log("Starting 4SQ T7...")

local executed, err = pcall(compiled)

if not executed then
    log("Execution error: " .. tostring(err))
end
