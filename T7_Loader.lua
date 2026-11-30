-- \\ 4SQ T7 Pro Loader // --
-- MADE BY @WAKAS897

local SCRIPT_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/T7_Script.lua"
local SWITCH_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/T7_Switch.txt"

-- Shows a popup so you can see messages even without the console
local function say(msg)
    warn("[4SQ T7 Loader] " .. msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "4SQ T7 Loader", Text = msg, Duration = 6
        })
    end)
end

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
    say("Already running in this server.")
    return
end
env.FourSQ_T7_Job = game.JobId

-- Kill switch: the file must say ON (case, spaces and hidden characters are ignored)
local flag = get(SWITCH_URL)
if not flag then
    env.FourSQ_T7_Job = nil
    say("Could not reach the kill switch file. Try again.")
    return
end
if string.lower(flag):gsub("[^%a]", "") ~= "on" then
    env.FourSQ_T7_Job = nil
    say("Disabled by the author.")
    return
end

local source = get(SCRIPT_URL)
if not source then
    env.FourSQ_T7_Job = nil
    say("Could not download the script. Try again.")
    return
end

local fn, err = loadstring(source)
if not fn then
    env.FourSQ_T7_Job = nil
    say("Script error: " .. tostring(err))
    return
end

local ok, runErr = pcall(fn)
if not ok then
    env.FourSQ_T7_Job = nil
    say("Script crashed on start: " .. tostring(runErr))
end
