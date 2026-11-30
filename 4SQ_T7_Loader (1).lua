-- \\ 4SQ T7 Pro Loader // --
-- MADE BY @WAKAS897

local SCRIPT_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/4SQ_T7_Pro.lua"
local SWITCH_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/killswitch.txt"

local function get(url)
    for _ = 1, 3 do
        local ok, res = pcall(function()
            return game:HttpGet(url .. "?t=" .. tostring(os.time()))
        end)
        if ok and type(res) == "string" and #res > 0 then return res end
        task.wait(1)
    end
    return nil
end

-- Run only once per server
local env = (type(getgenv) == "function" and getgenv()) or _G
if env.FourSQ_T7_Job == game.JobId then
    warn("[4SQ T7 Loader] Already running in this server.")
    return
end
env.FourSQ_T7_Job = game.JobId

-- Kill switch: the file must say ON (case, spaces and hidden characters are ignored)
local flag = get(SWITCH_URL)
if not flag then
    warn("[4SQ T7 Loader] Could not reach the kill switch file.")
    env.FourSQ_T7_Job = nil
    return
end
if string.lower(flag):gsub("[^%a]", "") ~= "on" then
    warn("[4SQ T7 Loader] Disabled by the author.")
    env.FourSQ_T7_Job = nil
    return
end

local source = get(SCRIPT_URL)
if not source then
    warn("[4SQ T7 Loader] Could not download the script.")
    env.FourSQ_T7_Job = nil
    return
end

local fn, err = loadstring(source)
if not fn then
    warn("[4SQ T7 Loader] Error: " .. tostring(err))
    env.FourSQ_T7_Job = nil
    return
end
fn()
