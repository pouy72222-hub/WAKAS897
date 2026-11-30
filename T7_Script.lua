-- \\ 4SQ T7 Pro // --
-- MADE BY @WAKAS897 --

print("[4SQ T7] Delta execution started.")

-- \\ Define Variables // --
local SettingsPreset = { -- Settings will be generated from file unless: the file does not exist, FileSystem is set to false, your executor does not support files
    Prefix = ".",
    AutoCommands = {}, -- No prefix required
    KeyBinds = { -- Example: ["H"] = "-tphouse" or ["R"] = "reset me"

    },
    WhitelistedPlayers = {}, -- Legacy setting only; active whitelist is temporary and username-based.
    BlacklistedGear = {"BanHammer","Tool"},
    Debug = false,
    BannedPlayers = {},
    Disable3DRendering = false,
    FileSystem = true
}
local Settings = SettingsPreset
if Settings.Disable3DRendering then
    game:GetService("RunService"):Set3dRenderingEnabled(false)
end
local Variables = {
    KeyBinds = true -- This variable is controlled by the script, do not edit it.
}
local Characters = {"a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","0","1","2","3","4","5","6","7","8","9","!","\"","#","$","%","&","'","(",")","*","+",",","-",".","/",":",";","<","=",">","?","@","[","\\","]","^","_","`","{","|","}","~"," "}
local Functions = {}
local RemovedObjects = {}
local genv = (type(getgenv) == "function" and getgenv()) or _G
local ClientPlayers = game:GetService("Players")
local LocalPlayer = ClientPlayers.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
if not ClientPlayers.LocalPlayer then
    warn("[4SQ T7] This is a client script. Run it from a LocalScript/client environment, not a server Script.")
    return
end
local ChangeLogs = "Still retrieving the changelogs"
local Connections = {}
local Handler = {}
local Commands = {}
local Aliases = {}

-- Temporary username whitelist: memory-only; never loaded from or saved to disk.
-- Keys are canonical Roblox usernames (Player.Name), not display names.
local TemporaryWhitelist = {}
-- Permanent whitelist (added): never cleared by commands or settings.
-- Add usernames (lowercase, in quotes) or UserIds (numbers) like: ["name"] = true, [12345678] = true
local PermanentWhitelist = {
    ["wakas897"] = true,
}

function Functions:IsWhitelisted(playerOrName)
    local username
    if typeof(playerOrName) == "Instance" and playerOrName:IsA("Player") then
        username = playerOrName.Name
    elseif type(playerOrName) == "string" then
        username = playerOrName
    else
        return false
    end
    if PermanentWhitelist[string.lower(username)] then return true end
    if typeof(playerOrName) == "Instance" and PermanentWhitelist[playerOrName.UserId] then return true end
    return TemporaryWhitelist[string.lower(username)] == true
end

function Functions:HasWhitelistedPlayers()
    return next(TemporaryWhitelist) ~= nil
end

-- Resolve a unique online username prefix. Display names are deliberately not
-- used because they are not unique and can cause the wrong person to be added.
local function ResolveOnlineUsername(input)
    if type(input) ~= "string" or input == "" then
        return nil, "Enter a player's username."
    end
    local query = string.lower(input)
    local exact, matches = nil, {}
    for _, player in ipairs(ClientPlayers:GetPlayers()) do
        local username = string.lower(player.Name)
        if username == query then
            exact = player
            break
        elseif string.sub(username, 1, #query) == query then
            table.insert(matches, player)
        end
    end
    if exact then return exact end
    if #matches == 1 then return matches[1] end
    if #matches > 1 then
        local names = {}
        for _, player in ipairs(matches) do table.insert(names, player.Name) end
        return nil, "More than one match: " .. table.concat(names, ", ") .. ". Type more letters."
    end
    return nil, "No online username matches '" .. input .. "'."
end

-- \\ Define Functions // --
function Functions:RandomString(Length)
    local String = ""
    for i = 1 , Length do
        String ..= Characters[math.random(1, #Characters)]
    end
    return String
end

-- Legacy command sender. The "System" channel is the user's preferred
-- legacy route for admin commands that should not appear as normal chat text.
local ChatEvents = ReplicatedStorage:WaitForChild("DefaultChatSystemChatEvents", 5)
local SayMsg = ChatEvents and ChatEvents:WaitForChild("SayMessageRequest", 5)

local function sendLegacyMessage(msg)
    local ok = pcall(function()
        if SayMsg then
            SayMsg:FireServer(tostring(msg), "System")
        elseif LocalPlayer then
            LocalPlayer:Chat(tostring(msg))
        end
    end)
    return ok
end

local function findMatchedPlayer(input)
    if not input or input == "" then return nil end
    local query = string.lower(input)
    for _, plr in ipairs(ClientPlayers:GetPlayers()) do
        if string.find(string.lower(plr.Name), query, 1, true)
            or string.find(string.lower(plr.DisplayName), query, 1, true) then
            return plr.Name
        end
    end
    return input
end

-- Keep intentional h-announcements public; route other command strings
-- through the legacy sender above.
local function sendPublicMessage(String)
    local Player = LocalPlayer
    if not Player then
        warn("[4SQ T7] Chat is only available from a LocalScript/client.")
        return false
    end

    local PlayerGui = Player:FindFirstChildOfClass("PlayerGui")
    local LegacyChat = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    local SayMessage = LegacyChat and LegacyChat:FindFirstChild("SayMessageRequest")
    local TextChat = game:GetService("TextChatService")

    if PlayerGui and PlayerGui:FindFirstChild("Chat") and SayMessage then
        local ChatFrame = PlayerGui.Chat:FindFirstChild("Frame")
        if ChatFrame and ChatFrame.Visible then
            local ok, err = pcall(function()
                SayMessage:FireServer(tostring(String), "All")
            end)
            if not ok then warn("[4SQ T7] Public legacy chat failed:", err) end
            return ok
        end
    end

    local Channels = TextChat:FindFirstChild("TextChannels")
    local Channel = Channels and (Channels:FindFirstChild("RBXGeneral") or Channels:GetChildren()[1])
    if Channel then
        local ok, err = pcall(function()
            Channel:SendAsync(tostring(String))
        end)
        if not ok then warn("[4SQ T7] Public text chat failed:", err) end
        return ok
    end

    warn("[4SQ T7] No usable public chat channel was found.")
    return false
end

function Functions:Chat(String)
    String = tostring(String or "")
    local lower = string.lower(String)

    -- h-prefixed admin announcements are intentionally visible to everyone.
    if string.match(lower, "^%s*h%s") then
        return sendPublicMessage(String)
    end

    return sendLegacyMessage(String)
end

function Functions:Notification(TitleText, MessageText, DurationSeconds)
    local StarterGui = game:GetService("StarterGui")
    local ok, err = pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = tostring(TitleText or "4SQ T7"),
            Text = tostring(MessageText or ""),
            Duration = tonumber(DurationSeconds) or 4
        })
    end)
    if not ok then
        warn("[4SQ T7] Notification failed:", err)
    end
end

function Handler:CheckArguments(Table1, Table2)
    local Arguments = {}
    for i,v in Table1 do
        if string.sub(v, 1, 1) .. string.sub(v, -1) == "**" then
            table.insert(Arguments, {v,1})
        else
            table.insert(Arguments, {v,0})
        end
    end
    for i,v in Arguments do
        if not Table2[i] and v[2] == 1 then
            Functions:Notification("4SQ Argument Handler", "Missing or Invalid Argument #"..tostring(i), 5)
            return false
        end
    end
    return true
end

function Functions:IsItemAllowed(Item)
    local IsItemClassAllowed = (Item:IsA("BasePart") and not Item:IsA("Terrain")) or (Item:IsA("Model") and not Item:IsA("Workspace")) or Item:IsA("Folder") or Item:IsA("Smoke") or Item:IsA("Fire") or Item:IsA("Sparkles") or Item:IsA("DataModelMesh") or Item:IsA("Decal") or Item:IsA("Texture") or Item:IsA("ParticleEmitter") or Item:IsA("Highlight") or Item:IsA("SelectionBox") or Item:IsA("TextLabel") or Item:IsA("SurfaceGui") or Item:IsA("Light") or Item:IsA("Constraint") or Item:IsA("Attachment")
    if not IsItemClassAllowed or not Item:IsDescendantOf(workspace) then
        return false
    end
    return true
end

function Handler:AddCommand(Name, CommandTable, Function)
    Commands[string.lower(Name)] = {CommandTable, Function}
    -- Args is the property consumed by CheckArguments/RunCommand.
    CommandTable.Args = CommandTable.Args or CommandTable.Arguments or {}
    if CommandTable.Aliases and #CommandTable.Aliases > 0 then
        for i,v in CommandTable.Aliases do
            Aliases[string.lower(v)] = Name
        end
    end
    if not CommandTable.Description then
        CommandTable.Description = ""
    end
end

function Handler:RunCommand(CommandName, Arguments, FullString)
    CommandName = string.lower(tostring(CommandName or ""))
    Arguments = type(Arguments) == "table" and Arguments or {}
    FullString = tostring(FullString or "")
    if CommandName == "" then return false end

    -- Ignore the same command arriving twice within half a second (both chat listeners can fire) (added)
    local DupKey = CommandName .. "|" .. FullString
    if Functions.LastRun and Functions.LastRun.Key == DupKey and os.clock() - Functions.LastRun.Time < 0.5 then
        return false
    end
    Functions.LastRun = {Key = DupKey, Time = os.clock()}

    local ResolvedName = Aliases[CommandName] or CommandName
    local Command = Commands[string.lower(ResolvedName)]
    if not Command then
        Functions:Notification("4SQ Command Handler", "Invalid Command: " .. CommandName, 5)
        return false
    end

    if not Handler:CheckArguments(Command[1].Args, Arguments) then
        return false
    end

    -- A failing command is reported without breaking the shared chat/keybind listener.
    local Success, ErrorMessage = xpcall(function()
        Command[2](Arguments, FullString)
    end, function(err)
        return debug.traceback(tostring(err), 2)
    end)

    if not Success then
        warn("[4SQ T7] Command '" .. ResolvedName .. "' failed:\n" .. tostring(ErrorMessage))
        Functions:Notification("4SQ Command Error", "'" .. ResolvedName .. "' failed. Check the console.", 5)
        return false
    end
    return true
end

function f3x(tbl) -- f3x id: 142785488
    local player = LocalPlayer
    if not player then error("LocalPlayer is unavailable.") end

    local backpack = player:FindFirstChildOfClass("Backpack")
    local character = player.Character
    local tool = (backpack and backpack:FindFirstChild("Building Tools"))
        or (character and character:FindFirstChild("Building Tools"))

    if not tool then
        Functions:Chat("btools me")
        backpack = backpack or player:WaitForChild("Backpack", 3)
        tool = (backpack and backpack:WaitForChild("Building Tools", 3))
            or (player.Character and player.Character:FindFirstChild("Building Tools"))
    end
    if not tool then error("Building Tools did not arrive within the timeout.") end

    local SyncAPI = tool:WaitForChild("SyncAPI", 3)
    if not SyncAPI then error("Building Tools SyncAPI was not found.") end
    local ServerEndpoint = SyncAPI:WaitForChild("ServerEndpoint", 3)
    if not ServerEndpoint then error("Building Tools ServerEndpoint was not found.") end

    if tbl then return ServerEndpoint:InvokeServer(unpack(tbl)) end
end

function Functions:GetChildrenOfName(instance, name)
    local tbl = {}
    for i,v in instance:GetChildren() do
        if v.Name == name then
            table.insert(tbl, v)
        end
    end
    return tbl
end

function Functions:GetChildrenOfClass(instance, classname)
    local tbl = {}
    for i,v in instance:GetChildren() do
        if v:IsA(classname) then
            table.insert(tbl, v)
        end
    end
    return tbl
end

function gp(str)
    local function FilterWhitelist(list)
        local filtered = {}
        for _, player in ipairs(list) do
            if not Functions:IsWhitelisted(player) then
                table.insert(filtered, player)
            end
        end
        return filtered
    end
	if str and type(str) == "string" and str ~= "" then
		local players = game.Players:GetPlayers()
		if str:lower() == "all" then
			return FilterWhitelist(players)
		elseif str:lower() == "others" then
			table.remove(players, table.find(players, game.Players.LocalPlayer))
			return FilterWhitelist(players)
		elseif str:lower() == "me" then
			return FilterWhitelist({game.Players.LocalPlayer})
        elseif str:lower() == "friends" then
            for i = #players, 1, -1 do
                local ok, isFriend = pcall(function()
                    return players[i]:IsFriendsWith(game.Players.LocalPlayer.UserId)
                end)
                if not ok or not isFriend then table.remove(players, i) end
            end
            return FilterWhitelist(players)
        elseif str:lower() == "nonfriends" then
            local localIndex = table.find(players, game.Players.LocalPlayer)
            if localIndex then table.remove(players, localIndex) end
            for i = #players, 1, -1 do
                local ok, isFriend = pcall(function()
                    return players[i]:IsFriendsWith(game.Players.LocalPlayer.UserId)
                end)
                if ok and isFriend then table.remove(players, i) end
            end
            return FilterWhitelist(players)
        elseif str:lower() == "random" then
            players = FilterWhitelist(players)
            if #players == 0 then return {} end
            return {players[math.random(1, #players)]}
		else
			players = {}
			for i, v in game.Players:GetPlayers() do
				if v.Name:lower():sub(1, str:len()) == str:lower() or v.DisplayName:lower():sub(1, str:len()) == str:lower() then
					table.insert(players, v)
				end
			end
			return FilterWhitelist(players)
		end
	else
		return {}
	end
end

function Functions:IsDescendantOfPlayerCharacter(instance)
    if not instance then return false end
    local character = instance:FindFirstAncestorOfClass("Model")
    if not character then return false end
    return game:GetService("Players"):GetPlayerFromCharacter(character) ~= nil
end

function Functions:WaitForChildOfClass(instance, classname, timeout)
    for i,v in instance:GetChildren() do
        if v:IsA(classname) then
            return v
        end
    end
    local start = os.clock()
    local found
    local connection
    connection = instance.ChildAdded:Connect(function(child)
        if child:IsA(classname) then
            found = child
        end
    end)
    while not found do
        if timeout and (os.clock() - start) >= timeout then
            connection:Disconnect()
            return nil
        end
        task.wait()
    end
    connection:Disconnect()
    return found
end

function Functions:RegenerateSettings()
    if not SettingsPreset.FileSystem then return end
    local write = (genv and genv.writefile) or writefile
    if type(write) ~= "function" then
        warn("[4SQ T7 File Manager]: File writing is unavailable; settings remain in memory.")
        return
    end
    local success, Encoded = pcall(function()
        return game:GetService("HttpService"):JSONEncode(Settings)
    end)
    if success and Encoded then
        local ok, err = pcall(write, "4SQ-T7/Settings.json", Encoded)
        if ok then
            print("[4SQ T7 File Manager]: Updated Settings.json")
        else
            warn("[4SQ T7 File Manager]: Failed to write settings:", err)
        end
    else
        warn("[4SQ T7 File Manager]: Failed to encode Settings.")
    end
end

task.spawn(function()
    local ok, result = pcall(function()
        return game:HttpGet("https://raw.githubusercontent.com/blueskykah/4SQ-T7/refs/heads/main/ChangeLog")
    end)
    ChangeLogs = (ok and result) or "Failed to retrieve ChangeLogs"
end)

if genv and type(genv.sethiddenproperty) == "function" then
    pcall(genv.sethiddenproperty, workspace, "SignalBehavior", Enum.SignalBehavior.Immediate)
    print("Set signal behavior to immediate.")
end

local FileAPI = genv or {}
local canUseFiles = type(FileAPI.isfolder) == "function"
    and type(FileAPI.makefolder) == "function"
    and type(FileAPI.writefile) == "function"
    and type(FileAPI.isfile) == "function"
    and type(FileAPI.readfile) == "function"
    and SettingsPreset.FileSystem

if canUseFiles then
    print("[4SQ T7 File Manager]: Creating and/or initializing files...")
    local ok, err = pcall(function()
        if not FileAPI.isfolder("4SQ-T7") then
            FileAPI.makefolder("4SQ-T7")
        end
        if not FileAPI.isfile("4SQ-T7/Settings.json") then
            local encoded = game:GetService("HttpService"):JSONEncode(SettingsPreset)
            FileAPI.writefile("4SQ-T7/Settings.json", encoded)
        else
            local decoded = game:GetService("HttpService"):JSONDecode(FileAPI.readfile("4SQ-T7/Settings.json"))
            if type(decoded) == "table" then
                Settings = decoded
            end
        end
    end)
    if not ok then
        warn("[4SQ T7 File Manager]: Settings load failed; using defaults:", err)
        Settings = SettingsPreset
    else
        print("[4SQ T7 File Manager]: Settings initialized.")
    end
else
    print("[4SQ T7 File Manager]: File APIs unavailable; using preset settings.")
end

-- Restore missing or invalid settings keys so older Settings.json files remain compatible.
if type(Settings) ~= "table" then Settings = {} end
Settings.WhitelistedPlayers = {} -- Never persist or restore whitelist entries.
for key, defaultValue in pairs(SettingsPreset) do
    if Settings[key] == nil then
        Settings[key] = defaultValue
    end
end
for _, key in ipairs({"AutoCommands", "KeyBinds", "WhitelistedPlayers", "BlacklistedGear", "BannedPlayers"}) do
    if type(Settings[key]) ~= "table" then
        Settings[key] = table.clone(SettingsPreset[key])
    end
end
if type(Settings.Prefix) ~= "string" or Settings.Prefix == "" then
    Settings.Prefix = SettingsPreset.Prefix
end
Settings.Prefix = "." -- Keep the requested dot command prefix even if an older settings file used "-".

-- \\ Commands // --

Handler:AddCommand("wakacommands", {
    Args = {},
    Aliases = {"wcmds"},
    Description = "WAKAS897 Commands"
}, function()

    local Str = [[
========== WAKAS897 CMDS ==========

-- PREFIX IS (-) --
-- SAY -PERM TO ACTIVE PERM ADMIN --
-- CHANGE PREFIX BY SAYING -prefix . --

--- KICK SETUPS ---        
ypg - setup skateboard kick      
ypj - setup potato kick
        
--- KICK METHODS ---        
ban (username) - perm kick a player everytime they join you anywhere - must have ypg (skateboardsetup)
rk / pkick (username) - kick a player using potato kick method - mostly dont work       
py / kick (username) - kicks a player using skateboard method (OP)           
kick all - kicks everyone in the server execpt you and whitelisted players using skateboard kick
swordk (username) - swordkick method on a player that crashes his client

--- MAIN / FUN ---
bswap (username) - swap your body with someone else
strike (username) - airstrike gear 20 at once at a target
rope (username) - rope someone to you - must reset yourself when used once then use command again to work
nuke (username) - explode a player 15 times very fast Continuously
mclr - clear everythung from workspace/map execpt the house and pads
void (username) - teleports you to void teleport player to u teleport you back

--- PADS / ADMIN ---
pads - get all admin pads for once
lgrab - loopgrab all 9 pads Continuously     
stoplgrab - stop taking Continuously pads
unperm - stop taking 3 pads

--- ANTIS ---       
antis2 - anti seizure,freeze,blind.fling,teleport,control,jail,char,name - use same command again to disable it
antis - anti kill anti obby kill anti punish anti jail anti Freeze   
stopantis - stop antis
antikick - anti skateboard and potato kick works even on untouchable players       
stopantikick - disbales antikick
antibanhammer - remove player rightarm and respawn when banahmemr appear in backpack
stopantibanhammer - disables the antibanhammer

--- BAN / UNBAN ---
idban (playerid) - bans a player even if offline good for server crashers
unban (playerid) - unban a player by id even when offline
banlist - print id banned players to console
clrbans - clear all banned ids from banlist - unban everyone

--- GEARBAN / UNGEARBAN     
gb (username) - gearban player by removing his rightarm and respawning him works on untouchable too
ungb (username) - disable gearban

--- KICK HAMMER / JAIL HAMMER ---
kickh - kick banhammer kick anyone that touch it - must have skateboardsetup (ypg) already and no gears in backpack to work!!
jailh - fake banhammer jail and furry anyone touch it
banhmr (username) -teleport you to a player and fake ban him

--- LAG / CRASH ---
lag - lag server using multiple vampire vanquisher gear
crash  - you must have a very laggy map on loadmap/3 for this to work and uses clag to lag server while loading laggy map - clicks regen button,Announcement,fogend 0,time 0     
stopcrash - it clear all parts in the server and disables the crash fix,clr
clag - spawn ton of the taxi car gear to lag server
glag - gets you coin pot and size you 10 and keep spawning coins to lag server

--- SOFTLOCK ---       
lk (username) - softlock a player using setgrav blind punish in the sky       
unlk (username) - disables the lock on the player

--- SPAM COMMANDS ---
spam . (command) (username) - spam a command - example:spam . respawn waka      
stopspam - disbales the spam

--- SERVERLOCK ---      
sl skat - all players who join will be automatically kicked via skateboard method

--- SERVER PROTECTION ---
sprotection - enables global protection for all in the server       
unsprotection - disables global protection; whitelist protection stays on

--- WHITELIST ---     
whitelist (username) - gearban kick nuke everythung harmful skip them protection also work for them automatically - shortcut - wl (username)    
unwhitelist (username) - disables whitelist - shortcut - unwl (username)

--- SERVER MESSAGES ---     
msg (message) - uses the m and h command multiple times with the message 
xc (message) - message using \n

--- JOIN AND LEAVE MESSAGES     
jm - activates join messages for every player join or leave      
unjm - disables join messages

--- VMP ---        
vmp - start visualiser on yourself
vmp (username) - start visualiser on a player
stopvmp - stop the vmp orbit
vmpm0 - circle orbit
vmpm1 - spiral
vmpm2 - raised sprial
vmpm3 - wobbling orbit
vmpm4 - Vertical wave orbit
vmpw - waves orbit
vmps (number) - change rotation speed
vmpto (username) chnage orbit target
vmpcolor cyan,orange,pink,purple,yellow,black,white,magenta,green,blue,red
vmpcolor (number) (number) (number) - custom rgb color for orbit

--- MESH / DELETE ---
delws- mesh everything in workspace to 0 so map become invisible house,obby,obbybox,grids,Build_Stuff
delhouse - mesh every house part to 0 so it becomes invisible
delobby - mesh obby and obbybox so it becomes invisible

--- DRAWING ---
draw - a draw tool uses f3x parts to draw
brushsize (number) change the parts size when drawing
brushc (number) (number) (number)
removedraw - remove draw tool

--- VISUALS ---
skybox (id) - makes a skybox with your image id
rainbow - rainbow skybox,fogend,house,baseplate,players,music,gear all rainbow carpet,annoucment rainbow started
stoprainbow - uses mclr to clear all parts fix,clr,reset all

--- WEATHER ---        
storm - set a weather      
sunset - set a weather
sunrise - set a weather

--- TELEPORTS ---        
tphouse - teleport to the middle of the house

--- SCRIPT SHOWOFF ---        
xcv - showcase script
xcvoff - stopshowcase

--- EXTRAS ---
rspy - remotespy
ct - click teleport tool
antiafk - no idle kick

--- INFO ---
Whitelisted players dont get gearbanned,nuked,kicked,banned - Whitelisted player have automatically all basic antis
You automatically have 1 perm pad and cant disable it
You can beat other exploiters using spam command to punish them and click regen using reg command and then kick them
Some command ideas from kohlsnoob!
Discord waka00095   
==========================================
]]

    print(Str)

    Functions:Notification(
        "WAKAS897",
        "Commands printed to console!",
        5
    )
end)

Handler:AddCommand("lk", {Args = {"*Player"}, Aliases = {}, Description = "Runs setgrav, punish and blind until unlk."}, function(Arguments, FullString)
    local Targets = gp(Arguments[1])
    if #Targets == 0 then
        Functions:Notification("Whitelist", "No eligible targets found.", 3)
        return
    end

    Variables.LKLoop = true
    task.spawn(function()
        for i = 1, 10000 do
            if not Variables.LKLoop then break end
            for _, TargetPlayer in ipairs(Targets) do
                if TargetPlayer.Parent == game.Players and not Functions:IsWhitelisted(TargetPlayer) then
                    Functions:Chat("setgrav " .. TargetPlayer.Name .. " -20e20")
                    task.wait(0.1)
                    Functions:Chat("blind " .. TargetPlayer.Name)
                    task.wait(0.2)
                    Functions:Chat("punish " .. TargetPlayer.Name)
                end
            end
            if i < 10000 then task.wait(2) end
        end
        Variables.LKLoop = false
    end)
end)

Handler:AddCommand("lag", {
    Args = {},
    Aliases = {""},
    Description = "Starts a controlled Parts performance test."
}, function(Arguments, FullString)

    if Variables.PartTest then
        return
    end

    local Player = game.Players.LocalPlayer
    local Character = Player.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")

    if not Root then return end

    Variables.PartTest = true
    Variables.PartTestFolder = Instance.new("Folder")
    Variables.PartTestFolder.Name = "4SQ_PartTest"
    Variables.PartTestFolder.Parent = workspace

    task.spawn(function()
        for i = 1, 100 do
            if not Variables.PartTest then break end

            local Part = Instance.new("Part")
            Part.Name = "PerformanceTest"
            Part.Size = Vector3.new(4, 4, 4)
            Part.Anchored = true
            Part.CanCollide = false
            Part.CanTouch = false
            Part.Position = Root.Position + Vector3.new(
                math.random(-40, 40),
                math.random(5, 40),
                math.random(-40, 40)
            )
            Part.Parent = Variables.PartTestFolder

            task.wait(0.05)
        end
    end)
end)

Handler:AddCommand("unlk", {Args = {}, Aliases = {}, Description = "Stops the LK loop."}, function(Arguments, FullString)
    Variables.LKLoop = false
end)

Handler:AddCommand("mclr", {
    Args = {},
    Aliases = {},
    Description = "Removes all non-player BaseParts."
}, function()

    local Players = game:GetService("Players")
    local Terrain = workspace.Terrain

    Functions:Notification("CLR", "Scanning workspace...", 3)

    local ToBeRemoved = {}

    local function IsCharacterPart(Object)
        local Current = Object

        while Current and Current ~= workspace do
            if Current:IsA("Model")
                and Players:GetPlayerFromCharacter(Current) then
                return true
            end

            Current = Current.Parent
        end

        return false
    end

    for _, Object in ipairs(workspace:GetDescendants()) do
        if Object:IsA("BasePart")
            and Object ~= Terrain
            and not Object:IsDescendantOf(Terrain)
            and not IsCharacterPart(Object) then

            table.insert(ToBeRemoved, Object)
        end
    end

    print("[CLR] Parts found:", #ToBeRemoved)

    if #ToBeRemoved == 0 then
        Functions:Notification("CLR", "No removable parts found.", 4)
        return
    end

    local Removed = 0
    local Failed = 0

    -- Send manageable batches through the existing F3X function.
    for i = 1, #ToBeRemoved, 100 do
        local Batch = {}

        for j = i, math.min(i + 99, #ToBeRemoved) do
            local Object = ToBeRemoved[j]

            if Object and Object.Parent then
                table.insert(Batch, Object)
            end
        end

        if #Batch > 0 then
            local Success, ErrorMessage = pcall(function()
                f3x({"Remove", Batch})
            end)

            if Success then
                Removed += #Batch
            else
                Failed += #Batch
                warn("[CLR] F3X removal failed:", ErrorMessage)
            end

            task.wait(0.15)
        end
    end

    print("[CLR] Removal requests:", Removed, "Failed:", Failed)

    Functions:Notification(
        "CLR",
        "Processed " .. Removed .. " parts. Failed: " .. Failed,
        5
    )
end)

Handler:AddCommand("clag", {
    Args = {},
    Aliases = {},
    Description = "Gets and activates all Speedster gears together."
}, function()

    local Player = game:GetService("Players").LocalPlayer
    local Backpack = Player:FindFirstChildOfClass("Backpack")

    if not Backpack then
        return
    end

    local GearId = "253519495"
    local Amount = 50
    local Gears = {}

    -- Request 50 gears
    for i = 1, Amount do
        Functions:Chat("gear me " .. GearId)
        task.wait(0.15)
    end

    -- Wait until all requested gears arrive
    local Timeout = os.clock() + 30

    repeat
        Gears = {}

        for _, Tool in ipairs(Backpack:GetChildren()) do
            if Tool:IsA("Tool") and Tool.Name ~= "" then
                table.insert(Gears, Tool)
            end
        end

        task.wait(0.1)
    until #Gears >= Amount or os.clock() >= Timeout

    -- Equip all collected gears
    for _, Tool in ipairs(Gears) do
        if Tool.Parent == Backpack then
            Tool.Parent = Player.Character
        end
    end

    -- Activate all together
    for _, Tool in ipairs(Gears) do
        task.spawn(function()
            pcall(function()
                Tool:Activate()
            end)
        end)
    end
end)

-- DRAWING
local DrawTool
local DrawConnections = {}
local DrawActive = false
local BrushSize = 1
local BrushColor = Color3.fromRGB(255, 255, 255)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local function StopDrawing()
    DrawActive = false

    for _, Connection in pairs(DrawConnections) do
        Connection:Disconnect()
    end
    table.clear(DrawConnections)

    if DrawTool then
        DrawTool:Destroy()
        DrawTool = nil
    end
end

Handler:AddCommand("draw", {
    Args = {},
    Aliases = {"startdraw"},
    Description = "Equips the F3X drawing tool."
}, function()
    if DrawTool then
        return
    end

    DrawActive = true

    DrawTool = Instance.new("Tool")
    DrawTool.Name = "Draw"
    DrawTool.RequiresHandle = false
    DrawTool.CanBeDropped = false
    DrawTool.Parent = LocalPlayer.Backpack

    local Equipped = false
    local Pressing = false
    local LastDraw = 0

    DrawConnections[#DrawConnections + 1] =
        DrawTool.Equipped:Connect(function()
            Equipped = true
        end)

    DrawConnections[#DrawConnections + 1] =
        DrawTool.Unequipped:Connect(function()
            Equipped = false
            Pressing = false
        end)

    DrawConnections[#DrawConnections + 1] =
        UIS.InputBegan:Connect(function(Input, Processed)
            if Processed or not Equipped then return end

            if Input.UserInputType == Enum.UserInputType.MouseButton1
            or Input.UserInputType == Enum.UserInputType.Touch then
                Pressing = true
            end
        end)

    DrawConnections[#DrawConnections + 1] =
        UIS.InputEnded:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1
            or Input.UserInputType == Enum.UserInputType.Touch then
                Pressing = false
            end
        end)

    task.spawn(function()
        while DrawActive and DrawTool and DrawTool.Parent do
            if Equipped and Pressing and os.clock() - LastDraw >= 0.12 then
                LastDraw = os.clock()

                local Hit = Mouse.Hit
                local Part = f3x({
                    "CreatePart",
                    "Normal",
                    Hit,
                    workspace
                })

                if Part then
                    f3x({
                        "SyncResize",
                        {{
                            Part = Part,
                            CFrame = Hit,
                            Size = Vector3.new(BrushSize, BrushSize, BrushSize)
                        }}
                    })

                    f3x({
                        "SyncColor",
                        {{
                            Part = Part,
                            Color = BrushColor,
                            UnionColoring = true
                        }}
                    })
                end
            end

            task.wait(0.03)
        end
    end)
end)

Handler:AddCommand("removedraw", {
    Args = {},
    Aliases = {"stopdraw"},
    Description = "Stops the drawing tool."
}, function()
    StopDrawing()
end)

Handler:AddCommand("brushsize", {
    Args = {"*Number*"},
    Aliases = {"bsize"},
    Description = "Changes drawing brush size."
}, function(Arguments)
    local Size = tonumber(Arguments[1])
    if not Size then return end

    BrushSize = math.clamp(Size, 0.2, 20)
end)

Handler:AddCommand("brushc", {
    Args = {"*R*", "*G*", "*B*"},
    Aliases = {"brushcolor"},
    Description = "Changes drawing brush colour."
}, function(Arguments)
    local R = tonumber(Arguments[1])
    local G = tonumber(Arguments[2])
    local B = tonumber(Arguments[3])

    if not R or not G or not B then return end

    BrushColor = Color3.fromRGB(
        math.clamp(R, 0, 255),
        math.clamp(G, 0, 255),
        math.clamp(B, 0, 255)
    )
end)

-- SKYBOX
local SkyboxPart

Handler:AddCommand("skybox", {
    Args = {"*ImageID*"},
    Aliases = {"sb"},
    Description = "Creates or changes the F3X skybox."
}, function(Arguments)
    local ImageID = tonumber(Arguments[1])
    if not ImageID then return end

    if not SkyboxPart or not SkyboxPart.Parent then
        SkyboxPart = f3x({
            "CreatePart",
            "Normal",
            CFrame.new(0, 0, 0),
            workspace
        })

        if not SkyboxPart then return end

        f3x({"CreateMeshes", {{Part = SkyboxPart}}})

        f3x({
            "SyncMesh",
            {{
                Part = SkyboxPart,
                MeshType = Enum.MeshType.FileMesh,
                Scale = Vector3.new(-10000, -10000, -10000)
            }}
        })

        f3x({"SetName", {SkyboxPart}, "skybox"})
    end

    f3x({
        "SyncMesh",
        {{
            Part = SkyboxPart,
            TextureId = "rbxthumb://type=Asset&id="
                .. ImageID .. "&w=420&h=420"
        }}
    })
end)

Handler:AddCommand("clearsettings", {Args = {}, Aliases = {}, Description = "Clears the Settings.json file and generates a new one from the preset config"}, function()
    Settings = table.clone(SettingsPreset)
    Settings.AutoCommands = {}
    Settings.KeyBinds = {}
    Settings.WhitelistedPlayers = {}
    Settings.BlacklistedGear = table.clone(SettingsPreset.BlacklistedGear)
    Settings.BannedPlayers = {}
    Functions:RegenerateSettings()
    Functions:Notification("4SQ T7", "Settings reset to defaults.", 3)
end)

Handler:AddCommand("ct", {
    Description = "Gives you a click-teleport tool",
    Args = {}
}, function()
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local mouse = player:GetMouse()

    local tool = Instance.new("Tool")
    tool.Name = "Click Teleport"
    tool.RequiresHandle = false
    tool.Parent = player.Backpack

    tool.Activated:Connect(function()
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if root and mouse.Hit then
            root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
        end
    end)
end)

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

Handler:AddCommand("prefix", {Args = {"*Prefix*"}, Aliases = {}, Description = "Changes the prefix (1 character for now.)"}, function(Arguments, FullString)
    local Prfx = Arguments[1]
    if string.len(Prfx) > 1 then
        Functions:Notification("4SQ T7", "Prefix must be 1 character.", 3)
        return
    end
    Settings.Prefix = Prfx
    Functions:RegenerateSettings()
end)

Handler:AddCommand("changelogs", {Args = {}, Aliases = {}, Description = "Lists the changelogs in the developer console."}, function(Arguments, FullString)
    print(ChangeLogs)
end)

Handler:AddCommand("autorun", {Args = {"*String*"}, Aliases = {}, Description = "This will add a 4SQ command to be automatically ran/chatted on execute"}, function(Arguments, FullString)
    table.insert(Settings.AutoCommands, FullString)
    print("[4SQ T7]: Added \""..FullString.."\" to AutoCommands")
    Functions:RegenerateSettings()
end)

Handler:AddCommand("listautorun", {Args = {}, Aliases = {}, Description = "Lists all commands inside Settings.AutoCommands"}, function(Arguments, FullString)
    local str = "\n"
    for i,v in Settings.AutoCommands do
        str ..= Settings.Prefix..v.."\n"
    end
    print(str)
end)

Handler:AddCommand("sunset", {Args = {}, Aliases = {}, Description = "Creates a sunset preset."}, function(Arguments, FullString)
    Functions:Chat("/c system")
    Functions:Chat("time 7")
    task.wait(0.1)
    Functions:Chat("brightness 2")
    task.wait(0.1)
    Functions:Chat("ambient 1 0.5 0.5")
task.wait(0.1)
-- DisableCSystem was not defined in this framework; the preset is complete without it.
end)

local antis2Enabled = false
local antis2Connections = {}

local function track(connection)
    table.insert(antis2Connections, connection)
    return connection
end

local function clearAntis2()
    for _, connection in ipairs(antis2Connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(antis2Connections)
end

Handler:AddCommand("antis2", {
    Args = {},
    Aliases = {"antis"},
    Description = "Toggles all seven anti protections."
}, function(Arguments, FullString)

    antis2Enabled = not antis2Enabled

    if not antis2Enabled then
        clearAntis2()
        Functions:Chat("ANTIS2 disabled.")
        return
    end

    clearAntis2()

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

    -- ANTI BLIND
    local function removeBlind(obj)
        if not antis2Enabled or obj.Name ~= "EFFECTGUIBLIND" then return end

        RunService.Heartbeat:Wait()

        if antis2Enabled and obj.Parent then
            obj:Destroy()
            Functions:Chat("Anti Blind saved you.")
        end
    end

    local blind = PlayerGui:FindFirstChild("EFFECTGUIBLIND")
    if blind then blind:Destroy() end

    track(PlayerGui.ChildAdded:Connect(removeBlind))


    -- ANTI TELEPORT
    local invalidStates = {
        Enum.HumanoidStateType.Freefall,
        Enum.HumanoidStateType.Jumping,
        Enum.HumanoidStateType.Landed
    }

    local function setupAntiTeleport(char)
        local humanoid = char:WaitForChild("Humanoid")
        local root = char:WaitForChild("HumanoidRootPart")
        if not antis2Enabled then return end

        local lastPosition = root.CFrame

        track(RunService.RenderStepped:Connect(function(dt)
            if not antis2Enabled or not root.Parent then return end

            local distance = (root.Position - lastPosition.Position).Magnitude
            local limit = (humanoid.WalkSpeed * 1.5) * dt

            if distance > limit
                and not table.find(invalidStates, humanoid:GetState()) then
                root.CFrame = lastPosition
            end

            lastPosition = root.CFrame
        end))
    end


    -- ANTI FLING
    local function setupAntiFling(char)
        local root = char:WaitForChild("HumanoidRootPart")
        local humanoid = char:WaitForChild("Humanoid")
        if not antis2Enabled then return end

        track(root.ChildAdded:Connect(function(obj)
            if not antis2Enabled or obj.Name ~= "BFRC" then return end

            humanoid.Sit = false
            RunService.Heartbeat:Wait()

            if not antis2Enabled then return end

            if obj.Parent then obj:Destroy() end

            if root.Parent then
                root.Velocity = Vector3.zero
                root.AssemblyLinearVelocity = Vector3.zero
            end

            Functions:Chat("Anti Fling saved you.")
        end))
    end


    -- ANTI CHAR
    local function setupAntiChar(char)
        if not antis2Enabled then return end

        local function AppearanceChanged()
            if not antis2Enabled then return end
            if LocalPlayer.Character ~= char then return end

            sendLegacyMessage("re")
        end

        local function CheckAppearance(Object)
            if Object:IsA("Accessory")
                or Object:IsA("Shirt")
                or Object:IsA("Pants")
                or Object:IsA("ShirtGraphic")
                or Object:IsA("BodyColors")
                or Object:IsA("CharacterMesh")
                or Object:IsA("Decal")
                or Object:IsA("SpecialMesh") then

                AppearanceChanged()
            end
        end

        track(char.DescendantAdded:Connect(CheckAppearance))
        track(char.DescendantRemoving:Connect(CheckAppearance))
    end


    -- ANTI NAME
    local function setupAntiName()
        if not antis2Enabled then return end

        local OriginalName = LocalPlayer.Name
        local OriginalDisplayName = LocalPlayer.DisplayName
        local NamePunishing = false

        local function CheckName()
            if not antis2Enabled then return end
            if NamePunishing then return end

            if LocalPlayer.Name ~= OriginalName
                or LocalPlayer.DisplayName ~= OriginalDisplayName then

                NamePunishing = true

                sendLegacyMessage("unname me")

                task.delay(1, function()
                    NamePunishing = false
                end)
            end
        end

        track(LocalPlayer:GetPropertyChangedSignal("Name"):Connect(CheckName))
        track(LocalPlayer:GetPropertyChangedSignal("DisplayName"):Connect(CheckName))
    end


    -- ANTI FREEZE
    local function setupAntiFreeze(char)
        local humanoid = char:WaitForChild("Humanoid")
        local root = char:WaitForChild("HumanoidRootPart")
        if not antis2Enabled then return end

        local speed = 16

        track(humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if humanoid.WalkSpeed ~= 0 then
                speed = humanoid.WalkSpeed
            end
        end))

        track(root:GetPropertyChangedSignal("Anchored"):Connect(function()
            if not antis2Enabled or not root.Anchored then return end

            sendLegacyMessage("thaw me")
            RunService.Heartbeat:Wait()

            if not antis2Enabled then return end

            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.Anchored = false
                end
            end

            humanoid.WalkSpeed = speed
            Functions:Chat("Anti Freeze saved you.")
        end))
    end


    -- ANTI CONTROL
    local function setupAntiControl(char)
        local torso = char:WaitForChild("Torso", 5)
        if not torso or not antis2Enabled then return end

        track(torso.ChildAdded:Connect(function(obj)
            if not antis2Enabled or obj.Name ~= "Weld" then return end

            local ownChar = LocalPlayer.Character
            local ownTorso = ownChar and ownChar:FindFirstChild("Torso")
            if not ownTorso then return end

            local target

            if obj.Part0 == ownTorso then
                target = obj.Part1 and obj.Part1.Parent
            elseif obj.Part1 == ownTorso then
                target = obj.Part0 and obj.Part0.Parent
            end

            if target then
                sendLegacyMessage("respawn " .. target.Name)
                sendLegacyMessage("re")
            end
        end))
    end

    local function connectPlayer(player)
        if player.Character then
            task.spawn(setupAntiControl, player.Character)
        end

        track(player.CharacterAdded:Connect(setupAntiControl))
    end

    for _, player in ipairs(Players:GetPlayers()) do
        connectPlayer(player)
    end

    track(Players.PlayerAdded:Connect(connectPlayer))


    -- ANTI JAIL
    sendLegacyMessage("unjail")

    track(workspace.ChildAdded:Connect(function(obj)
        if not antis2Enabled then return end

        if obj.Name == LocalPlayer.Name .. "'s jail" then
            sendLegacyMessage("unjail me")
            RunService.Heartbeat:Wait()

            if obj.Parent then obj:Destroy() end

            Functions:Chat("Anti Jail saved you.")
        end
    end))


    -- ANTI SEIZURE
    sendLegacyMessage("unseizure me")

    local function setupAntiSeizure(char)
        track(char.ChildAdded:Connect(function(obj)
            if not antis2Enabled or obj.Name ~= "SeizureBase" then return end

            sendLegacyMessage("unseizure me")

            obj.Destroying:Wait()

            if antis2Enabled then
                Functions:Chat("Anti Seizure saved you.")
            end
        end))
    end


    -- CHARACTER SETUP
    local function setupCharacter(char)
        if not antis2Enabled then return end

        task.spawn(setupAntiTeleport, char)
        task.spawn(setupAntiFling, char)
        task.spawn(setupAntiChar, char)
        task.spawn(setupAntiFreeze, char)
        task.spawn(setupAntiSeizure, char)
    end

    setupAntiName()

    if LocalPlayer.Character then
        setupCharacter(LocalPlayer.Character)
    end

    track(LocalPlayer.CharacterAdded:Connect(setupCharacter))

    Functions:Chat("ANTIS2 enabled. All seven protections active.")
end)

Handler:AddCommand("storm", {Args = {}, Aliases = {}, Description = "Creates a storm preset."}, function(Arguments, FullString)
    Functions:Chat("/c system")
    Functions:Chat("time 0")
    task.wait(0.1)
    Functions:Chat("fogend 700")
    task.wait(0.1)
    Functions:Chat("fogcolor 1 2 3")
    task.wait(0.1)
    Functions:Chat("music 6767192500")
end)

Handler:AddCommand("rope", {
    Args = {"Player"},
    Aliases = {},
    Description = "Makes selected players your pets."
}, function(Arguments, FullString)

    local Targets = gp(Arguments[1])
    if not Targets or #Targets == 0 then return end

    local Character = LocalPlayer.Character
    local RightArm = Character and (
        Character:FindFirstChild("Right Arm")
        or Character:FindFirstChild("RightHand")
    )

    if not RightArm then
        Functions:Chat("Right arm not found.")
        return
    end

    local Heads = {}

    for _, Target in ipairs(Targets) do
        if Target == LocalPlayer then
            Functions:Chat("You cannot leash yourself.")
        elseif Target.Character then
            local Head = Target.Character:FindFirstChild("Head")

            if Head then
                table.insert(Heads, Head)
                sendLegacyMessage("stun " .. Target.Name)
            end
        end
    end

    if #Heads > 0 then
        f3x({
            "CreateConstraints",
            Heads,
            {},
            RightArm,
            "RopeConstraint"
        })
    end
end)

Handler:AddCommand("bswap", {
    Args = {"**Player**"},
    Aliases = {},
    Description = "Swaps your character and another player's character."
}, function(Arguments, FullString)
    local target = FindPlayer(Arguments[1])

    if target and target:IsA("Player") then
        sendLegacyMessage("char me " .. tostring(target.UserId))
        sendLegacyMessage("char " .. target.Name .. " " .. tostring(LocalPlayer.UserId))
        sendLegacyMessage("name " .. target.Name .. " " .. LocalPlayer.DisplayName)
        sendLegacyMessage("name me " .. target.DisplayName)

        Functions:Chat("Body swapped.")
    else
        Functions:Chat("Player not found.")
    end
end)

Handler:AddCommand("rspy", {
    Args = {},
    Aliases = {},
    Description = "Loads remote spy."
}, function(Arguments, FullString)

    Functions:Chat("Loading remote spy...")

    local Success, Error = pcall(function()
        loadstring(game:HttpGet(
            "https://gitlab.com/upio/cobalt/-/releases/permalink/latest/downloads/Cobalt.luau"
        ))()
    end)

    if not Success then
        warn("[4SQ T7] Remote spy failed:", Error)
    end
end)

--==================================================
-- VMP VISUALISER
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local VMP = {
    Running = false,
    Parts = {},
    Folder = nil,
    Connection = nil,

    Target = LocalPlayer,
    Mode = 0,
    Radius = 20,
    Speed = 0.01,
    Axis = "y",
    Waves = false,

    Angle = 0,
    A = 0,
    Woah = 0,
    WaveTime = 0,

    Colour = Color3.fromRGB(255, 255, 255),
    Rainbow = false
}

local VMP_AMOUNT = 20

--==================================================
-- PLAYER TARGETING
--==================================================

local function FindVMPTarget(Name)
    if not Name or Name == "" then
        return LocalPlayer
    end

    Name = string.lower(tostring(Name))

    if Name == "me" or Name == "self" or Name == "off" then
        return LocalPlayer
    end

    for _, Player in ipairs(Players:GetPlayers()) do
        if string.lower(Player.Name) == Name then
            return Player
        end
    end

    for _, Player in ipairs(Players:GetPlayers()) do
        if string.lower(Player.Name):sub(1, #Name) == Name
        or string.lower(Player.DisplayName):sub(1, #Name) == Name then
            return Player
        end
    end

    return LocalPlayer
end

local function GetVMPRoot(Player)
    if not Player then return nil end

    local Character = Player.Character
    return Character and Character:FindFirstChild("HumanoidRootPart")
end

--==================================================
-- F3X COLOUR
--==================================================

local function GetVMPCore()
    local Tool = LocalPlayer.Backpack:FindFirstChild("Building Tools")
        or (LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChild("Building Tools"))

    if not Tool then return nil end

    local CoreModule = Tool:FindFirstChild("Core")
    if not CoreModule then return nil end

    local Success, Core = pcall(require, CoreModule)

    if Success then
        return Core
    end

    return nil
end

local function SetVMPColor(Color)
    VMP.Colour = Color

    local Core = GetVMPCore()
    if not Core or not Core.SyncAPI then return end

    local Records = {}

    for _, Part in ipairs(VMP.Parts) do
        if Part and Part.Parent then
            table.insert(Records, {
                Part = Part,
                Color = Color,
                UnionColoring = true
            })
        end
    end

    if #Records > 0 then
        pcall(function()
            Core.SyncAPI:Invoke("SyncColor", Records)
        end)
    end
end

--==================================================
-- MUSIC
--==================================================

local function GetVMPMusic()
    local Sound = Workspace:FindFirstChild("Sound")

    if not Sound then
        for _, Object in ipairs(Workspace:GetDescendants()) do
            if Object:IsA("Sound") and Object.IsPlaying then
                Sound = Object
                break
            end
        end
    end

    if Sound and Sound:IsA("Sound") and Sound.IsPlaying then
        return Sound.PlaybackLoudness * 2
    end

    return 0
end

--==================================================
-- SPAWN PARTS
--==================================================

local function SpawnVMPParts()
    VMP.Parts = {}

    local Folder = Instance.new("Folder")
    Folder.Name = "vmp"
    Folder.Parent = Workspace

    VMP.Folder = Folder

    local Spawned = {}

    local Connection = Workspace.ChildAdded:Connect(function(Child)
        if Child:IsA("BasePart")
        and Child.Size == Vector3.new(4, 2, 1)
        and not table.find(Spawned, Child) then

            table.insert(Spawned, Child)
        end
    end)

    for i = 1, VMP_AMOUNT do
        sendLegacyMessage("part/4/2/1")
        task.wait(0.12)
    end

    local Start = os.clock()

    while #Spawned < VMP_AMOUNT
    and os.clock() - Start < 10 do
        task.wait(0.1)
    end

    Connection:Disconnect()

    for i = 1, math.min(#Spawned, VMP_AMOUNT) do
        local Part = Spawned[i]

        Part.CanCollide = false
        Part.CanTouch = false
        Part.Massless = true
        Part.Parent = Folder

        VMP.Parts[i] = Part
    end

    SetVMPColor(VMP.Colour)
end

--==================================================
-- WAVES AND AXIS
--==================================================

local function VMPVectorFromSettings(Value)
    if VMP.Axis == "x" then
        return Vector3.new(Value, 0, 0)
    elseif VMP.Axis == "z" then
        return Vector3.new(0, 0, Value)
    end

    return Vector3.new(0, Value, 0)
end

--==================================================
-- MOVEMENT MODES
-- ORIGINAL MOVEMENT CODE PRESERVED
--==================================================

local function MoveVMPParts(DeltaTime)
    local Root = GetVMPRoot(VMP.Target) or GetVMPRoot(LocalPlayer)
    if not Root then return end

    local Count = #VMP.Parts
    if Count == 0 then return end

    local Loudness = GetVMPMusic()
    local Centre = CFrame.new(Root.Position)
    local Radius = VMP.Radius + Loudness / 99

    VMP.WaveTime = VMP.WaveTime + DeltaTime * 3

    for Index, Part in ipairs(VMP.Parts) do
        if Part and Part.Parent then
            local Position

            if VMP.Mode == 0 then
                local Angle = math.rad(
                    VMP.Angle + Index * (360 / Count)
                )

                local Rotation

                if VMP.Axis == "x" then
                    Rotation = CFrame.Angles(Angle, 0, 0)
                elseif VMP.Axis == "z" then
                    Rotation = CFrame.Angles(0, 0, Angle)
                else
                    Rotation = CFrame.Angles(0, Angle, 0)
                end

                Position = Centre
                    * Rotation
                    * CFrame.new(0, 0, Radius)

            elseif VMP.Mode == 1 then
                local Rotation = math.rad(
                    VMP.A / 2 * Index + Index * (360 / Count)
                )

                Position = Centre
                    * CFrame.Angles(0, Rotation / 4, 0)
                    * CFrame.new(
                        Radius,
                        0,
                        Index + Index / Count / 2
                    )

            elseif VMP.Mode == 2 then
                local Rotation = math.rad(
                    VMP.A / 2 * Index + Index * (360 / Count)
                )

                Position = Centre
                    * CFrame.Angles(0, Rotation / 4, 0)
                    * CFrame.new(
                        Radius,
                        (Index + Index / Count / 2) / 1.5,
                        Index + Index / Count / 2
                    )

            elseif VMP.Mode == 3 then
                local Rotation = math.rad(
                    VMP.A / 2 * Index + Index * (360 / Count)
                )

                local WaveValue = math.sin(
                    VMP.Woah + Index * math.pi
                )

                Position = Centre
                    * CFrame.Angles(
                        WaveValue * 5,
                        WaveValue * 5 + Rotation,
                        0
                    )
                    * CFrame.new(
                        WaveValue * 5 + Radius,
                        0,
                        0
                    )

            elseif VMP.Mode == 4 then
                local Rotation = math.rad(
                    VMP.A / 2 + Index * (360 / Count)
                )

                local WaveValue = math.sin(
                    VMP.Woah + Index * math.pi
                )

                Position = Centre
                    * CFrame.Angles(0, Rotation, 0)
                    * CFrame.new(
                        0,
                        0,
                        WaveValue * 5 + Radius
                    )
            end

            if Position then
                if VMP.Waves then
                    local Phase = VMP.WaveTime
                        + ((Index - 1) / Count) * math.pi * 2

                    local WaveOffset = math.sin(Phase) * 5

                    Position = Position
                        + VMPVectorFromSettings(WaveOffset)
                end

                Part.CFrame = Position
            end

            VMP.Angle = VMP.Angle + VMP.Speed
            VMP.A = VMP.A + VMP.Speed / 2.5
            VMP.Woah = VMP.Woah + VMP.Speed / Count / 8
        end
    end
end

--==================================================
-- STOP AND START
--==================================================

local function StopVMP()
    VMP.Running = false
    VMP.Rainbow = false

    if VMP.Connection then
        VMP.Connection:Disconnect()
        VMP.Connection = nil
    end

    if VMP.Folder then
        VMP.Folder:Destroy()
        VMP.Folder = nil
    end

    VMP.Parts = {}
end

local function StartVMP(Target)
    StopVMP()

    VMP.Target = Target or LocalPlayer
    VMP.Angle = 0
    VMP.A = 0
    VMP.Woah = 0
    VMP.WaveTime = 0

    SpawnVMPParts()

    VMP.Running = true

    VMP.Connection = RunService.Heartbeat:Connect(function(DeltaTime)
        if VMP.Running then
            MoveVMPParts(DeltaTime)
        end
    end)
end

--==================================================
-- MAIN COMMANDS
--==================================================

Handler:AddCommand("vmp", {
    Args = {"player"},
    Aliases = {},
    Description = "Start VMP on yourself or a player"
}, function(args)
    StartVMP(FindVMPTarget(args[1]))
end)

Handler:AddCommand("stopvmp", {
    Args = {},
    Aliases = {},
    Description = "Stop VMP"
}, function()
    StopVMP()
end)

--==================================================
-- TARGET TRANSFER
--==================================================

Handler:AddCommand("vmpto", {
    Args = {"**player"},
    Aliases = {},
    Description = "Transfer existing VMP parts to another player"
}, function(args)
    if not VMP.Parts or #VMP.Parts == 0 then
        return
    end

    local Target = FindVMPTarget(args[1])

    if Target and Target.Character
    and Target.Character:FindFirstChild("HumanoidRootPart") then
        VMP.Target = Target
    end
end)

--==================================================
-- ORBIT MODES
--==================================================

for Mode = 0, 4 do
    local SelectedMode = Mode

    Handler:AddCommand("vmpm" .. tostring(SelectedMode), {
        Args = {},
        Aliases = {},
        Description = "Set VMP orbit mode " .. tostring(SelectedMode)
    }, function()
        VMP.Mode = SelectedMode
    end)
end

--==================================================
-- WAVES
--==================================================

Handler:AddCommand("vmpw", {
    Args = {},
    Aliases = {},
    Description = "Toggle VMP waves"
}, function()
    VMP.Waves = not VMP.Waves
end)

--==================================================
-- AXIS
--==================================================

Handler:AddCommand("vmpaxis", {
    Args = {"**axis"},
    Aliases = {},
    Description = "Change VMP axis"
}, function(args)
    local Axis = string.lower(tostring(args[1]))

    if Axis == "x" or Axis == "y" or Axis == "z" then
        VMP.Axis = Axis
    end
end)

--==================================================
-- SPEED
--==================================================

Handler:AddCommand("vmps", {
    Args = {"**s"},
    Aliases = {},
    Description = "Change VMP speed"
}, function(args)
    local Speed = tonumber(args[1])

    if Speed then
        VMP.Speed = math.clamp(Speed, 0.001, 1)
    end
end)

--==================================================
-- RADIUS
--==================================================

Handler:AddCommand("vmpr", {
    Args = {"**r"},
    Aliases = {},
    Description = "Change VMP radius"
}, function(args)
    local Radius = tonumber(args[1])

    if Radius then
        VMP.Radius = math.clamp(Radius, 5, 100)
    end
end)

--==================================================
-- COLOUR
--==================================================

Handler:AddCommand("vmpcolor", {
    Args = {"color", "r", "g"},
    Aliases = {},
    Description = "Change VMP colour or custom RGB"
}, function(args)
    local Color
    local First = tostring(args[1] or "")

    if args[2] ~= nil and args[3] ~= nil then
        local R = tonumber(args[1])
        local G = tonumber(args[2])
        local B = tonumber(args[3])

        if R and G and B then
            Color = Color3.fromRGB(
                math.clamp(R, 0, 255),
                math.clamp(G, 0, 255),
                math.clamp(B, 0, 255)
            )
        end
    else
        local Value = string.lower(First)

        local NamedColors = {
            red = Color3.fromRGB(255, 0, 0),
            green = Color3.fromRGB(0, 255, 0),
            blue = Color3.fromRGB(0, 0, 255),
            white = Color3.fromRGB(255, 255, 255),
            black = Color3.fromRGB(0, 0, 0),
            yellow = Color3.fromRGB(255, 255, 0),
            orange = Color3.fromRGB(255, 140, 0),
            purple = Color3.fromRGB(128, 0, 255),
            pink = Color3.fromRGB(255, 105, 180),
            cyan = Color3.fromRGB(0, 255, 255),
            magenta = Color3.fromRGB(255, 0, 255)
        }

        Color = NamedColors[Value]

        if not Color and Value:match("^#%x%x%x%x%x%x$") then
            local Hex = Value:sub(2)

            Color = Color3.fromRGB(
                tonumber(Hex:sub(1, 2), 16),
                tonumber(Hex:sub(3, 4), 16),
                tonumber(Hex:sub(5, 6), 16)
            )
        end
    end

    if Color then
        VMP.Rainbow = false
        SetVMPColor(Color)
    end
end)

--==================================================
-- RAINBOW
--==================================================

Handler:AddCommand("rvmp", {
    Args = {},
    Aliases = {},
    Description = "Enable VMP rainbow colours"
}, function()
    if VMP.Rainbow or not VMP.Running then return end

    VMP.Rainbow = true

    task.spawn(function()
        local Hue = 0

        while VMP.Rainbow and VMP.Running do
            Hue = (Hue + 0.025) % 1

            SetVMPColor(Color3.fromHSV(Hue, 1, 1))

            task.wait(0.3)
        end
    end)
end)

Handler:AddCommand("stoprvmp", {
    Args = {},
    Aliases = {},
    Description = "Stop VMP rainbow colours"
}, function()
    VMP.Rainbow = false
end)

--==================================================
-- VMP READY
--==================================================

print("[4SQ T7] VMP handler loaded.")

Handler:AddCommand("banhmr", {
    Args = {"**player"},
    Aliases = {},
    Description = "Fake BanHammer"
}, function(Arguments)

    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local backpack = player:WaitForChild("Backpack")

    sendLegacyMessage("gear me 10468797")
    task.wait(1)

    local tool = backpack:FindFirstChildWhichIsA("Tool")
    if tool then
        player.Character:FindFirstChildOfClass("Humanoid"):EquipTool(tool)
    end

    local target = Arguments[1]
    local input = tostring(target):lower()

    for _, v in Players:GetPlayers() do
        if v == target or v.Name:lower():sub(1, #input) == input
        or v.DisplayName:lower():sub(1, #input) == input then
            target = v
            break
        end
    end

    local username = typeof(target) == "Instance" and target.Name or tostring(target)

    sendLegacyMessage("tp me " .. username)
    task.wait(1)

    sendLegacyMessage("setgrav " .. username .. " -20e20")
    sendLegacyMessage("blind " .. username)

    task.wait(0.5)
    sendLegacyMessage("sfx 18546604440")
    sendLegacyMessage("setmessage " .. username:upper() .. " has been Server Banned for 5 minutes!")

    task.wait(3)
    sendLegacyMessage("clr")

end)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function ApplySkateboardKick(target)
    if not Variables.SKickFolder
        or Variables.SKickFolder.Parent ~= workspace["Realistic Bloom"]
        or not Variables.SKickFolder:FindFirstChildOfClass("SkateboardPlatform") then
        warn("Tban: Skateboard folder missing or broken")
        return
    end

    if not target.Character then return end

    task.spawn(function()
        local kicktime = os.clock()
        local SkateboardPlatform =
            Variables.SKickFolder:FindFirstChildOfClass("SkateboardPlatform")

        if not SkateboardPlatform then return end

        task.spawn(function()
            f3x({"Clone", {SkateboardPlatform}, target.Character})
        end)

        SkateboardPlatform =
            Functions:WaitForChildOfClass(target.Character, "SkateboardPlatform")

        if not SkateboardPlatform then return end

        local OriginalCFrame = SkateboardPlatform.CFrame

        f3x({"SyncResize", {{
            Part = SkateboardPlatform,
            CFrame = CFrame.new(
                math.random(10000, 100000),
                math.random(10000, 100000),
                math.random(10000, 100000)
            ),
            Size = Vector3.new(100, 100, 100)
        }}})

        repeat task.wait()
        until SkateboardPlatform.CFrame ~= OriginalCFrame
            or not SkateboardPlatform.Parent

        if not SkateboardPlatform.Parent then return end

        local SkateboardCFrame = SkateboardPlatform.CFrame
        local Con

        Con = SkateboardPlatform.ChildAdded:Connect(function(m)
            if not m:IsA("Motor6D") then return end

            Con:Disconnect()

            local FinalTime =
                tostring(math.floor((os.clock() - kicktime) * 1000))

            print("[<4SQ T7>]: Skateboard sequence completed in "
                .. FinalTime .. " milliseconds")

            Functions:Notification(
                "Skateboard",
                FinalTime .. "ms",
                3
            )

            f3x({"Remove", {SkateboardPlatform, target.Character}})
        end)

        local Character = target.Character
        local Root = Character and Character:FindFirstChild("HumanoidRootPart")

        if Root then
            f3x({"SyncMove", {{
                Part = Root,
                CFrame = SkateboardCFrame
            }}})
        end

        task.delay(10, function()
            if Con and Con.Connected then
                Con:Disconnect()
                print("[<4SQ T7>]: Skateboard sequence timed out")
                f3x({"Remove", {SkateboardPlatform, target.Character}})
            end
        end)
    end)
end

Handler:AddCommand("kickh", {
    Args = {},
    Aliases = {},
    Description = "Fake BanHammer Touch"
}, function()

    local backpack = LocalPlayer:WaitForChild("Backpack")

    sendLegacyMessage("gear me 10468797")
    task.wait(1)

    local tool = backpack:FindFirstChildWhichIsA("Tool")

    if tool then
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            humanoid:EquipTool(tool)
        end
    end

    local character = LocalPlayer.Character
    tool = character and character:FindFirstChildWhichIsA("Tool")

    if not tool then return end

    local handle = tool:FindFirstChild("Handle")
    if not handle then return end

    local debounce = {}

    handle.Touched:Connect(function(hit)
        local targetCharacter = hit:FindFirstAncestorOfClass("Model")
        local target = targetCharacter
            and Players:GetPlayerFromCharacter(targetCharacter)

        if not target or target == LocalPlayer or debounce[target] then
            return
        end

        debounce[target] = true

        task.spawn(function()
            local username = target.Name

            sendLegacyMessage("sfx 18546604440")
            sendLegacyMessage(
                "setmessage " .. username:upper()
                .. " has been Server Banned for 5 minutes!"
            )

            ApplySkateboardKick(target)

            task.wait(3)
            sendLegacyMessage("clr")

            task.wait(1)
            debounce[target] = nil
        end)
    end)
end)

Handler:AddCommand("jailh", {
    Args = {},
    Aliases = {tjail},
    Description = "Jails players who touch the BanHammer"
}, function()

    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local backpack = player:WaitForChild("Backpack")

    sendLegacyMessage("gear me 10468797")
    task.wait(1)

    local tool = backpack:FindFirstChildWhichIsA("Tool")
    if tool then
        player.Character:FindFirstChildOfClass("Humanoid"):EquipTool(tool)
    end

    tool = player.Character:FindFirstChildWhichIsA("Tool")
    if not tool then return end

    local handle = tool:FindFirstChild("Handle")
    if not handle then return end

    local debounce = {}

    handle.Touched:Connect(function(hit)
        local target = Players:GetPlayerFromCharacter(hit.Parent)

        if not target or target == player or debounce[target] then
            return
        end

        debounce[target] = true

        sendLegacyMessage("jail " .. target.Name)
        sendLegacyMessage("name " .. target.Name .. " FURRY")
        sendLegacyMessage("char " .. target.Name .. " 5114032125")

        task.delay(1, function()
            debounce[target] = nil
        end)
    end)

end)

Handler:AddCommand("swordk", {
    Args = {},
    Aliases = {"ssword"},
    Description = "Sword and shield sequence."
}, function(Arguments, FullString)
    for i = 1, 10 do
        sendLegacyMessage("gear me 00000000000000092628079")
    end

    local Backpack = game.Players.LocalPlayer:WaitForChild("Backpack")

    repeat task.wait()
    until #Backpack:GetChildren() >= 10

    local Character = game.Players.LocalPlayer.Character
    if not Character then return end

    for _, v in ipairs(Backpack:GetChildren()) do
        v.Parent = Character
        v:Activate()
    end

    task.wait(0.15)
end)

Handler:AddCommand("sunrise", {Args = {}, Aliases = {}, Description = "Creates a sunrise preset."}, function(Arguments, FullString)
    Functions:Chat("/c system")
    Functions:Chat("time 6.13")
    task.wait(0.1)
    Functions:Chat("brightness 5")
    task.wait(0.1)
    Functions:Chat("fogend 3450")
    task.wait(0.1)
    Functions:Chat("fogcolor 2.32 1.84 1.76")
    task.wait(0.1)
end)

Handler:AddCommand("potatokick", {Args = {"*Player*"}, Aliases = {"pkick","rk"}, Description = "potato kick."}, function(Arguments, FullString)
    if not Variables.PKS then
        return
    end
    for i,v in gp(Arguments[1]) do
        local plrtool = v.Character:FindFirstChildOfClass("Tool")
        if plrtool then
            f3x({"Remove", {plrtool}})
            Functions:Chat("ungear "..v.Name)
        end
        local Part = f3x({"CreatePart", "Normal", CFrame.new(math.random(1000,100000),math.random(1000,100000),math.random(1000,100000)), v.Character})
        Functions:Chat("blind "..v.Name)
        Functions:Chat("size "..v.Name.." nan")
        local Tool = Variables.PKS:FindFirstChildOfClass("Tool")
        if not Tool then
            print("Tool not found, aborting kick...")
            return
        end
        f3x({"SetName", {Tool, Part}, "Crashed by <4SQ T7>"})
        repeat task.wait() until (v.Character.Head.Position - v.Character.HumanoidRootPart.Position).Magnitude < 0.5
        f3x({"Clone", table.create(3, Tool), v.Character})
        f3x({"SetName", {Tool}, Functions:RandomString(math.random(25,100))})
    end
end)

Handler:AddCommand("gfrz", {Args = {}, Aliases = {}, Description = "Start Storm Freeze"}, function(Arguments, FullString)
    if Variables.StormFreeze then return end
    Variables.StormFreeze = true

    sendLegacyMessage("music 6767192500")

    local Announcement = "<4SQ T7>     /        SERVER FROZEN\n\nSERVER FROZEN DUE TO AN STORM FAILURE\n\nSERVER FROZEN\n\nSERVER FROZEN DUE TO AN STORM FAILURE\n\nSERVER FROZEN\n\nSERVER FROZEN DUE TO AN STORM FAILURE"

    -- INITIAL ANNOUNCEMENT
    sendLegacyMessage("h " .. string.rep("\n", 10) .. Announcement)

    -- REGEN CLICK
    local Regen = workspace.Terrain._Game.Admin.Regen
    local ClickDetector = Regen:FindFirstChildOfClass("ClickDetector")

    if ClickDetector then
        fireclickdetector(ClickDetector)
    end

    -- STORM EFFECTS EVERY 5 SECONDS
    task.spawn(function()
        while Variables.StormFreeze do
            sendLegacyMessage("time 0")
            task.wait(0.1)
            sendLegacyMessage("fogend 700")
            task.wait(0.1)
            sendLegacyMessage("fogcolor 1 2 3")
            task.wait(4.7)
        end
    end)

    -- FREEZE OTHERS EVERY 2 SECONDS
    task.spawn(function()
        while Variables.StormFreeze do
            sendLegacyMessage("freeze others")
            task.wait(2)
        end
    end)

    -- ANNOUNCEMENT EVERY 6 SECONDS
    task.spawn(function()
        while Variables.StormFreeze do
            task.wait(6)
            if Variables.StormFreeze then
                sendLegacyMessage("h " .. string.rep("\n", 10) .. Announcement)
            end
        end
    end)
end)

-- RAINBOW SESSION
local RainbowSession = {
    FakeBaseplate = nil,
    MakingBaseplate = false,
    House = nil,
    Running = false
}

-- SKYBOX
local SkyboxPart

-- RAINBOW
Handler:AddCommand("rainbow", {
    Args = {},
    Aliases = {"rainbowmap"},
    Description = "Creates the rainbow map effect."
}, function(Arguments, FullString)

    if RainbowSession.Running then
        Functions:Notification("Rainbow", "Rainbow is already running.", 4)
        return
    end

    RainbowSession.Running = true

    -- LEGACY COMMANDS
    sendLegacyMessage("char all 12085733307")
    sendLegacyMessage("olddisco")
    sendLegacyMessage("fogend 1500")
    sendLegacyMessage("gear all 225921000")
    

    -- SKYBOX
    local SkyboxImageID = 260882105

    if not SkyboxPart or not SkyboxPart.Parent then
        SkyboxPart = f3x({
            "CreatePart",
            "Normal",
            CFrame.new(0, 0, 0),
            workspace
        })

        if SkyboxPart then
            f3x({"CreateMeshes", {{Part = SkyboxPart}}})

            f3x({
                "SyncMesh",
                {{
                    Part = SkyboxPart,
                    MeshType = Enum.MeshType.FileMesh,
                    Scale = Vector3.new(-10000, -10000, -10000)
                }}
            })

            f3x({"SetName", {SkyboxPart}, "skybox"})
        end
    end

    if SkyboxPart and SkyboxPart.Parent then
        f3x({
            "SyncMesh",
            {{
                Part = SkyboxPart,
                TextureId = "rbxthumb://type=Asset&id="
                    .. SkyboxImageID .. "&w=420&h=420"
            }}
        })
    end

    -- SERVICES
    local HttpService = game:GetService("HttpService")
    local EncodingService = game:GetService("EncodingService")

    local Character = LocalPlayer.Character
        or LocalPlayer.CharacterAdded:Wait()

    local Backpack = LocalPlayer:WaitForChild("Backpack")

    local AdminHouse = workspace:WaitForChild("Tabby")
        :WaitForChild("Admin_House")

    local House = AdminHouse:WaitForChild("House")
    local RealisticBloom = workspace:WaitForChild("Realistic Bloom")

    -- F3X HELPER
    local function F3X(Action, ...)
        return f3x({Action, ...})
    end

    -- CREATE LOCKED PART
    local function MakeLockedPart(CFrameValue, Parent, Amount)
        Amount = Amount or 1

        local RightLeg = Character:FindFirstChild("Right Leg")
            or Character:FindFirstChild("RightLowerLeg")

        if not RightLeg then
            error("Could not find your character's right leg.")
        end

        local Payload = {}

        for i = 1, Amount do
            table.insert(Payload, RightLeg)
        end

        local Parts = F3X("Clone", Payload, Character)

        local SetParent = {}
        local SyncAnchor = {}
        local SyncCollision = {}

        for _, Part in ipairs(Parts) do
            Part.Anchored = true
            Part.Velocity = Vector3.zero
            Part.AssemblyLinearVelocity = Vector3.zero

            table.insert(SetParent, Part)

            table.insert(SyncAnchor, {
                Part = Part,
                Anchored = true,
                CFrame = CFrameValue
            })

            table.insert(SyncCollision, {
                Part = Part,
                CanCollide = true
            })
        end

        F3X("SetParent", SetParent, Parent)
        F3X("SyncAnchor", SyncAnchor)
        F3X("SyncCollision", SyncCollision)

        return Amount == 1 and Parts[1] or Parts
    end

    -- FAKE BASEPLATE
    local function MakeFakeBaseplate()
        local Existing = RealisticBloom:FindFirstChild("KN")

        if Existing then
            RainbowSession.FakeBaseplate = Existing
            return Existing
        end

        if RainbowSession.FakeBaseplate
            and RainbowSession.FakeBaseplate.Parent then
            return RainbowSession.FakeBaseplate
        end

        if RainbowSession.MakingBaseplate then
            repeat task.wait()
            until not RainbowSession.MakingBaseplate

            return RainbowSession.FakeBaseplate
        end

        RainbowSession.MakingBaseplate = true

        local Success, Result = pcall(function()
            local Real = AdminHouse:WaitForChild("Baseplate")

            local CF = Real.CFrame
                + Vector3.new(0, Real.Size.Y / 2 + 0.004, 0)

            local BP = MakeLockedPart(CF, RealisticBloom)

            BP:SetAttribute("paintable", true)

            -- PINK BASEPLATE
            F3X("SyncColor", {{
                Part = BP,
                UnionColoring = true,
                Color = Color3.fromRGB(255, 105, 180)
            }})

            F3X("SyncSurface", {{
                Part = BP,
                Surfaces = {
                    Top = Enum.SurfaceType.Studs
                }
            }})

            F3X("SetName", {BP}, "KN")

            F3X("SyncResize", {{
                Part = BP,
                CFrame = CF,
                Size = Vector3.new(
                    Real.Size.X,
                    0.008,
                    Real.Size.Z
                )
            }})

            RainbowSession.FakeBaseplate = BP
            return BP
        end)

        RainbowSession.MakingBaseplate = false

        if not Success then
            error(Result)
        end

        return Result
    end

    -- MAKE HOUSE PAINTABLE
    local function MakePaintableHouse()
        local FileAPI = (type(getgenv) == "function" and getgenv()) or _G

        if type(FileAPI.isfile) ~= "function"
            or type(FileAPI.writefile) ~= "function"
            or type(FileAPI.makefolder) ~= "function"
            or type(FileAPI.isfolder) ~= "function"
            or type(loadfile) ~= "function" then
            error("Required executor file functions are unavailable.")
        end

        if not FileAPI.isfolder("4SQ T7") then
            FileAPI.makefolder("4SQ T7")
        end

        if not FileAPI.isfile("4SQ T7/house") then
            local Data = game:HttpGet(
                "https://raw.githubusercontent.com/HaroldNyx/4SQ T7/refs/heads/main/assets/house_"
            )

            FileAPI.writefile("4SQ T7/house", Data)
        end

        if not RainbowSession.House then
            RainbowSession.House = loadfile("4SQ T7/house")()
        end

        if House:FindFirstChild("Smooth Block Model ") then
            return
        end

        local HouseData = HttpService:JSONDecode(
            buffer.tostring(
                EncodingService:Base64Decode(
                    buffer.fromstring(RainbowSession.House)
                )
            )
        )

        local OriginalParts = House:GetChildren()

        local Parts = MakeLockedPart(
            CFrame.new(9e9, 9e9, 9e9),
            workspace,
            #HouseData
        )

        F3X("SetParent", Parts, Character)

        local Resizes = {}
        local Colors = {}
        local Materials = {}

        for i, Data in ipairs(HouseData) do
            local CF = CFrame.new(table.unpack(Data[1]:split(",")))
            local Size = Vector3.new(table.unpack(Data[2]:split(",")))
            local Color = Color3.new(table.unpack(Data[3]:split(",")))
            local Material = Data[4]

            table.insert(Resizes, {
                Part = Parts[i],
                CFrame = CF,
                Size = Size
            })

            table.insert(Colors, {
                Part = Parts[i],
                Color = Color,
                UnionColoring = true
            })

            table.insert(Materials, {
                Part = Parts[i],
                Material = Material
            })

            Parts[i]:SetAttribute("paintable", true)
        end

        F3X("SyncColor", Colors)
        F3X("SyncResize", Resizes)
        F3X("SyncMaterial", Materials)
        F3X("SetParent", Parts, House)
        F3X("SetName", Parts, "Smooth Block Model ")

        local MeshItems = {}

        for _, Part in ipairs(OriginalParts) do
            table.insert(MeshItems, {
                Part = Part
            })
        end

        F3X("CreateMeshes", MeshItems)

        local MeshScales = {}

        for _, Part in ipairs(OriginalParts) do
            table.insert(MeshScales, {
                Part = Part,
                Scale = Vector3.zero
            })
        end

        F3X("SyncMesh", MeshScales)

        for _, Part in ipairs(OriginalParts) do
            Part:Destroy()
        end

        for _, Part in ipairs(Parts) do
            Part.CanCollide = true
        end
    end

    -- GET PAINTBUCKET
    local function GetPaintBucket()
        local PaintBucket = Character:FindFirstChild("PaintBucket")
            or Backpack:FindFirstChild("PaintBucket")

        if not PaintBucket then
            Functions:Chat("gear me 18474459")

            PaintBucket = Backpack:WaitForChild("PaintBucket", 10)
                or Character:FindFirstChild("PaintBucket")
        end

        if not PaintBucket then
            error("PaintBucket did not arrive.")
        end

        PaintBucket.Parent = Character
        return PaintBucket
    end

    -- PAINT PART
    local function PaintPart(PaintBucket, Part, Color)
        local ServerControls = PaintBucket
            :WaitForChild("Remotes")
            :WaitForChild("ServerControls")

        ServerControls:InvokeServer("PaintPart", {
            Part = Part,
            Color = Color
        })
    end

    -- PREPARE MAP
    Functions:Notification(
        "Rainbow",
        "Preparing fake baseplate and house...",
        5
    )

    local SetupSuccess, SetupError = pcall(function()
        MakeFakeBaseplate()
        MakePaintableHouse()
    end)

    if not SetupSuccess then
        RainbowSession.Running = false
        warn("[4SQ T7 Rainbow] Setup failed:", SetupError)

        Functions:Notification(
            "Rainbow",
            "Setup failed. Check console.",
            6
        )
        return
    end

    if not RainbowSession.Running then
        return
    end

    local PaintSuccess, PaintBucket = pcall(GetPaintBucket)

    if not PaintSuccess then
        RainbowSession.Running = false
        warn("[4SQ T7 Rainbow] PaintBucket error:", PaintBucket)
        return
    end

    -- COLLECT MAP PARTS
    local BuildStuff = AdminHouse:FindFirstChild("Build_Stuff")
    local Obby = AdminHouse:FindFirstChild("Obby")
    local ObbyBox = AdminHouse:FindFirstChild("Obby Box")

    local PaintParts = {}
    local Seen = {}

    for _, Part in ipairs(workspace:GetDescendants()) do
        if Part:IsA("BasePart") then
            local Eligible =
                Part:GetAttribute("paintable")
                or (BuildStuff and Part.Parent == BuildStuff)
                or (Obby and Part.Parent == Obby)
                or (ObbyBox and Part.Parent == ObbyBox)

            if Eligible and not Seen[Part] then
                Seen[Part] = true
                table.insert(PaintParts, Part)
            end
        end
    end

    -- CONTINUOUS COLOR LOOP
    Functions:Notification(
        "Rainbow",
        "Rainbow started. Use .stoprainbow to stop.",
        5
    )

    local Offset = 0

    while RainbowSession.Running do
        for i, Part in ipairs(PaintParts) do
            if not RainbowSession.Running then
                break
            end

            if Part and Part.Parent then
                local Hue = (
                    (i - 1) / math.max(#PaintParts, 1) + Offset
                ) % 1

                local Color = Color3.fromHSV(Hue, 1, 1)

                local Success, ErrorMessage = pcall(function()
                    PaintPart(PaintBucket, Part, Color)
                end)

                if not Success then
                    warn(
                        "[4SQ T7 Rainbow] Paint failed:",
                        Part:GetFullName(),
                        ErrorMessage
                    )
                end
            end

            task.wait(0.05)
        end

        Offset = (Offset + 0.015) % 1
        task.wait(0.05)
    end

    Functions:Notification(
        "Rainbow",
        "Rainbow coloring stopped.",
        5
    )
end)


-- STOP RAINBOW + MCLR
Handler:AddCommand("stoprainbow", {
    Args = {},
    Aliases = {"srainbow"},
    Description = "Stops rainbow coloring and clears non-player parts."
}, function()

    -- STOP COLORING FIRST
    RainbowSession.Running = false

    Functions:Notification(
        "Rainbow",
        "Stopping coloring and clearing workspace...",
        5
    )

    -- LEGACY COMMANDS
    sendLegacyMessage("fix")
    sendLegacyMessage("clr")
    sendLegacyMessage("reset all")

    -- FULL MCLR CODE
    local Players = game:GetService("Players")
    local Terrain = workspace.Terrain

    Functions:Notification("CLR", "Scanning workspace...", 3)

    local ToBeRemoved = {}

    local function IsCharacterPart(Object)
        local Current = Object

        while Current and Current ~= workspace do
            if Current:IsA("Model")
                and Players:GetPlayerFromCharacter(Current) then
                return true
            end

            Current = Current.Parent
        end

        return false
    end

    for _, Object in ipairs(workspace:GetDescendants()) do
        if Object:IsA("BasePart")
            and Object ~= Terrain
            and not Object:IsDescendantOf(Terrain)
            and not IsCharacterPart(Object) then

            table.insert(ToBeRemoved, Object)
        end
    end

    print("[CLR] Parts found:", #ToBeRemoved)

    if #ToBeRemoved == 0 then
        Functions:Notification(
            "CLR",
            "No removable parts found.",
            4
        )
        return
    end

    local Removed = 0
    local Failed = 0

    for i = 1, #ToBeRemoved, 100 do
        local Batch = {}

        for j = i, math.min(i + 99, #ToBeRemoved) do
            local Object = ToBeRemoved[j]

            if Object and Object.Parent then
                table.insert(Batch, Object)
            end
        end

        if #Batch > 0 then
            local Success, ErrorMessage = pcall(function()
                f3x({"Remove", Batch})
            end)

            if Success then
                Removed += #Batch
            else
                Failed += #Batch
                warn("[CLR] F3X removal failed:", ErrorMessage)
            end

            task.wait(0.15)
        end
    end

    print(
        "[CLR] Removal requests:",
        Removed,
        "Failed:",
        Failed
    )

    Functions:Notification(
        "CLR",
        "Processed " .. Removed .. " parts. Failed: " .. Failed,
        5
    )
end)

Handler:AddCommand("stopgfrz", {Args = {}, Aliases = {}, Description = "Stop Storm Freeze"}, function(Arguments, FullString)
    if not Variables.StormFreeze then return end
    Variables.StormFreeze = false

    -- RESTORE SERVER
    sendLegacyMessage("thaw all")
    task.wait(0.5)
    sendLegacyMessage("fix")
    task.wait(0.5)
    sendLegacyMessage("clr")

    -- FINAL ANNOUNCEMENT (20 BLANK LINES)
    sendLegacyMessage("h " .. string.rep("\n", 20) .. "<4SQ T7>     /        SERVER RESTORED\n\nEVERYTHING IS BACK TO NORMAL!")
end)

Handler:AddCommand("void", {
    Args = {"Player"},
    Aliases = {},
    Description = "Moves far right and upward before teleporting a player."
}, function(Arguments)

    local Target = FindPlayer(Arguments[1])
    if not Target or Functions:IsWhitelisted(Target) then return end

    local Character = game.Players.LocalPlayer.Character
    if not Character then return end

    local Root = Character:FindFirstChild("HumanoidRootPart")
    if not Root then return end

    local OriginalPosition = Root.CFrame

    -- Move 5000 studs right and 164 studs up
    Root.CFrame = OriginalPosition + Vector3.new(5000, 164, 0)

    -- Teleport target to you
    Functions:Chat("tp " .. Target.Name .. " me")

    task.wait(0.5)

    -- Return to original position
    if Root and Root.Parent then
        Root.CFrame = OriginalPosition
    end

end)

local InfiniteJumpEnabled = false
local InfiniteJumpConnection

Handler:AddCommand("infjump", {
    Args = {},
    Aliases = {"ij"},
    Description = "Toggles Infinite Jump."
}, function()

    InfiniteJumpEnabled = not InfiniteJumpEnabled

    if InfiniteJumpEnabled then
        if InfiniteJumpConnection then
            InfiniteJumpConnection:Disconnect()
        end

        InfiniteJumpConnection = UserInputService.JumpRequest:Connect(function()
            if not InfiniteJumpEnabled then return end

            local Character = LocalPlayer.Character
            local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

            if Humanoid and Humanoid.Health > 0 and not Humanoid.Sit then
                Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)

        Functions:Notification("Infinite Jump", "Enabled", 3)
    else
        if InfiniteJumpConnection then
            InfiniteJumpConnection:Disconnect()
            InfiniteJumpConnection = nil
        end

        Functions:Notification("Infinite Jump", "Disabled", 3)
    end
end)

Handler:AddCommand("xc", {
    Args = {"*Message"},
    Aliases = {},
    Description = "Sends a lower centered hint."
}, function(Arguments)

    local Message = table.concat(Arguments, " ")
    if Message == "" then return end

    local Padding = string.rep("\n", 16)

    sendLegacyMessage("h " .. Padding .. Message)

end)

local XCVRunning = false

local XCVMessage = table.concat({
    "MADE BY WAKAS897 / KURDxHAMUDi",
    "",
    "",
    "",
    "<4SQ T7>",
    "",
    "",
    "",
    "THIS SCRIPT IS PRIVATE!"
}, "\n")

Handler:AddCommand("xcv", {
    Args = {},
    Aliases = {},
    Description = "Starts the repeating 4SQ T7 hint."
}, function()

    if XCVRunning then return end
    XCVRunning = true

    task.spawn(function()
        while XCVRunning do
            sendLegacyMessage("h " .. string.rep("\n", 16) .. XCVMessage)
            task.wait(6)
        end
    end)

end)

Handler:AddCommand("xcvoff", {
    Args = {},
    Aliases = {},
    Description = "Stops the repeating 4SQ T7 hint."
}, function()

    XCVRunning = false

end)

local Players = game:GetService("Players")

local function FindPlayer(query)
    if type(query) ~= "string" or query == "" then return nil end
    query = string.lower(query)
    local matches = {}

    -- Exact username/display-name matches always take priority.
    for _, player in ipairs(Players:GetPlayers()) do
        if string.lower(player.Name) == query
            or string.lower(player.DisplayName) == query then
            return player
        end
    end

    -- Only accept a partial match when it identifies one player.
    for _, player in ipairs(Players:GetPlayers()) do
        local username = string.lower(player.Name)
        local displayName = string.lower(player.DisplayName)
        if username:sub(1, #query) == query or displayName:sub(1, #query) == query then
            table.insert(matches, player)
        end
    end

    if #matches == 1 then return matches[1] end
    if #matches > 1 then
        Functions:Notification("4SQ Player Handler", "More than one player matches. Type more letters.", 4)
    end
    return nil
end

Handler:AddCommand("dmk", {
    Args = {"**Player"},
    Aliases = {},
    Description = "Investigates character changes."
}, function(Arguments)

    local Target = FindPlayer(Arguments[1])

    if not Target then
        Functions:Notification("DMK", "Player not found.", 4)
        return
    end

    local Character = Target.Character

    if not Character then
        return
    end

    Functions:Notification(
        "DMK",
        "Inspecting " .. Target.Name,
        4
    )

    local Known = {}

    for _, Object in ipairs(Character:GetDescendants()) do
        Known[Object] = true
    end

    local Connection

    Connection = Character.DescendantAdded:Connect(function(Object)
        if Known[Object] then return end
        Known[Object] = true

        if Object:IsA("Tool")
        or Object:IsA("BasePart")
        or Object:IsA("Constraint")
        or Object:IsA("BodyMover")
        or Object:IsA("ObjectValue") then

            warn(
                "[4SQ DMK] "
                .. Target.Name
                .. " | "
                .. Object.ClassName
                .. " | "
                .. Object:GetFullName()
            )
        end
    end)

    Functions:Notification(
        "DMK",
        "Monitoring " .. Target.Name,
        5
    )
end)

Handler:AddCommand("msg", {
    Args = {"*Message"},
    Aliases = {},
    Description = "Sends repeated legacy messages."
}, function(Arguments, FullString)

    local Message = table.concat(Arguments, " ")
    if Message == "" then return end

    task.spawn(function()
        for i = 1, 30 do
            sendLegacyMessage("h " .. Message)
            sendLegacyMessage("m " .. Message)

            task.wait(1 / 30)
        end
    end)
end)

local GLAGRunning = false

Handler:AddCommand("glag", {
    Args = {},
    Aliases = {},
    Description = "Activates the Pot of Gold rapidly."
}, function()

    local Players = game:GetService("Players")
    local Player = Players.LocalPlayer

    if GLAGRunning then
        GLAGRunning = false
        sendLegacyMessage("h " .. string.rep("\n", 10) .. "<4SQ T7> GLAG STOPPED")
        return
    end

    GLAGRunning = true

    sendLegacyMessage("h " .. string.rep("\n", 10) .. "<4SQ T7> GLAG ACTIVATED")

    Functions:Chat("size me 10")
    Functions:Chat("gear me 24015579")

    task.spawn(function()
        local Backpack = Player:WaitForChild("Backpack")
        local Tool

        for i = 1, 100 do
            if not GLAGRunning then return end

            for _, Object in ipairs(Backpack:GetChildren()) do
                if Object:IsA("Tool") and Object.Name:lower():find("gold") then
                    Tool = Object
                    break
                end
            end

            if Tool then break end
            task.wait(0.1)
        end

        if not Tool then
            GLAGRunning = false
            Functions:Notification("GLAG", "Pot of Gold not found!", 3)
            return
        end

        local Character = Player.Character
        local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

        if not Humanoid then
            GLAGRunning = false
            return
        end

        Humanoid:EquipTool(Tool)

        while GLAGRunning and Tool.Parent == Character do
            Tool:Activate()
            task.wait(0.1)
        end
    end)
end)

Handler:AddCommand("pads", {Args = {}, Aliases = {}, Description = "Brings all admin pads to you briefly."}, function(Arguments, FullString)
    local Player = game.Players.LocalPlayer
    local Character = Player.Character or Player.CharacterAdded:Wait()
    local Root = Character:WaitForChild("HumanoidRootPart")

    local Pads = workspace.Terrain._Game.Admin.Pads
    local Saved = {}

    for _, Pad in Pads:GetChildren() do
        local Head = Pad:FindFirstChild("Head")

        if Head and Head:IsA("BasePart") then
            Saved[Head] = {
                CFrame = Head.CFrame,
                CanCollide = Head.CanCollide
            }

            Head.CanCollide = false
            Head.CFrame = Root.CFrame
        end
    end

    task.wait(0.1)

    for Head, Data in pairs(Saved) do
        if Head and Head.Parent then
            Head.CFrame = Data.CFrame
            Head.CanCollide = Data.CanCollide
        end
    end
end)

local ThreePadsLoop = false

Handler:AddCommand("perm", {
    Args = {},
    Aliases = {},
    Description = "Continuously claims 3 admin pads to get you perm admin."
}, function()
    if ThreePadsLoop then return end
    ThreePadsLoop = true

    task.spawn(function()
        while ThreePadsLoop do
            local Character = game.Players.LocalPlayer.Character
            local Root = Character and Character:FindFirstChild("HumanoidRootPart")
            local Pads = workspace.Terrain._Game.Admin.Pads

            if Root then
                local PadList = Pads:GetChildren()

                for i = 1, math.min(3, #PadList) do
                    local Head = PadList[i]:FindFirstChild("Head")

                    if Head then
                        firetouchinterest(Head, Root, 0)
                        firetouchinterest(Head, Root, 1)
                    end
                end
            end

            task.wait(0.5)
        end
    end)
end)

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Tabby = workspace:FindFirstChild("Tabby")
local AdminHouse = Tabby and Tabby:FindFirstChild("Admin_House")
local obby = AdminHouse and AdminHouse:FindFirstChild("Obby")

local antiKill = true
local handlingDeath = false

-- Chat function
local function chat(message)
    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
        local channel = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
        if channel then
            channel:SendAsync(message)
        end
    else
        local events = ReplicatedStorage:WaitForChild("DefaultChatSystemChatEvents")
        events.SayMessageRequest:FireServer(message, "All")
    end
end


-- Re and god recovery
local function setupCharacter(character)
    local humanoid = character:WaitForChild("Humanoid")

    humanoid.Died:Connect(function()
        if not antiKill or handlingDeath then return end

        handlingDeath = true

        sendLegacyMessage("re")

        local newCharacter = player.CharacterAdded:Wait()
        newCharacter:WaitForChild("Humanoid")

        task.wait(0.1)

        sendLegacyMessage("god me")

        handlingDeath = false
    end)
end

player.CharacterAdded:Connect(setupCharacter)

if player.Character then
    setupCharacter(player.Character)
end

print("Anti-Kill enabled")

Handler:AddCommand("unperm", {
    Args = {},
    Aliases = {},
    Description = "Stops the perm.."
}, function()
    ThreePadsLoop = false
end)

Handler:AddCommand("tphouse", {Args = {}, Aliases = {"hou"}, Description = "Teleports you to the middle of the house."}, function(Arguments, FullString)
    game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(-30.0650005, 8.63000011, 72.2430038, 1, 0, -4.37113883e-08, 0, 1, 0, 4.37113883e-08, 0, 1)
end)

local InfiniteJumpEnabled = false
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

UserInputService.JumpRequest:Connect(function()
    if not InfiniteJumpEnabled then return end

    local Character = LocalPlayer.Character
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

    if Humanoid and Humanoid.Health > 0 and not Humanoid.Sit then
        Humanoid.Jump = true
        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

Handler:AddCommand("infjump", {
    Args = {},
    Aliases = {"ij"},
    Description = "Toggles Infinite Jump."
}, function()
    InfiniteJumpEnabled = not InfiniteJumpEnabled

    Functions:Notification(
        "Infinite Jump",
        InfiniteJumpEnabled and "Enabled" or "Disabled",
        3
    )
end)

-- Permanent client-side anti-obby-touch protection.
-- Re-finds the obby in case the map/model is replaced, handles new parts,
-- and reapplies CanTouch=false every 60 seconds (independent of character respawns).
local function getCurrentObby()
    local tabby = workspace:FindFirstChild("Tabby")
    local adminHouse = tabby and tabby:FindFirstChild("Admin_House")
    return adminHouse and adminHouse:FindFirstChild("Obby")
end

local function disableObbyTouch(instance)
    if instance and instance:IsA("BasePart") then
        pcall(function()
            if instance.CanTouch then
                instance.CanTouch = false
            end
        end)
    end
end

local function enforceObbyTouchDisabled(obby)
    if not obby then return false end
    for _, instance in ipairs(obby:GetDescendants()) do
        disableObbyTouch(instance)
    end
    if obby:IsA("BasePart") then
        disableObbyTouch(obby)
    end
    return true
end

task.spawn(function()
    local lastObby
    while true do
        local currentObby = getCurrentObby()
        if currentObby then
            if currentObby ~= lastObby then
                lastObby = currentObby
                print("<4SQ T7> Anti-Obby-Kill attached to current obby")
            end
            enforceObbyTouchDisabled(currentObby)
        else
            lastObby = nil
        end
        task.wait(60)
    end
end)

-- Catch newly inserted obby parts immediately, including after the model is recreated.
workspace.DescendantAdded:Connect(function(instance)
    task.defer(function()
        local currentObby = getCurrentObby()
        if currentObby and (instance == currentObby or instance:IsDescendantOf(currentObby)) then
            disableObbyTouch(instance)
            for _, descendant in ipairs(instance:GetDescendants()) do
                disableObbyTouch(descendant)
            end
        end
    end)
end)

-- Initial pass so protection is active as soon as this script starts.
if not enforceObbyTouchDisabled(getCurrentObby()) then
    warn("<4SQ T7> Obby not found yet; Anti-Obby-Kill will keep checking every 60 seconds.")
end

local AntiAFKEnabled = false
local AntiAFKConnection

Handler:AddCommand("antiafk", {
    Args = {},
    Aliases = {"afk"},
    Description = "Toggles Anti-AFK."
}, function()

    local Player = game:GetService("Players").LocalPlayer
    local VirtualUser = game:GetService("VirtualUser")

    AntiAFKEnabled = not AntiAFKEnabled

    if AntiAFKConnection then
        AntiAFKConnection:Disconnect()
        AntiAFKConnection = nil
    end

    if not AntiAFKEnabled then
        sendLegacyMessage("h " .. string.rep("\n", 12) .. "<4SQ T7> ANTI-AFK DISABLED")
        return
    end

    AntiAFKConnection = Player.Idled:Connect(function()
        if not AntiAFKEnabled then return end

        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)

    sendLegacyMessage("h " .. string.rep("\n", 12) .. "<4SQ T7> IM AFK FOR A WHILE")
end)

local LoopGrab = false

Handler:AddCommand("lgrab", {
    Args = {},
    Aliases = {},
    Description = "Continuously grabs all admin pads."
}, function()
    if LoopGrab then return end
    LoopGrab = true

    task.spawn(function()
        while LoopGrab do
            local Character = game.Players.LocalPlayer.Character
            local Play = Character and Character:FindFirstChild("HumanoidRootPart")
            local Pads = workspace.Terrain._Game.Admin.Pads:GetChildren()

            if Play then
                for _, Pad in ipairs(Pads) do
                    local Head = Pad:FindFirstChild("Head")

                    if Head then
                        firetouchinterest(Head, Play, 0)
                        firetouchinterest(Head, Play, 1)
                    end
                end
            end

            task.wait(0.1)
        end
    end)
end)

Handler:AddCommand("stoplgrab", {
    Args = {},
    Aliases = {},
    Description = "Stops loop taking admin pads."
}, function()
    LoopGrab = false
end)

local antisRunning = false
local antisConnections = {}

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

Handler:AddCommand("antis", {
    Args = {},
    Aliases = {},
    Description = "Enables all anti protections."
}, function()

    if antisRunning then return end
    antisRunning = true

    task.spawn(function()
        local wasFrozen = false
        local wasBlind = false
        local wasPunished = false
        local wasJailed = false

        while antisRunning do
            task.wait(0.2)

            -- ANTI-FREEZE
            local character = LocalPlayer.Character
            local frozen = false

            if character then
                for _, obj in ipairs(character:GetDescendants()) do
                    if obj:IsA("BasePart") and obj.Anchored then
                        frozen = true
                        break
                    end
                end
            end

            if frozen and not wasFrozen then
                Functions:Chat("unfreeze")
            end
            wasFrozen = frozen

            -- ANTI-BLIND
            local gui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            local blind = gui and gui:FindFirstChild("EFFECTGUIBLIND", true)

            if blind and not wasBlind then
                Functions:Chat("unblind")
            end
            wasBlind = blind ~= nil

            -- ANTI-JAIL
            local jailed = false

            for _, obj in ipairs(Workspace:GetDescendants()) do
                if string.find(string.lower(obj.Name),
                    string.lower(LocalPlayer.Name), 1, true)
                    and string.find(string.lower(obj.Name), "jail", 1, true) then

                    jailed = true
                    break
                end
            end

            if jailed and not wasJailed then
                Functions:Chat("unjail")
            end
            wasJailed = jailed
        end
    end)
end)

Handler:AddCommand("stopantis", {
    Args = {},
    Aliases = {},
    Description = "Disables all anti protections."
}, function()

    antisRunning = false
end)

local antiFlingRunning = false
local flingConnection
local characterConnection

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function setupAntiFling(character)
    if flingConnection then
        flingConnection:Disconnect()
        flingConnection = nil
    end

    local root = character:WaitForChild("HumanoidRootPart")

    flingConnection = root:GetPropertyChangedSignal(
        "AssemblyLinearVelocity"
    ):Connect(function()

        if not antiFlingRunning then return end

        if root.AssemblyLinearVelocity.Magnitude > 100 then
            Functions:Chat("reset")
        end
    end)
end

local antiBanhammerRunning = false
local detectedBanhammers = {}

Handler:AddCommand("antibanhammer", {
    Args = {},
    Aliases = {},
    Description = "Detects and removes Banhammer users."
}, function()

    if antiBanhammerRunning then return end

    antiBanhammerRunning = true
    detectedBanhammers = {}

    sendLegacyMessage("h " .. string.rep("\n", 12) ..
        "<4SQ T7> ANTIBANHAMMER ACTIVATED")

    task.spawn(function()
        local Players = game:GetService("Players")
        local LocalPlayer = Players.LocalPlayer

        local function HasBanhammer(Player)
            local function Check(Container)
                if not Container then return false end

                for _, Item in ipairs(Container:GetChildren()) do
                    if Item:IsA("Tool")
                        and Item.Name:lower():find("banhammer", 1, true) then
                        return true
                    end
                end

                return false
            end

            return Check(Player:FindFirstChildOfClass("Backpack"))
                or Check(Player.Character)
        end

        local function PunishTarget(Target)
            if Target == LocalPlayer or Functions:IsWhitelisted(Target) then return end
            if detectedBanhammers[Target] then return end

            detectedBanhammers[Target] = true

            task.spawn(function()
                if not antiBanhammerRunning then return end
                if not Target.Parent then return end

                print("[4SQ T7] Banhammer detected:", Target.Name)

                local Character = Target.Character
                if not Character then return end

                local Arm =
                    Character:FindFirstChild("Right Arm")
                    or Character:FindFirstChild("RightUpperArm")
                    or Character:FindFirstChild("RightHand")

                if Arm and Arm:IsA("BasePart") then
                    local Success, Error = pcall(function()
                        f3x({"Remove", {Arm}})
                    end)

                    if not Success then
                        warn("[4SQ T7] Right arm removal failed:", Error)
                    end
                end

                task.wait(0.2)

                if antiBanhammerRunning and Target.Parent then
                    sendLegacyMessage("respawn " .. Target.Name)
                end
            end)
        end

        while antiBanhammerRunning do
            task.wait(0.2)

            for _, Player in ipairs(Players:GetPlayers()) do
                if Player ~= LocalPlayer then
                    if HasBanhammer(Player) then
                        PunishTarget(Player)
                    else
                        detectedBanhammers[Player] = nil
                    end
                end
            end
        end
    end)
end)

Handler:AddCommand("stopantibanhammer", {
    Args = {},
    Aliases = {},
    Description = "Disables Anti-Banhammer."
}, function()

    antiBanhammerRunning = false
    detectedBanhammers = {}

    sendLegacyMessage("h " .. string.rep("\n", 12) ..
        "<4SQ T7> ANTIBANHAMMER DISABLED")
end)

Handler:AddCommand("crash", {
    Args = {},
    Aliases = {},
    Description = "Runs the server test."
}, function()

    Functions:Chat("loadmap/3")
    task.wait(0.5)
    Functions:Chat("loadmap/3")
    task.wait(0.5)
    Functions:Chat("loadmap/3")
    task.wait(1)

    Functions:Chat("FOGEND 0")
    Functions:Chat("TIME 0")
    Functions:Chat("music 9039981149")

    -- ACTIVATE CLAG 10 TIMES
for i = 1, 10 do
    Handler:RunCommand("clag", {}, "")
end

    local Regen = workspace.Terrain._Game.Admin.Regen
    local ClickDetector = Regen:FindFirstChildOfClass("ClickDetector")

    if ClickDetector then
        fireclickdetector(ClickDetector)
    end

    sendLegacyMessage("h " .. string.rep("\n", 12) ..
        "SERVER CRASHED BY WAKAS897!\n\n\n\n" ..
        "SERVER CRASHED BY WAKAS897!\n\n\n\n" ..
        "SERVER CRASHED BY WAKAS897!\n\n\n\n" ..
        "SERVER CRASHED BY WAKAS897!\n\n\n\n" ..
        "SERVER CRASHED BY WAKAS897!")

end)

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local ServerProtectionRunning = false
local ProtectionLoopRunning = false
local ProtectionConnections = {}
local AntiKillConnections = {}
local Detected = {}

local function Chat(message)
    Functions:Chat(message)
end

local function IsProtectionActiveFor(player)
    return ServerProtectionRunning or Functions:IsWhitelisted(player)
end

local function SendOnce(key, message)
    if Detected[key] then return end
    Detected[key] = true
    Chat(message)
end

local function ResetDetection(key)
    Detected[key] = nil
end

local function CheckPlayer(player)
    if player == Players.LocalPlayer or not IsProtectionActiveFor(player) then return end

    local name = player.Name
    local character = player.Character
    if not character then return end

    local gui = player:FindFirstChildOfClass("PlayerGui")
    local blind = gui and gui:FindFirstChild("EFFECTGUIBLIND", true)
    if blind then SendOnce("Blind_" .. name, "unblind " .. name)
    else ResetDetection("Blind_" .. name) end

    local jailed = false
    for _, obj in ipairs(workspace:GetDescendants()) do
        local lowerName = string.lower(obj.Name)
        if string.find(lowerName, string.lower(name), 1, true)
            and string.find(lowerName, "jail", 1, true) then
            jailed = true
            break
        end
    end
    if jailed then SendOnce("Jail_" .. name, "unjail " .. name)
    else ResetDetection("Jail_" .. name) end

    local frozen = false
    for _, obj in ipairs(character:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Anchored then frozen = true break end
    end
    if frozen then SendOnce("Freeze_" .. name, "thaw " .. name)
    else ResetDetection("Freeze_" .. name) end

    if character:IsDescendantOf(Lighting) then
        SendOnce("Punish_" .. name, "unpunish " .. name)
    else ResetDetection("Punish_" .. name) end

    local hasBanhammer = false
    local function CheckTools(container)
        if not container then return end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and string.find(string.lower(item.Name), "banhammer", 1, true) then
                hasBanhammer = true
                break
            end
        end
    end
    CheckTools(player:FindFirstChildOfClass("Backpack"))
    CheckTools(character)
    if hasBanhammer then SendOnce("Banhammer_" .. name, "ungear " .. name)
    else ResetDetection("Banhammer_" .. name) end
end

local function SetupAntiKill(player)
    if player == Players.LocalPlayer or AntiKillConnections[player] then return end

    local function ConnectCharacter(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        if not humanoid then return end
        humanoid.Died:Connect(function()
            if not IsProtectionActiveFor(player) then return end
            Chat("reset " .. player.Name)
            task.wait(1)
            if IsProtectionActiveFor(player) then Chat("thaw " .. player.Name) end
        end)
    end

    local connection = player.CharacterAdded:Connect(ConnectCharacter)
    AntiKillConnections[player] = connection
    if player.Character then task.spawn(ConnectCharacter, player.Character) end
end

local function EnsureProtectionLoop()
    if ProtectionLoopRunning then return end
    ProtectionLoopRunning = true
    task.spawn(function()
        while ServerProtectionRunning or Functions:HasWhitelistedPlayers() do
            for _, player in ipairs(Players:GetPlayers()) do
                if ServerProtectionRunning or Functions:IsWhitelisted(player) then
                    SetupAntiKill(player)
                    CheckPlayer(player)
                end
            end
            task.wait(0.2)
        end
        ProtectionLoopRunning = false
    end)
end

Players.PlayerAdded:Connect(function(player)
    -- Player.Name is checked against the temporary whitelist; rejoining as a new
    -- player instance in this same running client still receives the session rule.
    if ServerProtectionRunning or Functions:IsWhitelisted(player) then
        SetupAntiKill(player)
        EnsureProtectionLoop()
    end
end)

Players.PlayerRemoving:Connect(function(player)
    local connection = AntiKillConnections[player]
    if connection then connection:Disconnect() end
    AntiKillConnections[player] = nil
end)

Handler:AddCommand("sprotection", {
    Args = {},
    Aliases = {},
    Description = "Enables all server protections."
}, function()
    if ServerProtectionRunning then return end
    ServerProtectionRunning = true
    table.clear(Detected)
    for _, player in ipairs(Players:GetPlayers()) do SetupAntiKill(player) end
    EnsureProtectionLoop()
    sendLegacyMessage("h " .. string.rep("\n", 12) .. "<4SQ T7> SERVER PROTECTION ACTIVATED")
end)

Handler:AddCommand("unsprotection", {
    Args = {},
    Aliases = {},
    Description = "Disables global server protection; whitelist protection stays active."
}, function()
    ServerProtectionRunning = false
    table.clear(Detected)
    EnsureProtectionLoop() -- Keeps protection running for whitelisted players only.
    sendLegacyMessage("h " .. string.rep("\n", 16) .. "<4SQ T7> SERVER PROTECTION DISABLED (WHITELISTED PLAYER STAY PROTECTED!)")
    Functions:Notification("ServerProtection", "Global protection disabled. Whitelisted players remain protected.", 4)
end)

-- Temporary username-based whitelist commands. Entries disappear when this script/session restarts.
Handler:AddCommand("whitelist", {
    Args = {},
    Aliases = {"wl"},
    Description = "Adds a uniquely matched online username to the temporary protection whitelist, or lists entries."
}, function(Arguments)
    local requested = Arguments[1]
    if not requested or requested == "" then
        local names = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if Functions:IsWhitelisted(player) then
                table.insert(names, player.Name)
            end
        end
        table.sort(names)
        local output = #names > 0 and table.concat(names, ", ") or "No players are currently whitelisted."
        print("[4SQ T7 Whitelist] " .. output)
        Functions:Notification("Whitelist", output, 6)
        return
    end

    local target, resolveError = ResolveOnlineUsername(requested)
    if not target then
        Functions:Notification("Whitelist", resolveError or "Player not found.", 6)
        return
    end

    local key = string.lower(target.Name)
    if TemporaryWhitelist[key] then
        Functions:Notification("Whitelist", target.Name .. " is already whitelisted.", 3)
        return
    end

    TemporaryWhitelist[key] = true
    SetupAntiKill(target)

    -- Remove this framework's own gearban state and stored ID-ban entry, if present.
    if Commands["ungb"] then
        pcall(function() Commands["ungb"][2]({target.Name}) end)
    end
    local removedBan = false
    for index = #Settings.BannedPlayers, 1, -1 do
        if tonumber(Settings.BannedPlayers[index]) == target.UserId then
            table.remove(Settings.BannedPlayers, index)
            removedBan = true
        end
    end
    if removedBan then Functions:RegenerateSettings() end

    EnsureProtectionLoop()
    local message = target.Name .. " added. Whitelist is temporary and clears when this script/session restarts."
    Functions:Notification("Whitelist", message, 5)
    sendLegacyMessage("h " .. string.rep("\n", 16) .. "<4SQ T7> " .. target.Name .. " ADDED TO THE WHITELIST")
    print("[4SQ T7 Whitelist] Added username: " .. target.Name)
end)

Handler:AddCommand("unwhitelist", {
    Args = {"*Username*"},
    Aliases = {"unwl"},
    Description = "Removes a uniquely matched online username from the temporary protection whitelist."
}, function(Arguments)
    local requested = Arguments[1]
    if not requested then return end

    local target, resolveError = ResolveOnlineUsername(requested)
    if not target then
        Functions:Notification("Whitelist", resolveError or "Player not found.", 6)
        return
    end

    local key = string.lower(target.Name)
    if not TemporaryWhitelist[key] then
        Functions:Notification("Whitelist", target.Name .. " is not whitelisted.", 3)
        return
    end

    TemporaryWhitelist[key] = nil
    for _, prefix in ipairs({"Blind_", "Jail_", "Freeze_", "Punish_", "Banhammer_"}) do
        ResetDetection(prefix .. target.Name)
    end
    Functions:Notification("Whitelist", target.Name .. " removed. Whitelist protection is now off for them.", 4)
    sendLegacyMessage("h " .. string.rep("\n", 16) .. "<4SQ T7> " .. target.Name .. " REMOVED FROM THE WHITELIST")
    print("[4SQ T7 Whitelist] Removed username: " .. target.Name)
end)

Handler:AddCommand("stopcrash", {
    Args = {},
    Aliases = {},
    Description = "Stops the test and removes allowed garbage."
}, function()

    -- Run the game's commands
    Functions:Chat("clr")
    Functions:Chat("fix")

    -- Custom CLR cleanup
    local Players = game:GetService("Players")
    local Terrain = workspace.Terrain

    Functions:Chat("btools me")
    task.wait(1)

    local ToBeRemoved = {}
    local Checked = {}

    for _, v in ipairs(workspace:GetDescendants()) do

        if not Checked[v]
            and v.Parent
            and v ~= workspace
            and not v:IsDescendantOf(Terrain)
            and not Functions:IsDescendantOfPlayerCharacter(v)
            and not Players:GetPlayerFromCharacter(v)
            and v.Name ~= "Status"
        then

            local Success, Result = pcall(function()
                return Functions:IsItemAllowed(v)
            end)

            if Success and Result then
                Checked[v] = true
                table.insert(ToBeRemoved, v)
            end
        end
    end

    print("[CLR] Objects found:", #ToBeRemoved)

    if #ToBeRemoved > 0 then
        local Success, ErrorMessage = pcall(function()
            f3x({"Remove", ToBeRemoved})
        end)

        if Success then
            Functions:Notification(
                "CLR",
                "Removal request sent for " .. #ToBeRemoved .. " objects.",
                4
            )
        else
            warn("[CLR] Removal failed:", ErrorMessage)
            Functions:Notification("CLR", "Removal failed.", 4)
        end
    else
        Functions:Notification(
            "CLR",
            "No removable objects were found.",
            4
        )
    end

end)

local MESH_BATCH_SIZE = 40

local function ProcessMeshBatch(Parts)
    local CreateBatch = {}

    -- Find parts that need a new mesh
    for _, Part in ipairs(Parts) do
        if Part:IsA("BasePart")
            and not Part:FindFirstChildOfClass("SpecialMesh") then

            table.insert(CreateBatch, {
                Part = Part
            })
        end
    end

    -- Add meshes before changing their properties
    if #CreateBatch > 0 then
        f3x({"CreateMeshes", CreateBatch})
    end

    -- Set File type and zero XYZ scale on every part
    local MeshBatch = {}

    for _, Part in ipairs(Parts) do
        if Part:IsA("BasePart") then
            table.insert(MeshBatch, {
                Part = Part,
                MeshType = Enum.MeshType.FileMesh,
                Scale = Vector3.new(0, 0, 0)
            })
        end
    end

    if #MeshBatch > 0 then
        f3x({"SyncMesh", MeshBatch})
    end
end

local function FixMeshParts(Parts)
    for Start = 1, #Parts, MESH_BATCH_SIZE do
        local Batch = {}

        for Index = Start, math.min(
            Start + MESH_BATCH_SIZE - 1,
            #Parts
        ) do
            table.insert(Batch, Parts[Index])
        end

        ProcessMeshBatch(Batch)
        task.wait(0.1)
    end
end

local function GetAdminHouse()
    local Tabby = workspace:FindFirstChild("Tabby")
    if not Tabby then return nil end

    return Tabby:FindFirstChild("Admin_House")
end

-- DEL HOUSE
Handler:AddCommand("delhouse", {
    Args = {},
    Description = "Sets house and Build_Stuff meshes to File with zero XYZ scale."
}, function(Arguments)
    local AdminHouse = GetAdminHouse()
    if not AdminHouse then return end

    local Parts = {}

    for _, Name in ipairs({"House", "Build_Stuff"}) do
        local Folder = AdminHouse:FindFirstChild(Name)

        if Folder then
            for _, Object in ipairs(Folder:GetDescendants()) do
                if Object:IsA("BasePart") then
                    table.insert(Parts, Object)
                end
            end
        end
    end

    FixMeshParts(Parts)
end)

-- DEL OBBY
Handler:AddCommand("delobby", {
    Args = {},
    Description = "Sets obby and obbybox meshes to File with zero XYZ scale."
}, function(Arguments)
    local AdminHouse = GetAdminHouse()
    if not AdminHouse then return end

    local Parts = {}
    local Added = {}

    for _, Object in ipairs(AdminHouse:GetDescendants()) do
        local Name = string.lower(Object.Name)

        if Name == "obby"
            or Name == "obbybox"
            or Name == "obby box" then

            if Object:IsA("BasePart") then
                if not Added[Object] then
                    Added[Object] = true
                    table.insert(Parts, Object)
                end
            else
                for _, Child in ipairs(Object:GetDescendants()) do
                    if Child:IsA("BasePart")
                        and not Added[Child] then

                        Added[Child] = true
                        table.insert(Parts, Child)
                    end
                end
            end
        end
    end

    FixMeshParts(Parts)
end)

-- DEL WORKSPACE
Handler:AddCommand("delws", {
    Args = {},
    Description = "Sets all map meshes to File with zero XYZ scale."
}, function(Arguments)
    local Players = game:GetService("Players")
    local Parts = {}

    for _, Object in ipairs(workspace:GetDescendants()) do
        if Object:IsA("BasePart")
            and not Object:IsDescendantOf(workspace.Terrain) then

            local IsCharacterPart = false

            for _, Player in ipairs(Players:GetPlayers()) do
                if Player.Character
                    and Object:IsDescendantOf(Player.Character) then

                    IsCharacterPart = true
                    break
                end
            end

            if not IsCharacterPart then
                table.insert(Parts, Object)
            end
        end
    end

    FixMeshParts(Parts)
end)

Handler:AddCommand("kurd", {
    Args = {},
    Aliases = {},
    Description = "Applies decal 13326903261 to the house, baseplate, grinds and obby."
}, function(Arguments)

    local ASSET_ID = 13326903261

    local Faces = {
        Enum.NormalId.Front,
        Enum.NormalId.Back,
        Enum.NormalId.Left,
        Enum.NormalId.Right,
        Enum.NormalId.Top,
        Enum.NormalId.Bottom
    }

    local Parts = {}
    local Added = {}

    local function AddPart(Object)
        if Object and Object:IsA("BasePart") and not Added[Object] then
            Added[Object] = true
            table.insert(Parts, Object)
        end
    end

    local function AddFolder(Object)
        if not Object then return end

        AddPart(Object)

        for _, Item in ipairs(Object:GetDescendants()) do
            AddPart(Item)
        end
    end

    -- FIND ADMIN HOUSE
    local AdminHouse = workspace:FindFirstChild("Admin_House", true)

    if AdminHouse then
        AddFolder(AdminHouse:FindFirstChild("House"))
        AddFolder(AdminHouse:FindFirstChild("Build_Stuff"))
    end

    -- BASEPLATE
    AddFolder(workspace:FindFirstChild("Baseplate", true))

    -- GRINDS AND OBBY
    for _, Object in ipairs(workspace:GetDescendants()) do
        local Name = string.lower(Object.Name)

        if Name == "grinds"
            or Name == "grind"
            or Name == "obby"
            or Name == "obbybox"
            or Name == "obby box" then

            AddFolder(Object)
        end
    end

    if #Parts == 0 then
        warn("[KURD] No parts found.")
        return
    end

    print("[KURD] Found " .. #Parts .. " parts.")

    local Created = 0
    local Updated = 0

    -- PROCESS ONE FACE AT A TIME
    for _, Face in ipairs(Faces) do

        local CreateBatch = {}
        local TextureBatch = {}

        for _, Part in ipairs(Parts) do

            local HasDecal = false

            for _, Child in ipairs(Part:GetChildren()) do
                if Child:IsA("Decal") and Child.Face == Face then
                    HasDecal = true
                    break
                end
            end

            if not HasDecal then
                table.insert(CreateBatch, {
                    Part = Part,
                    Face = Face,
                    TextureType = "Decal"
                })
            end

            table.insert(TextureBatch, {
                Part = Part,
                Face = Face,
                TextureType = "Decal",
                Texture = "rbxassetid://" .. tostring(ASSET_ID)
            })
        end

        -- CREATE MISSING DECALS
        if #CreateBatch > 0 then
            local Success, Result = pcall(function()
                return f3x({
                    "CreateTextures",
                    CreateBatch
                })
            end)

            if Success and Result then
                Created += #CreateBatch
            elseif not Success then
                warn("[KURD] CreateTextures error:", Result)
            end

            task.wait(0.25)
        end

        -- APPLY ASSET ID
        local Success, Result = pcall(function()
            return f3x({
                "SyncTexture",
                TextureBatch
            })
        end)

        if Success then
            Updated += #TextureBatch
        else
            warn("[KURD] SyncTexture error:", Result)
        end

        task.wait(0.15)
    end

    print("[KURD] Finished.")
    print("[KURD] Parts:", #Parts)
    print("[KURD] Decals created:", Created)
    print("[KURD] Faces processed:", Updated)

end)

Handler:AddCommand("antikick", {
    Args = {},
    Aliases = {},
    Description = "Protects against skateboard kicks, teleport and blacklisted gear."
}, function(Arguments, FullString)

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer

    Variables.AntiKick = true

    Variables.AntiKickProtected = Variables.AntiKickProtected or {}
    Variables.AntiKickPunished = Variables.AntiKickPunished or {}
    Variables.AntiKickConnections = Variables.AntiKickConnections or {}

    local Protected = Variables.AntiKickProtected
    local Punished = Variables.AntiKickPunished
    local Connections = Variables.AntiKickConnections

    local WatchedContainers = {}
    local SkateboardId = "27902303"

    -- CLEAN UP PREVIOUS CONNECTIONS
    for _, Connection in ipairs(Connections) do
        pcall(function()
            Connection:Disconnect()
        end)
    end

    table.clear(Connections)

    if Variables.AntiKickConnection then
        Variables.AntiKickConnection:Disconnect()
        Variables.AntiKickConnection = nil
    end

    local function Track(Connection)
        table.insert(Connections, Connection)
        return Connection
    end

    -- CHECK SKATEBOARD ASSET ID
    local function HasSkateboardId(Object)
        local function MatchesId(Value)
            return Value ~= nil
                and tostring(Value):find(SkateboardId, 1, true) ~= nil
        end

        for _, Attribute in ipairs({
            "AssetId",
            "AssetID",
            "GearId",
            "GearID",
            "Id"
        }) do
            if MatchesId(Object:GetAttribute(Attribute)) then
                return true
            end
        end

        for _, Descendant in ipairs(Object:GetDescendants()) do
            for _, Property in ipairs({
                "MeshId",
                "TextureId",
                "TextureID"
            }) do
                local Success, Value = pcall(function()
                    return Descendant[Property]
                end)

                if Success and MatchesId(Value) then
                    return true
                end
            end
        end

        return false
    end

    -- CHECK BLOCKED GEAR
    local function IsBlockedGear(Object)
        if not Object:IsA("Tool") then
            return false
        end

        local Name = Object.Name:lower()

        -- ROBLOX Skateboard by name OR asset ID
        if Name:find("robloxskateboard", 1, true)
            or HasSkateboardId(Object) then
            return true
        end

        -- F3X / BUILDING TOOLS
        if Name:find("building tools", 1, true)
            or Name:find("f3x", 1, true)
            or Name:find("btools", 1, true) then
            return true
        end

        return false
    end

    -- REMOVE RIGHT ARM
    local function RemoveRightArm(Target)
        local Character = Target.Character
        if not Character then return false end

        local Arm =
            Character:FindFirstChild("Right Arm")
            or Character:FindFirstChild("RightUpperArm")
            or Character:FindFirstChild("RightHand")

        if not Arm or not Arm:IsA("BasePart") then
            warn("[4SQ T7] Right arm not found:", Target.Name)
            return false
        end

        local Success, Error = pcall(function()
            f3x({"Remove", {Arm}})
        end)

        if not Success then
            warn("[4SQ T7] Arm removal failed:", Error)
            return false
        end

        return true
    end

    -- PUNISH BLOCKED GEAR
    local function PunishPlayer(Target)
        if not Variables.AntiKick then return end
        if Target == LocalPlayer or Functions:IsWhitelisted(Target) then return end
        if Punished[Target] then return end

        Punished[Target] = true

        task.spawn(function()
            print("[4SQ T7] Blocked gear detected on:", Target.Name)

            local Removed = RemoveRightArm(Target)

            if Removed then
                task.wait(0.2)

                if Variables.AntiKick and Target.Parent then
                    sendLegacyMessage("respawn " .. Target.Name)
                end
            end

            task.wait(2)
            Punished[Target] = nil
        end)
    end

    -- WATCH BACKPACK
    local function WatchBackpack(Target, Backpack)
        if WatchedContainers[Backpack] then return end
        WatchedContainers[Backpack] = true

        Track(Backpack.ChildAdded:Connect(function(Object)
            if not Variables.AntiKick then return end

            if IsBlockedGear(Object) then
                PunishPlayer(Target)
            end
        end))

        for _, Object in ipairs(Backpack:GetChildren()) do
            if IsBlockedGear(Object) then
                PunishPlayer(Target)
            end
        end
    end

    -- WATCH CHARACTER
    local function WatchCharacter(Target, Character)
        if WatchedContainers[Character] then return end
        WatchedContainers[Character] = true

        Track(Character.ChildAdded:Connect(function(Object)
            if not Variables.AntiKick then return end

            if IsBlockedGear(Object) then
                PunishPlayer(Target)
            end
        end))

        for _, Object in ipairs(Character:GetChildren()) do
            if IsBlockedGear(Object) then
                PunishPlayer(Target)
            end
        end
    end

    -- WATCH PLAYERS
    local function WatchPlayer(Target)
        if Target == LocalPlayer or Functions:IsWhitelisted(Target) then return end

        local Backpack = Target:FindFirstChildOfClass("Backpack")

        if Backpack then
            WatchBackpack(Target, Backpack)
        end

        if Target.Character then
            WatchCharacter(Target, Target.Character)
        end

        Track(Target.ChildAdded:Connect(function(Object)
            if Object:IsA("Backpack") then
                WatchBackpack(Target, Object)
            end
        end))

        Track(Target.CharacterAdded:Connect(function(Character)
            WatchCharacter(Target, Character)

            local NewBackpack = Target:FindFirstChildOfClass("Backpack")

            if NewBackpack then
                WatchBackpack(Target, NewBackpack)
            end
        end))
    end

    for _, Target in ipairs(Players:GetPlayers()) do
        WatchPlayer(Target)
    end

    Track(Players.PlayerAdded:Connect(WatchPlayer))

    -- SKATEBOARD PLATFORM REMOVAL
    local function RemoveSkateboardPlatform(Object)
        if not Variables.AntiKick then return end
        if not Object or Object.Name ~= "SkateboardPlatform" then return end
        if not Object:IsA("BasePart") then return end
        if Protected[Object] then return end

        pcall(function()
            f3x({"Remove", {Object}})
        end)

        pcall(function()
            Object:Destroy()
        end)

        print("[4SQ T7] SkateboardPlatform removed.")
    end

    -- REMOVE EXISTING PLATFORMS
    for _, Object in ipairs(workspace:GetDescendants()) do
        RemoveSkateboardPlatform(Object)
    end

    -- DETECT NEW PLATFORMS
    Track(workspace.DescendantAdded:Connect(function(Object)
        if Object.Name == "SkateboardPlatform" then
            RemoveSkateboardPlatform(Object)
        end
    end))

    -- ANTI TELEPORT
    local InvalidStates = {
        Enum.HumanoidStateType.Freefall,
        Enum.HumanoidStateType.Jumping,
        Enum.HumanoidStateType.Landed
    }

    local function SetupAntiTeleport(Character)
        local Humanoid = Character:WaitForChild("Humanoid")
        local Root = Character:WaitForChild("HumanoidRootPart")

        if not Variables.AntiKick then return end

        local LastPosition = Root.CFrame

        Track(RunService.RenderStepped:Connect(function(dt)
            if not Variables.AntiKick or not Root.Parent then return end

            local Distance =
                (Root.Position - LastPosition.Position).Magnitude

            local Limit = (Humanoid.WalkSpeed * 1.5) * dt

            if Distance > Limit
                and not table.find(InvalidStates, Humanoid:GetState()) then

                Root.CFrame = LastPosition
            end

            LastPosition = Root.CFrame
        end))
    end

    -- CURRENT CHARACTER
    if LocalPlayer.Character then
        task.spawn(SetupAntiTeleport, LocalPlayer.Character)
    end

    -- FUTURE CHARACTERS
    Track(LocalPlayer.CharacterAdded:Connect(function(Character)
        task.spawn(SetupAntiTeleport, Character)
    end))

    print("[4SQ T7] AntiKick enabled.")

    Functions:Notification(
        "AntiKick",
        "ROBLOXSkateboard, F3X, BTools and AntiTeleport protection enabled.",
        4
    )
end)


-- UNANTIKICK
Handler:AddCommand("stopantikick", {
    Args = {},
    Aliases = {},
    Description = "Disable AntiKick."
}, function()

    Variables.AntiKick = false

    if Variables.AntiKickConnection then
        Variables.AntiKickConnection:Disconnect()
        Variables.AntiKickConnection = nil
    end

    if Variables.AntiKickConnections then
        for _, Connection in ipairs(Variables.AntiKickConnections) do
            pcall(function()
                Connection:Disconnect()
            end)
        end

        table.clear(Variables.AntiKickConnections)
    end

    if Variables.AntiKickPunished then
        table.clear(Variables.AntiKickPunished)
    end

    Functions:Notification(
        "AntiKick",
        "Protection disabled.",
        3
    )
end)

Handler:AddCommand("strike", {
    Args = {"*Player"},
    Aliases = {},
    Description = "Equip and fire 20 Airstrike gears."
}, function(Arguments)
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer

    local Target = FindPlayer(Arguments[1])
    if not Target then
        Functions:Notification("Strike", "Player not found.", 3)
        return
    end

    local TargetCharacter = Target.Character
    local TargetRoot = TargetCharacter and TargetCharacter:FindFirstChild("HumanoidRootPart")
    local TargetHumanoid = TargetCharacter and TargetCharacter:FindFirstChildOfClass("Humanoid")

    if not TargetRoot or not TargetHumanoid or TargetHumanoid.Health <= 0 then
        Functions:Notification("Strike", "Target has no valid position.", 3)
        return
    end

    local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local Humanoid = Character:WaitForChild("Humanoid")
    local GearName = "Tactical Airstrike"

    local function GetGears()
        local Gears = {}
        for _, Container in ipairs({LocalPlayer.Backpack, Character}) do
            for _, Tool in ipairs(Container:GetChildren()) do
                if Tool:IsA("Tool") and Tool.Name == GearName then
                    table.insert(Gears, Tool)
                end
            end
        end
        return Gears
    end

    local Gears = GetGears()

    for i = #Gears + 1, 20 do
        sendLegacyMessage("gear me 88885539")
    end

    local StartTime = tick()
    repeat
        task.wait(0.05)
        Gears = GetGears()
    until #Gears >= 20 or tick() - StartTime >= 10

    if #Gears < 20 then
        Functions:Notification("Strike", "Only received " .. #Gears .. " of 20 gears.", 4)
        return
    end

    local Position = TargetRoot.Position

    -- Equip all 20
    for _, Gear in ipairs(Gears) do
        Gear.Parent = Character
    end

    -- Fire all 20 at the same position
    for _, Gear in ipairs(Gears) do
        local Remote = Gear:FindFirstChild("OnMouseClick")
        if Remote then
            Remote:FireServer(Position)
        end
    end

    print("[STRIKE] Equipped and fired:", #Gears)
    print("[STRIKE] Target:", Target.Name)
    print("[STRIKE] Position:", Position)
end)

Handler:AddCommand("skateboardkicksetup", {Args = {}, Aliases = {"ypg"}, Description = "Sets up the skateboard kick."}, function(Arguments, FullString)
    if Variables.SKickFolder and Variables.SKickFolder.Parent == workspace["Realistic Bloom"] and Variables.SKickFolder:FindFirstChildOfClass("SkateboardPlatform") then
        Functions:Notification("Error", "Kick Folder Already Exists!", 3)
        return
    end
    local ToBeRemoved = {}
    for i,v in workspace:GetChildren() do
        if v.Name == "Skateboard" then
            table.insert(ToBeRemoved, v)
        end
    end
    f3x({"Remove", ToBeRemoved})
    Functions:Chat("gear me 27902303")
    local SkateboardTool = game.Players.LocalPlayer.Backpack:WaitForChild("ROBLOXSkateboard", 3)
    if not SkateboardTool then
        Functions:Notification("Error", "Failed to get tool.", 3)
        return
    end
    SkateboardTool.Parent = game.Players.LocalPlayer.Character
    SkateboardTool:Activate()
    local SkateboardModel = workspace:WaitForChild("Skateboard", 5)
    if not SkateboardModel then
        Functions:Notification("Error", "Failed to get model, did you place it?", 3)
        return
    end
    local SkateboardPlatform = SkateboardModel:WaitForChild("SkateboardPlatform", 3)
    if not SkateboardPlatform then
        Functions:Notification("Error", "Failed to get kickpart.", 3)
        return
    end
    task.spawn(function()
        f3x({"SetName", {SkateboardPlatform}, Functions:RandomString(math.random(25, 100))})
    end)
    f3x({"Remove", {SkateboardPlatform:FindFirstChildOfClass("Mesh")}})
    f3x({"SyncMaterial", {{Part = SkateboardPlatform, Transparency = 1}}})
    if SkateboardPlatform.Anchored == true then
        SkateboardPlatform:GetPropertyChangedSignal("Anchored"):Wait()
    end
    f3x({"SyncAnchor", {{Part = SkateboardPlatform, Anchored = true}}})
    f3x({"SyncResize", {{Part = SkateboardPlatform, CFrame = CFrame.new(0, -565, 0), Size = Vector3.new(50,50,50)}}})
    Variables.SKickFolder = f3x({"CreateGroup", "Model", workspace["Realistic Bloom"], {}})
    task.spawn(function()
        f3x({"SetName", {Variables.SKickFolder}, Functions:RandomString(math.random(25,100))})
    end)
    local TemporaryFolder = f3x({"CreateGroup", "Folder", Variables.SKickFolder, {SkateboardPlatform}})
    repeat task.wait() until TemporaryFolder and SkateboardPlatform.Parent == TemporaryFolder
    f3x({"Ungroup", {TemporaryFolder}})
    f3x({"Remove", {SkateboardModel}})
    repeat task.wait() until SkateboardPlatform.Parent == Variables.SKickFolder
    Functions:Chat("removetools others fuck")
    Functions:Notification("Success", "Set up successfully!", 3)
end)

Handler:AddCommand("skateboardkick", {Args = {"*Player*"}, Aliases = {"skick","py","kick"}, Description = "Sets up the skateboard kick."}, function(Arguments, FullString)
    if not Variables.SKickFolder or Variables.SKickFolder.Parent ~= workspace["Realistic Bloom"] or not Variables.SKickFolder:FindFirstChildOfClass("SkateboardPlatform") then
        Functions:Notification("Error", "Kick Folder Doesn't exist or is broken!", 3)
        return
    end
    local Targets = {}

if Arguments[1]:lower() == "all" then
    for _, Player in ipairs(game:GetService("Players"):GetPlayers()) do
        if Player ~= game:GetService("Players").LocalPlayer and not Functions:IsWhitelisted(Player) then
            table.insert(Targets, Player)
        end
    end
else
    Targets = gp(Arguments[1])
end

for i, v in ipairs(Targets) do
        task.spawn(function()
            local kicktime = os.clock()
            local SkateboardPlatform = Variables.SKickFolder:FindFirstChildOfClass("SkateboardPlatform")
            task.spawn(function()
                f3x({"Clone", {SkateboardPlatform}, v.Character})
            end)
            SkateboardPlatform = Functions:WaitForChildOfClass(v.Character, "SkateboardPlatform")
            local OriginalCFrame = SkateboardPlatform.CFrame
            f3x({"SyncResize", {{Part = SkateboardPlatform, CFrame = CFrame.new(math.random(10000, 100000),math.random(10000, 100000),math.random(10000, 100000)), Size = Vector3.new(100, 100, 100)}}})
            repeat task.wait() until SkateboardPlatform.CFrame ~= OriginalCFrame
            local SkateboardCFrame = SkateboardPlatform.CFrame
            local Con
            Con = SkateboardPlatform.ChildAdded:Connect(function(m)
                if m:IsA("Motor6D") ~= true then
                    return
                end
                Con:Disconnect()
                local FinalTime = tostring(math.floor((os.clock() - kicktime) * 1000))
                print("[<4SQ T7>]: Kicked player: \""..v.DisplayName.."\" in "..FinalTime.." milliseconds")
                Functions:Notification("Kicked "..v.DisplayName, FinalTime.."ms", 3)
                f3x({"Remove", {SkateboardPlatform, v.Character}})
            end)
            f3x({"SyncMove", {{Part = v.Character.HumanoidRootPart, CFrame = SkateboardCFrame}}})
            task.delay(10, function()
                if Con and Con.Connected then
                    Con:Disconnect()
                    print("[<4SQ T7>]: 10 seconds have passed, abandoning kick and cleaning up the mess.")
                    f3x({"Remove", {SkateboardPlatform, v.Character}})
                end
            end)
        end)
    end
end)

Handler:AddCommand("ban", {Args = {"*Player*"}, Aliases = {}, Description = "Bans a player using the skateboard method."}, function(Arguments, FullString)
    for i,v in gp(Arguments[1]) do
        if not Functions:IsWhitelisted(v) then
            table.insert(Settings.BannedPlayers, v.UserId)
            Commands["skateboardkick"][2]({v.Name})
        end
    end
    Functions:RegenerateSettings()
end)

Handler:AddCommand("joinmessages", {
    Args = {},
    Aliases = {"jm"},
    Description = "Enables join and leave hint messages."
}, function()

    if Variables.JoinMessages then return end

    Variables.JoinMessages = true

    task.spawn(function()
        task.wait(0.1)
        sendLegacyMessage("h " .. string.rep("\n", 18) ..
    "WAKAS897 JOINED THE SERVER!\n\n\n\n" ..
    "WAKAS897 JOINED THE SERVER!\n\n\n\n" ..
    "WAKAS897 JOINED THE SERVER!\n\n\n\n" ..
    "WAKAS897 JOINED THE SERVER!\n\n\n\n" ..
    "WAKAS897 JOINED THE SERVER!")
    end)

    Connections[#Connections + 1] = game.Players.PlayerAdded:Connect(function(Player)
        task.wait(0.1)

        if Variables.JoinMessages then
            sendLegacyMessage("h " .. string.rep("\n", 16) .. Player.Name .. " HAS JOINED THE SERVER!")
        end
    end)

    Connections[#Connections + 1] = game.Players.PlayerRemoving:Connect(function(Player)
        if Variables.JoinMessages then
            sendLegacyMessage("h " .. string.rep("\n", 12) .. Player.Name .. " HAS LEFT THE SERVER!")
        end
    end)
end)

Handler:AddCommand("unjm", {
    Args = {},
    Aliases = {},
    Description = "Disables join and leave hint messages."
}, function()

    Variables.JoinMessages = false

    for i = #Connections, 1, -1 do
        local Connection = Connections[i]

        if Connection then
            Connection:Disconnect()
            table.remove(Connections, i)
        end
    end
end)

Handler:AddCommand("idban", {Args = {"*User-Id*"}, Aliases = {}, Description = "Bans a user-id from joining."}, function(Arguments, FullString)
    local userId = tonumber(Arguments[1])
    if not userId or table.find(Settings.BannedPlayers, userId) then return end

    -- A currently whitelisted player must not be added to the persistent ban list.
    for _, player in ipairs(game.Players:GetPlayers()) do
        if player.UserId == userId and Functions:IsWhitelisted(player) then
            Functions:Notification("Whitelist", "That player is whitelisted; ID ban skipped.", 4)
            return
        end
    end

    table.insert(Settings.BannedPlayers, userId)
    for _, player in ipairs(game.Players:GetPlayers()) do
        if player.UserId == userId then
            Commands["skateboardkick"][2]({player.Name})
            break
        end
    end
    Functions:RegenerateSettings()
end)

Handler:AddCommand("keybind", {Args = {"*Add/Remove*", "*Text/BindToRemove*"}, Aliases = {"bind"}, Description = "Adds or removes a keybind."}, function(Arguments, FullString)
    local LA = string.lower(Arguments[1])
    local Text = string.sub(FullString, string.len(Arguments[1]) + 2)
    local AOR = (LA == "add" or LA == "remove") and LA
    if not AOR then
        return
    end
    local Con1
    if AOR == "add" then
        Variables.KeyBinds = false
        Functions:Notification("Paused Keybinds", "Press a key on your keyboard to bind it to your chosen text.", 5)
        Con1 = game:GetService("UserInputService").InputBegan:Connect(function(key, istyping)
            if istyping then
                return
            end
            local KeyCode = key.KeyCode.Name
            Settings.KeyBinds[KeyCode] = Text
            Functions:RegenerateSettings()
            Con1:Disconnect()
            task.defer(function()
                Variables.KeyBinds = true
                Functions:Notification("Unpaused Keybinds", "Bound \""..KeyCode.."\" to \""..Text.."\".", 5)
            end)
        end)
    elseif AOR == "remove" then
        local KeyBind = Settings.KeyBinds[Arguments[2]]
        if not KeyBind then
            return
        end
        Settings.KeyBinds[Arguments[2]] = nil
        Functions:Notification("Removed Keybind", "Unbound key \""..Arguments[2].."\".")
        Functions:RegenerateSettings()
    end
end)

local SpamRunning = false

local SpamRunning = false

Handler:AddCommand("spam", {
    Args = {"*Command"},
    Aliases = {},
    Description = "Spams a command."
}, function(Arguments, FullString)

    if SpamRunning then return end

    local Command = FullString:sub(Arguments[1]:len() + 2)

    if not Command or Command == "" then
        return
    end

    local commandWords = {}
    for word in string.gmatch(Command, "([^%s]+)") do
        table.insert(commandWords, string.lower(word))
    end
    local dangerousCommands = {
        kick = true, ban = true, idban = true, gearban = true, gb = true,
        explode = true, nuke = true, blind = true, punish = true, freeze = true,
        jail = true, skateboardkick = true, potatokick = true, setgrav = true
    }
    if dangerousCommands[commandWords[1]] then
        local targetWord = commandWords[2]
        if targetWord == "all" or targetWord == "others" then
            if Functions:HasWhitelistedPlayers() then
                Functions:Notification("Whitelist", "Spam stopped: group targets could include whitelisted players.", 4)
                return
            end
        elseif targetWord and Functions:IsWhitelisted(targetWord) then
            Functions:Notification("Whitelist", "Spam stopped: that target is whitelisted.", 4)
            return
        end
    end

    SpamRunning = true

    task.spawn(function()
        while SpamRunning do
            Functions:Chat(Command)
            task.wait(0.5)
        end
    end)
end)

Handler:AddCommand("stopspam", {
    Args = {},
    Aliases = {},
    Description = "Stops spam."
}, function()
    SpamRunning = false
end)

Handler:AddCommand("keybinds", {Args = {}, Aliases = {"binds"}, Description = "Lists active keybinds."}, function(Arguments, FullString)
    local Str = "\n \\ \\ KeyBinds / /\n"
    for i,v in Settings.KeyBinds do
        Str ..= i.." == \""..v.."\"\n"
    end
    print(Str)
end)

Handler:AddCommand("unban", {Args = {"*User-Id*"}, Aliases = {}, Description = "Unbans a player using their user-id."}, function(Arguments, FullString)
    local UserId = tonumber(Arguments[1])
    if table.find(Settings.BannedPlayers, UserId) then
        table.remove(Settings.BannedPlayers, table.find(Settings.BannedPlayers, UserId))
        local Success, Username = pcall(function()
            return game.Players:GetNameFromUserIdAsync(UserId)
        end)
        if Success then
            Functions:Notification("Success", "Unbanned: "..Username, 3)
        end
        Functions:RegenerateSettings()
    else
        Functions:Notification("Error", "Player not banned.", 3)
    end
end)

Handler:AddCommand("banlist", {Args = {}, Aliases = {"bans"}, Description = "Prints list of banned players"}, function(Arguments, FullString)
    local Str = "\n"
    for i,v in Settings.BannedPlayers do
        Str ..= tostring(v).."\n"
    end
    print(Str)
end)

local AntiSpeed = true
local Player = game.Players.LocalPlayer

local function SetupAntiSpeed(Character)
    local Humanoid = Character:WaitForChild("Humanoid")
    local NormalSpeed = Humanoid.WalkSpeed

    Humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if AntiSpeed and Humanoid.WalkSpeed ~= NormalSpeed then
            Humanoid.WalkSpeed = NormalSpeed
        end
    end)
end

if Player.Character then
    SetupAntiSpeed(Player.Character)
end

Player.CharacterAdded:Connect(SetupAntiSpeed)

Handler:AddCommand("clrbans", {Args = {}, Aliases = {}, Description = "Clears banlist."}, function(Arguments, FullString)
    Settings.BannedPlayers = {}
end)

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local wasPunished = false

local function sendUnpunish()
    sendLegacyMessage("unpunish me")
    end

game:GetService("RunService").Heartbeat:Connect(function()
    local character = player.Character
    if not character then return end

    if character:IsDescendantOf(Lighting) then
        if not wasPunished then
            wasPunished = true
            sendUnpunish()
        end
    elseif character:IsDescendantOf(workspace) then
        wasPunished = false
    end
end)

Handler:AddCommand("sl", {
    Args = {"*skat"},
    Aliases = {},
    Description = "Locks the server."
}, function(Arguments)
    if not Arguments[1] then return end

    local Option = "skateboard"
    if Option:sub(1, #Arguments[1]) ~= Arguments[1]:lower() then return end

    Variables.ServerLock = "Skateboard"
    sendLegacyMessage("h " .. string.rep("\n", 12) .. "<4SQ T7> SERVERLOCK ON")

    Functions:Notification("ServerLock", "Set mode to: Skateboard", 3)
end)

Handler:AddCommand("unsl", {
    Args = {},
    Aliases = {},
    Description = "Unlocks the server."
}, function()
    Variables.ServerLock = nil

    sendLegacyMessage("h " .. string.rep("\n", 16) .. "<4SQ T7> SERVERLOCK DISABLED")
    Functions:Notification("ServerLock", "Successfully disabled ServerLock", 3)
end)

local GearWatch = {}
local Connections = {}
local Punishing = {}

local function Disconnect(Player)
    if Connections[Player] then
        for _, Connection in ipairs(Connections[Player]) do
            Connection:Disconnect()
        end
        Connections[Player] = nil
    end
end

local function RemoveRightArm(Player)
    local Character = Player.Character
    if not Character then return end

    local Arm = Character:FindFirstChild("Right Arm")
        or Character:FindFirstChild("rightarm")

    if Arm and Arm:IsA("BasePart") then
        local Success, Error = pcall(function()
            f3x({"Remove", {Arm}})
        end)

        if Success then
            task.wait(0.2)
            sendLegacyMessage("respawn " .. Player.Name)
        else
            warn("[GEARBAN] Remove failed:", Error)
        end
    end
end

local function GearBan(Player)
    if not Player or Functions:IsWhitelisted(Player) then
        Functions:Notification("Whitelist", "Gearban skipped: target is whitelisted.", 3)
        return
    end

    Disconnect(Player)

    GearWatch[Player] = true
    Connections[Player] = {}

    sendLegacyMessage(
        "h " .. string.rep("\n", 12) ..
        "<4SQ T7> (" .. Player.Name .. ") HAS BEEN GEARBANNED!"
    )

    local function Punish(Object)
        if not GearWatch[Player] then return end
        if not Object:IsA("Tool") then return end
        if Punishing[Player] then return end

        Punishing[Player] = true

        task.spawn(function()
            RemoveRightArm(Player)
            sendLegacyMessage("ungear " .. Player.Name)

            Functions:Notification(
                "Gearban",
                "Removed " .. Player.Name .. "'s right arm.",
                3
            )

            task.wait(1)
            Punishing[Player] = nil
        end)
    end

    local function WatchBackpack(Backpack)
        table.insert(Connections[Player],
            Backpack.ChildAdded:Connect(Punish)
        )
    end

    local function WatchCharacter(Character)
        if not GearWatch[Player] then return end

        table.insert(Connections[Player],
            Character.ChildAdded:Connect(Punish)
        )

        local Backpack = Player:FindFirstChildOfClass("Backpack")
        if Backpack then
            WatchBackpack(Backpack)
        end
    end

    local Backpack = Player:FindFirstChildOfClass("Backpack")
    if Backpack then
        WatchBackpack(Backpack)
    end

    table.insert(Connections[Player],
        Player.ChildAdded:Connect(function(Object)
            if Object:IsA("Backpack") and GearWatch[Player] then
                WatchBackpack(Object)
            end
        end)
    )

    table.insert(Connections[Player],
        Player.CharacterAdded:Connect(WatchCharacter)
    )

    if Player.Character then
        WatchCharacter(Player.Character)
    end
end

local function GearUnban(Player)
    if not GearWatch[Player] then return end

    GearWatch[Player] = nil
    Punishing[Player] = nil
    Disconnect(Player)

    sendLegacyMessage(
        "h " .. string.rep("\n", 16) ..
        "<4SQ T7> (" .. Player.Name .. ") CAN USE GEARS AGAIN!"
    )
end

Handler:AddCommand("gb", {
    Args = {"*Player"},
    Aliases = {},
    Description = "Gearban a player."
}, function(Arguments)
    local Target = FindPlayer(Arguments[1])
    if Target then
        GearBan(Target)
    end
end)

Handler:AddCommand("ungb", {
    Args = {"*Player"},
    Aliases = {},
    Description = "Remove Gearban from a player."
}, function(Arguments)
    local Target = FindPlayer(Arguments[1])
    if Target then
        GearUnban(Target)
    end
end)

Handler:AddCommand("reg", {
    Args = {},
    Aliases = {},
    Description = "Clicks the admin regen button."
}, function()

    local Regen = workspace.Terrain._Game.Admin.Regen
    local ClickDetector = Regen:FindFirstChildOfClass("ClickDetector")

    if not ClickDetector then
        return
    end

    fireclickdetector(ClickDetector)
end)

local Player = game.Players.LocalPlayer

local function HasAdmin()
    local Pads = workspace.Terrain._Game.Admin.Pads

    for _, Pad in ipairs(Pads:GetChildren()) do
        if Pad.Name == Player.Name .. "'s admin" then
            return true
        end
    end

    return false
end

task.spawn(function()
    while Player.Parent do

        if not HasAdmin() then
            local Character = Player.Character

            if Character then
                local Root = Character:FindFirstChild("HumanoidRootPart")

                if Root then
                    local Pads = workspace.Terrain._Game.Admin.Pads

                    for _, Pad in ipairs(Pads:GetChildren()) do

                        if HasAdmin() then
                            break
                        end

                        local Head = Pad:FindFirstChild("Head")

                        if Head and Head:IsA("BasePart") then
                            local SavedCFrame = Head.CFrame
                            local SavedCanCollide = Head.CanCollide

                            Head.CanCollide = false
                            Head.CFrame = Root.CFrame

                            task.wait(0.1)

                            if Head and Head.Parent then
                                Head.CFrame = SavedCFrame
                                Head.CanCollide = SavedCanCollide
                            end

                            break
                        end
                    end
                end
            end
        end

        task.wait(1)
    end
end)

Handler:AddCommand("nuke", {
    Args = {"*Player"},
    Aliases = {},
    Description = "Repeats the explode command 20 times."
}, function(Arguments)

    local Targets = gp(Arguments[1])
    if #Targets == 0 then return end
    for i = 1, 20 do
        for _, Target in ipairs(Targets) do
            if Target.Parent == game.Players and not Functions:IsWhitelisted(Target) then
                Functions:Chat("explode " .. Target.Name)
            end
        end
        task.wait(0.1)
    end
end)

Handler:AddCommand("potatokicksetup", {Args = {}, Aliases = {"ypj"}, Description = "potato kick setup."}, function(Arguments, FullString)
    if Variables.PKS then
        return
    end
    local TempPart = f3x({"CreatePart", "Normal", CFrame.new(0,0,0), workspace["Realistic Bloom"]})
    f3x({"CreateLights", {{Part = TempPart, LightType = "PointLight"}}})
    f3x({"SyncLighting", {{Part = TempPart, LightType = "PointLight", Brightness = 0}}})
    Variables.PKS = TempPart:WaitForChild("PointLight")
    f3x({"SetName", {Variables.PKS}, Functions:RandomString(math.random(1,100))})
    f3x({"Ungroup", {TempPart}})
    Functions:Chat("gear me ??")
    local Tool = game.Players.LocalPlayer.Backpack:WaitForChild("Tool")
    Tool.Parent = game.Players.LocalPlayer.Character
    f3x({"SetParent", {Tool}, Variables.PKS})
    f3x({"SetName", {Tool}, Functions:RandomString(math.random(1,100))})
end)

Handler:AddCommand("gearblacklist", {Args = {"*On/Off*","Strict? (Y/N)"}, Aliases = {}, Description = "Monitors player inventories for blacklisted gear. (Strict will also monitor workspace)"}, function(Arguments, FullString)
    local LT = string.lower(Arguments[1])
    local LT2 = Arguments[2] and string.lower(Arguments[2])
    local AOR = (LT == "on" or LT == "off") and LT
    local AOR2 = (LT2 and (LT2 == "y" or LT2 == "n")) and LT2
    if not AOR then
        warn("[4SQ T7]: Invalid input (must be \"on\" or \"off\")")
        return
    elseif AOR == "off" then
        Variables.GearBlacklist = nil
        Functions:Notification("Gear Blacklist Disabled", "Disabled the gear blacklist.")
        return
    end
    if AOR2 and AOR2 == "y" then
        Variables.GearBlacklist = "Strict"
        Functions:Notification("Gear Blacklist Enabled", "Set blacklist mode to strict.")
        return
    end
    Variables.GearBlacklist = true
    Functions:Notification("Gear Blacklist Enabled", "Set blacklist mode to normal.")
end)

Handler:AddCommand("delpotatokicksetup", {Args = {}, Aliases = {"dpks"}, Description = "Deletes the potato kick setup."}, function(Arguments, FullString)
    if not Variables.PKS then
        return
    end
    f3x({"Remove", {Variables.PKS}})
    Variables.PKS = nil
end)

-- \\ Connections // --
task.spawn(function()
    Connections[#Connections + 1] = game.TextChatService.SendingMessage:Connect(function(Message)
        Message = Message.Text
        if string.sub(Message, 1, string.len(Settings.Prefix)) == Settings.Prefix then
            Message = string.sub(Message, string.len(Settings.Prefix) + 1)
            local Arguments = {}
            for i in string.gmatch(Message, "([^%s]+)") do
                table.insert(Arguments, i)
            end
            if not Arguments[1] then return end
            task.spawn(function()
                Handler:RunCommand(Arguments[1], {table.unpack(Arguments, 2)}, Message:sub(Arguments[1]:len() + 2))
            end)
        end
    end)
end)

-- \\ Legacy chat support (added so commands work on every account/chat type) // --
task.spawn(function()
    Connections[#Connections + 1] = LocalPlayer.Chatted:Connect(function(Message)
        local ok, Version = pcall(function() return game:GetService("TextChatService").ChatVersion end)
        if ok and Version == Enum.ChatVersion.TextChatService then return end -- new chat is handled above
        if string.sub(Message, 1, string.len(Settings.Prefix)) ~= Settings.Prefix then return end
        Message = string.sub(Message, string.len(Settings.Prefix) + 1)
        local Arguments = {}
        for i in string.gmatch(Message, "([^%s]+)") do
            table.insert(Arguments, i)
        end
        if not Arguments[1] then return end
        task.spawn(function()
            Handler:RunCommand(Arguments[1], {table.unpack(Arguments, 2)}, Message:sub(Arguments[1]:len() + 2))
        end)
    end)
end)

task.spawn(function()
    Connections[#Connections + 1] = workspace.DescendantAdded:Connect(function(Object)
        if Object:IsA("SkateboardPlatform") and Variables.AntiKick then
            Object.CanTouch = false
            Object:GetPropertyChangedSignal("CanTouch"):Connect(function()
                Object.CanTouch = false
            end)
        elseif Variables.GearBlacklist == "Strict" and Object:IsA("Tool") and table.find(SettingsPreset.BlacklistedGear, Object.Name) then
            task.defer(function()
                local plr = game.Players:GetPlayerFromCharacter(Object:FindFirstAncestorOfClass("Model"))
                if plr and (plr == game.Players.LocalPlayer or Functions:IsWhitelisted(plr)) then
                    return
                end
                f3x({"Remove", {Object}})
            end)
        end
    end)
end)

task.spawn(function()
    Connections[#Connections + 1] = game.Players.DescendantAdded:Connect(function(Tool)
        if Variables.GearBlacklist and Tool:IsA("Tool") and Tool.Parent:IsA("Backpack") and table.find(SettingsPreset.BlacklistedGear, Tool.Name) then
            local plr = Tool:FindFirstAncestorOfClass("Player")
            if plr and (plr == game.Players.LocalPlayer or Functions:IsWhitelisted(plr)) then
                return
            end
            Functions:Chat("ungear others")
        end
    end)
end)

task.spawn(function()
    Connections[#Connections + 1] = game.Players.LocalPlayer.PlayerGui.ChildAdded:Connect(function(Object)
        if Object:IsA("LocalScript") and Object.Name == "Crash" then
            Object.Enabled = false
            game.Debris:AddItem(Object,0)
            print("Intercepted potato crash script.")
        end
    end)
end)

task.spawn(function()
    Connections[#Connections + 1] = game.Players.PlayerAdded:Connect(function(Player)
        print("[4SQ T7]: Player \""..Player.DisplayName.."\" aka \""..Player.Name.."\" has joined the server, user-id: "..Player.UserId)
        if Functions:IsWhitelisted(Player) then
            print("[4SQ T7 Whitelist] Skipped join-time action for " .. Player.Name)
            return
        end
        if Variables.ServerLock and Variables.ServerLock == "Skateboard" then
            Player.CharacterAdded:Wait()
            repeat task.wait() until Player.Character:FindFirstChild("HumanoidRootPart") and Player.Character:FindFirstChild("Torso") and Player.Character:FindFirstChild("Head")
            Commands["skateboardkick"][2]({Player.Name})
        elseif table.find(Settings.BannedPlayers, Player.UserId) then
            Player.CharacterAdded:Wait()
            repeat task.wait() until Player.Character:FindFirstChild("HumanoidRootPart") and Player.Character:FindFirstChild("Torso") and Player.Character:FindFirstChild("Head")
            Commands["skateboardkick"][2]({Player.Name})
        end
    end)
end)

task.spawn(function()
    Connections[#Connections + 1] = game.Players.PlayerRemoving:Connect(function(Player)
        print("[4SQ T7]: Player \""..Player.DisplayName.."\" aka \""..Player.Name.."\" has left the server, user-id: "..Player.UserId)
    end)
end)

task.spawn(function()
    Connections[#Connections + 1] = game:GetService("UserInputService").InputBegan:Connect(function(input, istyping)
        if istyping or not Variables.KeyBinds then
            return
        end
        local text = Settings.KeyBinds[input.KeyCode.Name]
        if text then
            print("[4SQ T7 Keybind Manager]: Executing keybind \""..input.KeyCode.Name.."\" | Text: \""..text.."\".")
            if string.sub(text, 1, string.len(Settings.Prefix)) == Settings.Prefix then
                local Message = string.sub(text, string.len(Settings.Prefix) + 1)
                local Arguments = {}
                for i in string.gmatch(Message, "([^%s]+)") do
                    table.insert(Arguments, i)
                end
                if not Arguments[1] then return end
                task.spawn(function()
                    Handler:RunCommand(Arguments[1], {table.unpack(Arguments, 2)}, Message:sub(Arguments[1]:len() + 2))
                end)
            else
                Functions:Chat(text)
            end
        end
    end)
end)

task.spawn(function()
    for _, Message in ipairs(Settings.AutoCommands) do
        if type(Message) == "string" and Message ~= "" then
            local Arguments = {}
            for word in string.gmatch(Message, "([^%s]+)") do
                table.insert(Arguments, word)
            end
            if Arguments[1] then
                task.spawn(function()
                    Handler:RunCommand(Arguments[1], {table.unpack(Arguments, 2)}, Message:sub(Arguments[1]:len() + 2))
                    print('[Startup-Commands]: "'..Message..'"')
                end)
            end
        end
    end
end)

print("[4SQ T7] Command registration completed.")

-- \\ 4SQ T7 SYSTEM ONLINE //

task.spawn(function()
    local TweenService = game:GetService("TweenService")
    local CoreGui = game:GetService("CoreGui")
    local PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    local GuiParent = CoreGui
    local canUseCoreGui = pcall(function() return CoreGui.Name end)
    if not canUseCoreGui then GuiParent = PlayerGui end

    local Old = GuiParent:FindFirstChild("4SQT7_Startup")
    if Old then Old:Destroy() end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "4SQT7_Startup"
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.DisplayOrder = 9999
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = GuiParent

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.fromOffset(370, 130)
    Frame.Position = UDim2.new(1, 400, 0, 35)
    Frame.BackgroundColor3 = Color3.fromRGB(13, 15, 21)
    Frame.BackgroundTransparency = 1
    Frame.BorderSizePixel = 0
    Frame.Parent = ScreenGui

    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(35, 110, 255)
    Stroke.Thickness = 1.3
    Stroke.Transparency = 1
    Stroke.Parent = Frame

    local Accent = Instance.new("Frame")
    Accent.Size = UDim2.new(0, 4, 1, -24)
    Accent.Position = UDim2.fromOffset(0, 12)
    Accent.BackgroundColor3 = Color3.fromRGB(40, 125, 255)
    Accent.BorderSizePixel = 0
    Accent.Parent = Frame

    Instance.new("UICorner", Accent).CornerRadius = UDim.new(1, 0)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -35, 0, 30)
    Title.Position = UDim2.fromOffset(20, 13)
    Title.BackgroundTransparency = 1
    Title.Text = "<4SQ T7> SYSTEM ONLINE"
    Title.TextColor3 = Color3.fromRGB(245, 247, 255)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 19
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Frame

    local Creator = Instance.new("TextLabel")
    Creator.Size = UDim2.new(1, -35, 0, 22)
    Creator.Position = UDim2.fromOffset(21, 45)
    Creator.BackgroundTransparency = 1
    Creator.Text = "MADE BY WAKAS897"
    Creator.TextColor3 = Color3.fromRGB(115, 155, 220)
    Creator.Font = Enum.Font.GothamMedium
    Creator.TextSize = 12
    Creator.TextXAlignment = Enum.TextXAlignment.Left
    Creator.Parent = Frame

    local Status = Instance.new("TextLabel")
    Status.Size = UDim2.new(1, -35, 0, 18)
    Status.Position = UDim2.fromOffset(21, 68)
    Status.BackgroundTransparency = 1
    Status.Text = "●  ALL SYSTEMS INITIALIZED"
    Status.TextColor3 = Color3.fromRGB(75, 205, 145)
    Status.Font = Enum.Font.Gotham
    Status.TextSize = 11
    Status.TextXAlignment = Enum.TextXAlignment.Left
    Status.Parent = Frame

    -- Command list hint
    local CommandHint = Instance.new("TextLabel")
    CommandHint.Size = UDim2.new(1, -35, 0, 18)
    CommandHint.Position = UDim2.fromOffset(21, 87)
    CommandHint.BackgroundTransparency = 1
    CommandHint.Text = "— Type -wcmds for command list in console"
    CommandHint.TextColor3 = Color3.fromRGB(150, 160, 180)
    CommandHint.Font = Enum.Font.Gotham
    CommandHint.TextSize = 10
    CommandHint.TextXAlignment = Enum.TextXAlignment.Left
    CommandHint.Parent = Frame

    local BarBackground = Instance.new("Frame")
    BarBackground.Size = UDim2.new(1, -42, 0, 3)
    BarBackground.Position = UDim2.fromOffset(21, 115)
    BarBackground.BackgroundColor3 = Color3.fromRGB(35, 40, 52)
    BarBackground.BorderSizePixel = 0
    BarBackground.Parent = Frame

    Instance.new("UICorner", BarBackground).CornerRadius = UDim.new(1, 0)

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(0, 0, 1, 0)
    Bar.BackgroundColor3 = Color3.fromRGB(45, 135, 255)
    Bar.BorderSizePixel = 0
    Bar.Parent = BarBackground

    Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

    -- Initial fade setup
    for _, object in ipairs(Frame:GetDescendants()) do
        if object:IsA("TextLabel") then
            object.TextTransparency = 1
        elseif object:IsA("Frame") and object ~= BarBackground then
            object.BackgroundTransparency = 1
        end
    end

    TweenService:Create(Frame, TweenInfo.new(
        0.85,
        Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out
    ), {
        Position = UDim2.new(1, -390, 0, 35),
        BackgroundTransparency = 0
    }):Play()

    TweenService:Create(Stroke, TweenInfo.new(0.8), {
        Transparency = 0.2
    }):Play()

    for _, object in ipairs(Frame:GetDescendants()) do
        if object:IsA("TextLabel") then
            TweenService:Create(object, TweenInfo.new(0.8), {
                TextTransparency = 0
            }):Play()
        elseif object:IsA("Frame") and object ~= Frame then
            TweenService:Create(object, TweenInfo.new(0.8), {
                BackgroundTransparency = 0
            }):Play()
        end
    end

    TweenService:Create(Bar, TweenInfo.new(
        2.2,
        Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out
    ), {
        Size = UDim2.new(1, 0, 1, 0)
    }):Play()

    task.wait(4)

    local Out = TweenService:Create(Frame, TweenInfo.new(
        0.75,
        Enum.EasingStyle.Quint,
        Enum.EasingDirection.In
    ), {
        Position = UDim2.new(1, 400, 0, 35),
        BackgroundTransparency = 1
    })

    Out:Play()

    for _, object in ipairs(Frame:GetDescendants()) do
        if object:IsA("TextLabel") then
            TweenService:Create(object, TweenInfo.new(0.5), {
                TextTransparency = 1
            }):Play()
        end
    end

    Out.Completed:Wait()
    ScreenGui:Destroy()
end)
