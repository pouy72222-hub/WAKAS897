-- T7 Loader: checks the kill switch, then loads the script.
local SCRIPT_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/script-t7.luau"
local STATUS_URL = "https://raw.githubusercontent.com/pouy72222-hub/WAKAS897/refs/heads/main/Killswitch.luau"

local genv = (type(getgenv) == "function" and getgenv()) or _G

-- Don't start twice
if genv.__4SQ_T7_RUNNING then return end

-- 1) Kill switch check (fails closed: no answer = don't run)
-- File must contain exactly ON to allow execution; anything else blocks it.
local okStatus, status = pcall(game.HttpGet, game, STATUS_URL .. "?t=" .. os.time())
if not okStatus or type(status) ~= "string" then
    warn("[T7] Could not reach status file; not starting.")
    return
end
status = status:gsub("%s+", ""):upper()
if status ~= "ON" then
    warn("[T7] Script is currently disabled.")
    return
end

-- 2) Download and run
local okSrc, src = pcall(game.HttpGet, game, SCRIPT_URL)
if not okSrc then warn("[T7] Download failed:", src) return end

local fn, err = loadstring(src)
if not fn then warn("[T7] Compile error:", err) return end

local okRun, runErr = pcall(fn)
if not okRun then warn("[T7] Runtime error:", runErr) end
