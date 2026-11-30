-- \\ 4SQ T7 Pro Loader // --
-- MADE BY @WAKAS897

local SCRIPT_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/4SQ_T7_Pro_UPDATED%20(1)%20(1).lua"
local SWITCH_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/killswitch.txt"

local function get(url)
    local ok, res = pcall(function()
        return game:HttpGet(url .. "?t=" .. tostring(os.time()))
    end)
    return ok and type(res) == "string" and res or nil
end

local flag = get(SWITCH_URL)
if not flag or string.lower((flag:gsub("%s+", ""))) ~= "on" then
    warn("[4SQ T7 Loader] Disabled by the author.")
    return
end

local source = get(SCRIPT_URL)
if not source then
    warn("[4SQ T7 Loader] Could not download the script.")
    return
end

local fn, err = loadstring(source)
if not fn then
    warn("[4SQ T7 Loader] Error: " .. tostring(err))
    return
end
fn()
