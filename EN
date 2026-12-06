-- ===== EN_X1 第 1/5 段 · 从这里开始 =====
-- 单实例守卫：重复注入会叠出两套 UI、两套 hookmetamethod
if getgenv and getgenv().EN_X1_LOADED then
    warn("[EN_X1] 已经加载过了，先点 Interface -> Unload 再注入")
    return
end
if getgenv then
    getgenv().EN_X1_LOADED = true
    getgenv().EN_X1_STOP = nil      -- 解除上一次 Unload 留下的停止标记
end

-- Services declaration
local playersService = game:GetService("Players")
local lightingService = game:GetService("Lighting")
local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local materialService = game:GetService("MaterialService")
local workspaceService = game:GetService("Workspace")
local statsService = game:GetService("Stats")
local debrisService = game:GetService("Debris")
local textChatService = game:GetService("TextChatService")

-- Client references
local clientPlayer = playersService.LocalPlayer
local PlayerGui = clientPlayer:WaitForChild("PlayerGui", 10)

-- Load WindUI library
-- 原版直接 loadstring(...)()：网络失败会在顶层抛错，且不打印任何东西，看起来就是"点了没反应"
local okWindUI, WindUI = pcall(function()
    return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
end)
if not okWindUI or not WindUI then
    warn("[EN_X1] WindUI 加载失败：下载不到 UI 库，脚本无法继续。")
    return
end

----------------------------------------------------------------
-- 多语言：默认英文，Setting -> Interface -> Language 切换
-- 以英文原文为 key，中文为译文；切换时遍历 WindUI 的 GUI 逐条替换，
-- 不重建界面，所以开关状态、滑块位置、已开的透视都不会丢
----------------------------------------------------------------
getgenv().EN_I18N = {
    ["Setting"] = "设置",
    ["Global"] = "全局",
    ["Generator"] = "发电机",
    ["Visual"] = "视觉",
    ["Character"] = "角色",
    ["Combat"] = "战斗",
    ["Interface"] = "界面",
    ["Stamina"] = "体力",
    ["Status"] = "状态",
    ["Network"] = "网络",
    ["Hitbox"] = "判定框",
    ["Auto"] = "自动",
    ["Esp"] = "透视",
    ["UI Functions"] = "界面功能",
    ["Diagnostics"] = "诊断",
    ["Spoof Usernames"] = "伪造用户名",
    ["Set Timer Position"] = "计时器位置",
    ["Language"] = "语言",
    ["Infinite Stamina"] = "无限体力",
    ["Show Chat Logs"] = "显示聊天记录",
    ["Ghosting Mode"] = "幽灵模式",
    ["Lag Mode"] = "延迟模式",
    ["Hitbox Expander"] = "判定框扩展",
    ["Hitbox Strength"] = "判定框强度",
    ["Auto Generator"] = "自动发电机",
    ["Esp Killers"] = "杀手透视",
    ["Esp Survivors"] = "幸存者透视",
    ["Esp Generators"] = "发电机透视",
    ["Esp Items"] = "道具透视",
    ["Node Draw Speed"] = "节点绘制速度",
    ["Delay Between Lines"] = "行间延迟",
    ["Killers"] = "杀手",
    ["Survivors"] = "幸存者",
    ["Sentinels"] = "哨兵",
    ["Supports"] = "辅助",
    ["Unload (reload required)"] = "卸载（需重新注入）",
    ["Close UI (UI only)"] = "关闭界面（功能继续）",
    ["Slasher (no URL)"] = "Slasher（未配置地址）",
    ["Elliot (no URL)"] = "Elliot（未配置地址）",
    ["AutoBlock"] = "自动格挡",
    ["Enable AutoBlock (sound + anim)"] = "启用自动格挡（音效 + 动画）",
    ["Hitbox extend (block range)"] = "判定框前伸（格挡距离）",
    ["Ignore facing within"] = "近距离无视朝向",
    ["Vision angle"] = "视野角度",
    ["Cooldown (s)"] = "冷却（秒）",
    ["Trigger delay (s)"] = "触发延迟（秒）",
    ["Block through walls (less safe)"] = "隔墙也能格挡（更不安全）",
    ["Show hitbox"] = "显示判定框",
    ["Use unverified IDs (DCX batch)"] = "使用未验证的 ID（DCX 那批）",
    ["Log unmatched anim IDs (F9)"] = "记录未匹配的动画 ID（F9）",
    ["Avoid Slowness"] = "避免减速",
    ["Avoid Hallucination"] = "避免幻觉",
    ["Avoid Visual"] = "避免视觉干扰",
    ["AutoBlock\nOFF"] = "自动格挡\n关闭",
    ["AutoBlock\nON"] = "自动格挡\n开启",
    ["Middle"] = "居中",
    ["Right"] = "右侧",
}

-- 反向表：中文 -> 英文
getgenv().EN_I18N_REV = {}
for _en, _zh in pairs(getgenv().EN_I18N) do
    getgenv().EN_I18N_REV[_zh] = _en
end

-- 语言状态：默认英文；如果上次选过中文就沿用（文件由执行器提供，拿不到就忽略）
getgenv().EN_Lang = "en"
pcall(function()
    if isfile and isfile("EN_X1_lang.txt") then
        local v = readfile("EN_X1_lang.txt")
        if v == "zh" or v == "en" then getgenv().EN_Lang = v end
    end
end)

-- 取文本：英文模式下原样返回，中文模式下查表
function EN_T(key)
    if getgenv().EN_Lang == "zh" then
        local m = getgenv().EN_I18N
        local v = m and m[key]
        if v then return v end
    end
    return key
end

getgenv().EN_UIRoots = {}

-- 切换语言：只替换自己这套 UI 里的文本，不碰游戏界面
function EN_ApplyLang(lang)
    lang = (lang == "zh") and "zh" or "en"
    getgenv().EN_Lang = lang
    local map = (lang == "zh") and getgenv().EN_I18N or getgenv().EN_I18N_REV
    for _, root in ipairs(getgenv().EN_UIRoots) do
        if root and root.Parent then
            pcall(function()
                for _, d in ipairs(root:GetDescendants()) do
                    if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                        local nv = map[d.Text]
                        if nv then d.Text = nv end
                    end
                end
            end)
        end
    end
    if getgenv().EN_RefreshFloat then pcall(getgenv().EN_RefreshFloat) end
    pcall(function()
        if writefile then writefile("EN_X1_lang.txt", lang) end
    end)
end

-- 记录创建前的 GUI 列表，稍后用来认出 WindUI 自己的那层容器
local enGuiBefore = {}
do
    local function snap(p)
        if not p then return end
        local ok, kids = pcall(function() return p:GetChildren() end)
        if not ok then return end
        for _, c in ipairs(kids) do enGuiBefore[c] = true end
    end
    snap(PlayerGui)
    pcall(function() if gethui then snap(gethui()) end end)
    pcall(function() snap(game:GetService("CoreGui")) end)
end

-- Create main window
local Window = WindUI:CreateWindow({
    Title = "EN_X1",
    Icon = "sparkles",
    Author = "By GlovDev",
    Folder = "EN_X1",
    Size = UDim2.fromOffset(350, 300),
    Transparent = false,
    Theme = "Dark",
    Resizable = false,
    SideBarWidth = 150,
    HideSearchBar = true,
    ScrollBarEnabled = false,
})

-- 收集 WindUI 新建的容器，语言切换只动这里面的文本。
-- 写成全局函数是因为有的执行器 WindUI 会延迟一帧才挂 GUI，需要补收一次
function EN_CollectRoots()
    local have = {}
    for _, r in ipairs(getgenv().EN_UIRoots) do have[r] = true end
    local function grab(p)
        if not p then return end
        local ok, kids = pcall(function() return p:GetChildren() end)
        if not ok then return end
        for _, c in ipairs(kids) do
            if not enGuiBefore[c] and not have[c] and (c:IsA("ScreenGui") or c:IsA("Folder")) then
                have[c] = true
                table.insert(getgenv().EN_UIRoots, c)
            end
        end
    end
    grab(PlayerGui)
    pcall(function() if gethui then grab(gethui()) end end)
    pcall(function() grab(game:GetService("CoreGui")) end)
    if #getgenv().EN_UIRoots == 0 then
        for _, c in ipairs(PlayerGui:GetChildren()) do
            if c:IsA("ScreenGui") and tostring(c.Name):lower():find("wind") then
                have[c] = true
                table.insert(getgenv().EN_UIRoots, c)
            end
        end
    end
end
EN_CollectRoots()
task.delay(1.5, function() pcall(EN_CollectRoots) end)
task.delay(4, function() pcall(EN_CollectRoots) end)

-- Window toggle key
Window:SetToggleKey(Enum.KeyCode.L)

-- Window text font
WindUI:SetFont("rbxasset://fonts/families/AccanthisADFStd.json")

-- Mobile open button configuration
Window:EditOpenButton({
    Title = "EN_X1",
    Icon = "sparkles",
    CornerRadius = UDim.new(0,16),
    StrokeThickness = 0,
    Color = ColorSequence.new(
        Color3.fromHex("000000"), 
        Color3.fromHex("000000")
    ),
    OnlyMobile = true,
    Enabled = true,
    Draggable = true,
})

----------------------------------------------------------------
-- Setting Tab
----------------------------------------------------------------
local SettingTab = Window:Tab({
    Title = EN_T("Setting"),
    Icon = "settings",
})

----------------------------------------------------------------
-- Interface Section
----------------------------------------------------------------
local InterfaceSection = SettingTab:Section({
    Title = EN_T("Interface"),
    Opened = true,
})
-- 语言开关（默认英文）。改完立刻整界面替换，不用重载
InterfaceSection:Dropdown({
    Title = EN_T("Language"),
    Values = {"English", "中文"},
    Value = (getgenv().EN_Lang == "zh") and "中文" or "English",
    Callback = function(v)
        EN_ApplyLang(v == "中文" and "zh" or "en")
    end,
})

-- Spoof Usernames - Variables
local settingSpoofUsernamesActive = false
local settingSpoofName = "SpoofedByGlovSaken"
local settingOriginalTexts = {}        -- Stores original username text
local settingSpoofConnections = {}     -- Stores all active connections

-- Apply spoof to a single username label
local function settingSpoofUsernameLabel(label)
    if not (label:IsA("TextLabel") or label:IsA("TextButton")) then return end
    if label.Name ~= "Username" then return end

    if not settingOriginalTexts[label] then
        settingOriginalTexts[label] = label.Text
    end

    if settingSpoofUsernamesActive then
        label.Text = settingSpoofName
    end
end

-- Restore all original usernames
local function settingRestoreAllUsernames()
    for label, original in pairs(settingOriginalTexts) do
        if label and label.Parent then
            label.Text = original
        end
    end
    settingOriginalTexts = {}
end

-- Scan both MainUI and TemporaryUI for existing username labels
local function settingScanPlayerUI()
    local playerGui = playersService.LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then return end

    local targets = {}
    local mainUI = playerGui:FindFirstChild("MainUI")
    local tempUI = playerGui:FindFirstChild("TemporaryUI")

    if mainUI then table.insert(targets, mainUI) end
    if tempUI then table.insert(targets, tempUI) end

    task.defer(function()
        for _, ui in ipairs(targets) do
            for _, obj in ipairs(ui:GetDescendants()) do
                if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Name == "Username" then
                    settingSpoofUsernameLabel(obj)
                end
            end
        end
    end)
end

-- Start username spoofing system (connections + initial scan)
local function settingStartSpoofing()
    for _, conn in ipairs(settingSpoofConnections) do
        if conn.Connected then conn:Disconnect() end
    end
    settingSpoofConnections = {}

    local playerGui = playersService.LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then return end

    settingScanPlayerUI()

    local function watchUI(ui)
        if not ui then return end
        local conn = ui.DescendantAdded:Connect(function(obj)
            if settingSpoofUsernamesActive and (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Name == "Username" then
                task.defer(settingSpoofUsernameLabel, obj)
            end
        end)
        table.insert(settingSpoofConnections, conn)
    end

    watchUI(playerGui:FindFirstChild("MainUI"))
    watchUI(playerGui:FindFirstChild("TemporaryUI"))

    local uiAppearConn = playerGui.ChildAdded:Connect(function(child)
        if child.Name == "MainUI" or child.Name == "TemporaryUI" then
            if settingSpoofUsernamesActive then
                task.delay(0.1, settingScanPlayerUI)
                watchUI(child)
            end
        end
    end)
    table.insert(settingSpoofConnections, uiAppearConn)
end

-- Stop spoofing and restore original names
local function settingStopSpoofing()
    for _, conn in ipairs(settingSpoofConnections) do
        if conn.Connected then conn:Disconnect() end
    end
    settingSpoofConnections = {}
    settingRestoreAllUsernames()
end

InterfaceSection:Toggle({
    Title = EN_T("Spoof Usernames"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        settingSpoofUsernamesActive = state
        if state then
            settingStartSpoofing()
        else
            settingStopSpoofing()
        end
    end
})

-- Keep chat always visible
local settingShowLogsChatEnabled = false
local settingShowLogsChatConnection = nil

local function settingKeepChatVisible()
    if not settingShowLogsChatEnabled then return end
    local chatWindow = textChatService:FindFirstChild("ChatWindowConfiguration")
    local chatInput = textChatService:FindFirstChild("ChatInputBarConfiguration")
    if chatWindow and not chatWindow.Enabled then chatWindow.Enabled = true end
    if chatInput and not chatInput.Enabled then chatInput.Enabled = true end
end

InterfaceSection:Toggle({
    Title = EN_T("Show Chat Logs"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        settingShowLogsChatEnabled = state
        if settingShowLogsChatConnection then
            settingShowLogsChatConnection:Disconnect()
            settingShowLogsChatConnection = nil
        end
        if state then
            settingKeepChatVisible()
            settingShowLogsChatConnection = runService.Heartbeat:Connect(settingKeepChatVisible)
            local chatWindow = textChatService:FindFirstChild("ChatWindowConfiguration")
            local chatInput = textChatService:FindFirstChild("ChatInputBarConfiguration")
            if chatWindow then chatWindow:GetPropertyChangedSignal("Enabled"):Connect(settingKeepChatVisible) end
            if chatInput then chatInput:GetPropertyChangedSignal("Enabled"):Connect(settingKeepChatVisible) end
        end
    end
})

-- Round timer position controller
local settingTimerPosition = "Middle"

local function settingApplyTimerPosition()
    local roundTimer = playersService.LocalPlayer.PlayerGui:FindFirstChild("RoundTimer")
    local main = roundTimer and roundTimer:FindFirstChild("Main")
    if main then
        local xPos = settingTimerPosition == "Middle" and 0.5 or 0.9
        main.Position = UDim2.new(xPos, 0, main.Position.Y.Scale, main.Position.Y.Offset)
    end
end

settingApplyTimerPosition()

InterfaceSection:Dropdown({
    Title = EN_T("Set Timer Position"),
    Values = {"Middle", "Right"},
    Value = "Middle",
    Callback = function(value)
        settingTimerPosition = value
        settingApplyTimerPosition()
    end
})

-- Respawn handler for interface settings
playersService.LocalPlayer.CharacterAdded:Connect(function()
    task.delay(1, function()
        if settingSpoofUsernamesActive then
            settingStartSpoofing()
        end
        settingApplyTimerPosition()
    end)
end)

----------------------------------------------------------------
-- Global Tab
----------------------------------------------------------------
local GlobalTab = Window:Tab({
    Title = EN_T("Global"),
    Icon = "globe",
    Locked = false,
})

----------------------------------------------------------------
-- Stamina Section
----------------------------------------------------------------
local StaminaSection = GlobalTab:Section({
    Title = EN_T("Stamina"),
    Opened = true,
})

-- Infinite Stamina - Variables
local clientInfiniteStamina = false
local clientOriginalMinStamina = nil

-- Get reference to the Sprinting module
local function clientGetStaminaModule()
    local success, module = pcall(function()
        return require(replicatedStorage.Systems.Character.Game.Sprinting)
    end)
    return success and module or nil
end

-- Save the original MinStamina value
-- 只在第一次记录：原来每次 CharacterAdded 都会重存一遍，
-- 此时 MinStamina 已经是 -1000，于是"原值"变成 -1000，关掉时还原等于没还原
local function clientSaveOriginal()
    if clientOriginalMinStamina ~= nil then return end
    local stamina = clientGetStaminaModule()
    if not stamina then return end
    clientOriginalMinStamina = stamina.MinStamina or 0
end

-- Apply infinite stamina by setting MinStamina to -1000
local function clientApplyInfinite()
    local stamina = clientGetStaminaModule()
    if not stamina then return end
    stamina.MinStamina = -1000
end

-- Restore original MinStamina value
local function clientRestoreOriginal()
    if clientOriginalMinStamina == nil then return end
    local stamina = clientGetStaminaModule()
    if stamina then
        stamina.MinStamina = clientOriginalMinStamina
    end
    -- 还原后清空，下次开启重新记录当时的值（否则第二次开启存的是 -1000）
    clientOriginalMinStamina = nil
end

StaminaSection:Toggle({
    Title = EN_T("Infinite Stamina"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        clientInfiniteStamina = state
        if state then
            clientSaveOriginal()
            clientApplyInfinite()
        else
            clientRestoreOriginal()
        end
    end
})

-- Reapply infinite stamina after character respawn
playersService.LocalPlayer.CharacterAdded:Connect(function()
    task.delay(1, function()
        if clientInfiniteStamina then
            clientSaveOriginal()
            clientApplyInfinite()
        end
    end)
end)

-- Initial character check on script load
if playersService.LocalPlayer.Character then
    task.delay(1, function()
        if clientInfiniteStamina then
            clientSaveOriginal()
            clientApplyInfinite()
        end
    end)
end

----------------------------------------------------------------
-- Status Section
----------------------------------------------------------------
local StatusSection = GlobalTab:Section({
    Title = EN_T("Status"),
    Opened = true,
})

-- Status groups to block (only selected ones)
local avoidStatusGroups = {
    Slowness = {
        active = false,
        paths = { "Modules.StatusEffects.Slowness" }
    },
    Hallucination = {
        active = false,
        paths = { "Modules.StatusEffects.KillerExclusive.Hallucination" }
    },
    Visual = {
        active = false,
        paths = {
            "Modules.StatusEffects.Blindness",
            "Modules.StatusEffects.KillerExclusive.Glitched",
            "Modules.StatusEffects.SurvivorExclusive.Subspaced"
        }
    }
}

-- Cache for original module scripts
-- ===== EN_X1 第 2/5 段 · 接上一段末尾 =====
local avoidOriginalModules = {}

-- Get a descendant using dot-separated path
local function avoidGetDescendantFromPath(parent, path)
    if not parent or not path or path == "" then return nil end
    local current = parent
    for segment in string.gmatch(path, "[^%.]+") do
        current = current:FindFirstChild(segment)
        if not current then return nil end
    end
    return current
end

-- Save original module and its source code
local function avoidSaveOriginal(path)
    if avoidOriginalModules[path] then return end
    local module = avoidGetDescendantFromPath(replicatedStorage, path)
    if module and module:IsA("ModuleScript") then
        avoidOriginalModules[path] = {
            clone = module:Clone(),
            source = module.Source,
        }
    end
end

-- 原写法 path:match("^(.-%.?[^%.]+)$") 会把整条路径当成父级，
-- 恢复时等于把模块挂回它自己下面，等于没恢复。
local function avoidParentPath(path)
    return path:match("^(.*)%.[^.]+$")
end

-- Restore destroyed module with original source
local function avoidRestoreModule(path)
    local data = avoidOriginalModules[path]
    if not data then return end
    local current = avoidGetDescendantFromPath(replicatedStorage, path)
    if current then pcall(function() current:Destroy() end) end
    local parent = avoidGetDescendantFromPath(replicatedStorage, avoidParentPath(path))
    if not parent then return end
    -- 每次都用副本，原 data.clone 保留为模板，反复开关不会因为已挂载而失败
    local restored = data.clone and data.clone:Clone()
    if not restored then return end
    pcall(function() restored.Source = data.source end)
    restored.Parent = parent
end

-- Destroy module to block status effect
local function avoidDestroyModule(path)
    avoidSaveOriginal(path)
    local module = avoidGetDescendantFromPath(replicatedStorage, path)
    if module then pcall(function() module:Destroy() end) end
end

-- 后台循环：每 0.8 秒重新删一次（模块可能被服务端重新下发）
-- 注意：这个循环必须先于 avoidSetGroup 定义，否则 upvalue 取到 nil，一点按钮就崩
local avoidStatusLoop = nil

local function avoidStartStatusLoop()
    if avoidStatusLoop then return end
    avoidStatusLoop = task.spawn(function()
        while true do
            local anyActive = false
            for _, group in pairs(avoidStatusGroups) do
                if group.active then
                    anyActive = true
                    for _, path in ipairs(group.paths) do
                        local module = avoidGetDescendantFromPath(replicatedStorage, path)
                        if module then pcall(function() module:Destroy() end) end
                    end
                end
            end
            if not anyActive then break end
            task.wait(0.8)
        end
        avoidStatusLoop = nil
    end)
end

local function avoidStopStatusLoop()
    if avoidStatusLoop then
        task.cancel(avoidStatusLoop)
        avoidStatusLoop = nil
    end
end

-- 显式设置状态（原版是 Button + 取反，界面上看不出到底开没开）
local function avoidSetGroup(groupName, on)
    local group = avoidStatusGroups[groupName]
    if not group then return end
    group.active = on and true or false
    for _, path in ipairs(group.paths) do
        if group.active then
            avoidDestroyModule(path)
        else
            avoidRestoreModule(path)
        end
    end
    local anyActive = false
    for _, g in pairs(avoidStatusGroups) do
        if g.active then anyActive = true break end
    end
    if anyActive then avoidStartStatusLoop() else avoidStopStatusLoop() end
end

-- 说明：ModuleScript 一旦被 require 过就会进缓存，客户端删掉再恢复源码未必能重新加载。
-- 这些开关对"还没被 require 的模块"有效，属于尽力而为，不要当成必定的免控。
StatusSection:Toggle({
    Title = EN_T("Avoid Slowness"),
    Type = "Checkbox",
    Default = false,
    Callback = function(v) avoidSetGroup("Slowness", v) end,
})

StatusSection:Toggle({
    Title = EN_T("Avoid Hallucination"),
    Type = "Checkbox",
    Default = false,
    Callback = function(v) avoidSetGroup("Hallucination", v) end,
})

StatusSection:Toggle({
    Title = EN_T("Avoid Visual"),
    Type = "Checkbox",
    Default = false,
    Callback = function(v) avoidSetGroup("Visual", v) end,
})

-- 重生时按当前开关重新执行；原版在这里把 active 清零、缓存清空，
-- 结果模块已经被删了却再也恢复不回来
playersService.LocalPlayer.CharacterAdded:Connect(function()
    for _, group in pairs(avoidStatusGroups) do
        if group.active then
            for _, path in ipairs(group.paths) do avoidDestroyModule(path) end
        end
    end
end)

----------------------------------------------------------------
-- Network Section
----------------------------------------------------------------
local NetworkSection = GlobalTab:Section({
    Title = EN_T("Network"),
    Opened = true,
})

-- Ghosting & Lag Mode - Variables
local inviGhostingActive = false
local inviLagModeActive = false
local inviBlockNetworkUpdates = false
local inviLagLoopRunning = false

-- Activate full ghosting (block all position updates)
local function inviActivateGhosting()
    inviBlockNetworkUpdates = true
end

-- Deactivate ghosting (allow updates again)
local function inviDeactivateGhosting()
    inviBlockNetworkUpdates = inviLagModeActive
end

-- Start alternating lag mode (2s ghost, 2s sync)
local function inviActivateLagMode()
    if inviLagLoopRunning then return end
    inviLagLoopRunning = true
    task.spawn(function()
        while inviLagModeActive do
            inviBlockNetworkUpdates = true
            task.wait(2)
            if not inviLagModeActive then break end
            inviBlockNetworkUpdates = false
            task.wait(2)
        end
        inviLagLoopRunning = false
    end)
end

-- Stop lag mode
local function inviDeactivateLagMode()
    inviLagLoopRunning = false
    inviBlockNetworkUpdates = inviGhostingActive
end

-- Reset network states on respawn
playersService.LocalPlayer.CharacterAdded:Connect(function()
    inviGhostingActive = false
    inviLagModeActive = false
    inviBlockNetworkUpdates = false
    inviLagLoopRunning = false
end)

-- Hook UnreliableRemoteEvent to block "UpdCF" packets
local function inviSetupNetworkHook()
    local modules = replicatedStorage:FindFirstChild("Modules")
    if not modules then return end
    local network = modules:FindFirstChild("Network")
    if not network then return end
    local unreliableRemote = network:FindFirstChild("UnreliableRemoteEvent")
    if not unreliableRemote then return end

    -- 部分执行器没有 hookmetamethod，或已经装了别的钩子；不 pcall 的话
    -- 这里一抛错就会打断后面的初始化（整个脚本看起来像没加载）
    local ok = pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            if getnamecallmethod() == "FireServer" and self == unreliableRemote then
                local args = {...}
                if #args > 0 and args[1] == "UpdCF" and inviBlockNetworkUpdates then
                    return -- 拦掉位置同步包
                end
            end
            return old(self, ...)
        end)
        getgenv()._QG_OLD_NAMECALL = old   -- 卸载时用它还原
    end)
    if not ok then
        warn("[QE] 网络钩子安装失败，Ghosting / Lag Mode 不可用（其余功能不受影响）")
    end
end

-- Initialize network hook at startup
task.spawn(inviSetupNetworkHook)

NetworkSection:Toggle({
    Title = EN_T("Ghosting Mode"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        inviGhostingActive = state
        if state then
            inviActivateGhosting()
        else
            inviDeactivateGhosting()
        end
    end
})

NetworkSection:Toggle({
    Title = EN_T("Lag Mode"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        inviLagModeActive = state
        if state then
            inviActivateLagMode()
        else
            inviDeactivateLagMode()
        end
    end
})

----------------------------------------------------------------
-- Hitbox Section
----------------------------------------------------------------
local HitboxSection = GlobalTab:Section({
    Title = EN_T("Hitbox"),
    Opened = true,
})

-- Hitbox Expander - Variables
local hitboxActive = false
local hitboxStrength = 50
local hitboxLoop = nil
local hitboxBusy = false      -- 一次冲撞还没结束时忽略新的触发，避免速度叠加
-- 原版在顶层 WaitForChild 三连，任何一层缺失都会永久阻塞，整个界面建不出来。
-- 改成不阻塞的查找，拿不到就先留空，开启功能时再重试。
local function hitboxFindRemote()
    local mods = replicatedStorage:FindFirstChild("Modules")
    local net = mods and mods:FindFirstChild("Network")
    if not net then return nil end
    local re = net:FindFirstChild("RemoteEvent")
    if re then return re end
    local deep = net:FindFirstChild("Network")
    return deep and deep:FindFirstChild("RemoteEvent")
end
local hitboxRemote = hitboxFindRemote()

-- Valid ability names that trigger hitbox expansion
local hitboxValidAbilities = {
    ["Slash"] = true,
    ["Dagger"] = true,
    ["Charge"] = true,
    ["Punch"] = true,
    ["PlasmaBeam"] = true,
    ["Shoot"] = true,
    ["Behead"] = true,
    ["GashingWound"] = true,
    ["CorruptNature"] = true,
    ["Stab"] = true,
    ["VoidRush"] = true,
    ["Nova"] = true,
    ["MassInfection"] = true,
    ["Entanglement"] = true
}

-- Apply velocity boost forward during ability use
-- 原版：每帧把"当前速度"再加一次，1.5 秒累积下来速度会滚雪球，人直接飞出去。
-- 改法：以触发瞬间的水平速度为基准，每帧覆盖成"基准 + 固定前冲"，只持续 0.35 秒。
local function hitboxExtend(distance)
    if hitboxBusy then return end
    local char = playersService.LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    hitboxBusy = true

    local baseVel = hrp.AssemblyLinearVelocity
    local look = hrp.CFrame.LookVector
    local push = math.clamp(distance, 0, 100)
    local deadline = os.clock() + 0.35

    while os.clock() < deadline do
        if not hrp.Parent then break end
        local v = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(baseVel.X, v.Y, baseVel.Z) + look * push
        runService.RenderStepped:Wait()
    end

    if hrp.Parent then
        local v = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(baseVel.X, v.Y, baseVel.Z)
    end
    hitboxBusy = false
end

-- Start listening for UseActorAbility events
local function hitboxStart()
    if hitboxLoop then return end
    if not hitboxRemote then hitboxRemote = hitboxFindRemote() end
    if not hitboxRemote then return end
    hitboxLoop = hitboxRemote.OnClientEvent:Connect(function(action, data)
        if not hitboxActive then return end
        if action ~= "UseActorAbility" then return end
        if typeof(data) ~= "table" or not data[1] then return end

        local rawName = data[1]
        local abilityName

        if typeof(rawName) == "buffer" then
            abilityName = buffer.tostring(rawName):gsub("\"", "")
        else
            abilityName = tostring(rawName):gsub("\"", "")
        end

        if hitboxValidAbilities[abilityName] then
            task.spawn(function()
                pcall(hitboxExtend, hitboxStrength)
            end)
        end
    end)
end

-- Stop hitbox listener
local function hitboxStop()
    if hitboxLoop then
        hitboxLoop:Disconnect()
        hitboxLoop = nil
    end
end

HitboxSection:Toggle({
    Title = EN_T("Hitbox Expander"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        hitboxActive = state
        if state then
            hitboxStart()
        else
            hitboxStop()
        end
    end
})

HitboxSection:Slider({
    Title = EN_T("Hitbox Strength"),
    Step = 1,
    Value = { Min = 10, Max = 100, Default = 50 },
    Callback = function(value)
        hitboxStrength = value
    end
})

-- Reconnect hitbox on respawn
playersService.LocalPlayer.CharacterAdded:Connect(function()
    task.delay(1, function()
        if hitboxActive then
            hitboxStop()
            hitboxStart()
        end
    end)
end)

----------------------------------------------------------------
-- Generator Tab
----------------------------------------------------------------
local GeneratorTab = Window:Tab({
    Title = EN_T("Generator"),
    Icon = "circuit-board",
    Locked = false,
})

----------------------------------------------------------------
-- Auto Section
----------------------------------------------------------------
local AutoSection = GeneratorTab:Section({
    Title = EN_T("Auto"),
    Opened = true,
})

-- Flow Solver Variables
local genFlowSolverEnabled = false
local genFlowNodeDelay = 0.04
local genFlowLineDelay = 0.60

-- Refresh PuzzleUI reference
-- 原版 genPuzzleUI 没有 local 声明，直接写成了全局变量，而且全文件从未读取过
local genPuzzleUI = nil
local function genRefreshPuzzleUI()
    genPuzzleUI = playersService.LocalPlayer.PlayerGui:FindFirstChild("PuzzleUI")
end

-- Direction helper for flow connections
local function genGetDirection(currRow, currCol, otherRow, otherCol)
    if otherRow < currRow then return "up" end
    if otherRow > currRow then return "down" end
    if otherCol < currCol then return "left" end
    if otherCol > currCol then return "right" end
end

-- Calculate connections for a node
local function genGetConnections(prev, curr, nextNode)
    local connections = {}
    if prev and curr then
        local dir = genGetDirection(curr.row, curr.col, prev.row, prev.col)
        if dir == "up" then dir = "down"
        elseif dir == "down" then dir = "up"
        elseif dir == "left" then dir = "right"
        elseif dir == "right" then dir = "left" end
        if dir then connections[dir] = true end
    end
    if nextNode and curr then
        local dir = genGetDirection(curr.row, curr.col, nextNode.row, nextNode.col)
        if dir then connections[dir] = true end
    end
    return connections
end

-- Check if two nodes are adjacent
local function genIsNeighbour(r1, c1, r2, c2)
    if r2 == r1 - 1 and c2 == c1 then return "up" end
    if r2 == r1 + 1 and c2 == c1 then return "down" end
    if r2 == r1 and c2 == c1 - 1 then return "left" end
    if r2 == r1 and c2 == c1 + 1 then return "right" end
    return false
end

-- Create unique key for node coordinates
local function genCoordKey(node) return node.row .. "-" .. node.col end

-- Order path starting from an endpoint
local function genOrderPath(path, endpoints)
    if not path or #path == 0 then return path end

    local startNode
    for _, ep in endpoints or {} do
        for _, n in path do
            if n.row == ep.row and n.col == ep.col then
                startNode = { row = ep.row, col = ep.col }
                break
            end
        end
        if startNode then break end
    end

    if not startNode then
        local inPath = {}
        for _, n in path do inPath[genCoordKey(n)] = n end
        for _, n in path do
            local neighbors = 0
            for _, dr, dc in { {-1,0}, {1,0}, {0,-1}, {0,1} } do
                local key = (n.row + dr) .. "-" .. (n.col + dc)
                if inPath[key] then neighbors += 1 end
            end
            if neighbors == 1 then
                startNode = { row = n.row, col = n.col }
                break
            end
        end
    end

    if not startNode then startNode = { row = path[1].row, col = path[1].col } end

    local remaining = {}
    for _, n in path do remaining[genCoordKey(n)] = { row = n.row, col = n.col } end

    local ordered = {}
    local current = startNode
    table.insert(ordered, { row = current.row, col = current.col })
    remaining[genCoordKey(current)] = nil

    while next(remaining) do
        local found = false
        for key, node in pairs(remaining) do
            if genIsNeighbour(current.row, current.col, node.row, node.col) then
                table.insert(ordered, { row = node.row, col = node.col })
                remaining[key] = nil
                current = node
                found = true
                break
            end
        end
        if not found then break end
    end
    return ordered
end

-- Draw the complete solution node by node
local function genDrawSolution(puzzle)
    if not puzzle or not puzzle.Solution then return end

    local indices = {}
    for i = 1, #puzzle.Solution do table.insert(indices, i) end
    for i = #indices, 2, -1 do
        local j = math.random(1, i)
        indices[i], indices[j] = indices[j], indices[i]
    end

    for _, colorIndex in indices do
        local path = puzzle.Solution[colorIndex]
        local endpoints = puzzle.targetPairs[colorIndex]
        local ordered = genOrderPath(path, endpoints)

        puzzle.paths[colorIndex] = {}
        for i, node in ipairs(ordered) do
            table.insert(puzzle.paths[colorIndex], { row = node.row, col = node.col })
            local prev = ordered[i-1]
            local nextNode = ordered[i+1]
            local conn = genGetConnections(prev, node, nextNode)
            puzzle.gridConnections = puzzle.gridConnections or {}
            puzzle.gridConnections[genCoordKey(node)] = conn
            puzzle:updateGui()
            task.wait(genFlowNodeDelay)
        end

        task.wait(genFlowLineDelay)
        puzzle:checkForWin()
    end
end

-- Hook FlowGame module to auto-solve when puzzle opens
local genFlowModule = replicatedStorage:FindFirstChild("Modules")
    and replicatedStorage.Modules:FindFirstChild("Misc")
    and replicatedStorage.Modules.Misc:FindFirstChild("FlowGameManager")
    and replicatedStorage.Modules.Misc.FlowGameManager:FindFirstChild("FlowGame")
-- ===== EN_X1 第 3/5 段 · 接上一段末尾 =====
if genFlowModule then
    local FlowGame = require(genFlowModule)
    local oldNew = FlowGame.new
    FlowGame.new = function(...)
        local puzzle = oldNew(...)
        if genFlowSolverEnabled then
            task.spawn(function()
                task.wait(0.3)
                genDrawSolution(puzzle)
            end)
        end
        return puzzle
    end
end

-- UI CONTROLS
AutoSection:Toggle({
    Title = EN_T("Auto Generator"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        genFlowSolverEnabled = state
    end
})

AutoSection:Slider({
    Title = EN_T("Node Draw Speed"),
    Step = 0.02,
    Value = { Min = 0.01, Max = 0.50, Default = 0.04 },
    Callback = function(value)
        genFlowNodeDelay = value
    end
})

AutoSection:Slider({
    Title = EN_T("Delay Between Lines"),
    Step = 0.10,
    Value = { Min = 0.00, Max = 1.00, Default = 0.40 },
    Callback = function(value)
        genFlowLineDelay = value
    end
})

-- Monitor PuzzleUI appearance
playersService.LocalPlayer.PlayerGui.ChildAdded:Connect(function(child)
    if child.Name == "PuzzleUI" then
        genRefreshPuzzleUI()
    end
end)

playersService.LocalPlayer.PlayerGui.ChildRemoved:Connect(function(child)
    if child.Name == "PuzzleUI" then genPuzzleUI = nil end
end)

genRefreshPuzzleUI()

----------------------------------------------------------------
-- Visual Tab
----------------------------------------------------------------
local VisualTab = Window:Tab({
    Title = EN_T("Visual"),
    Icon = "eye"
})

----------------------------------------------------------------
-- Esp Section
----------------------------------------------------------------
local EspSection = VisualTab:Section({
    Title = EN_T("Esp"),
    Opened = true,
})

-- ESP States
local espKillersEnabled = false
local espSurvivorsEnabled = false
local espGeneratorsEnabled = false
local espItemsEnabled = false

-- Folder references
local killersFolder = nil
local survivorsFolder = nil
local currentMapFolder = nil

-- Connections storage
local playerConnections = {}
local mapConnections = {}
local healthConnections = {}
local progressConnections = {}

-- Get current Ingame Map folder safely
local function getCurrentMapFolder()
    local map = workspaceService:FindFirstChild("Map")
    if not map then return nil end
    local ingame = map:FindFirstChild("Ingame")
    if not ingame then return nil end
    return ingame:FindFirstChild("Map")
end

-- Add ESP to any object (player or map object)
local function addESP(obj, espName, color, isPlayer)
    if not obj or obj:FindFirstChild(espName) then return end
    local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
    if not root then return end

    pcall(function()
        -- Highlight with filled color (transparency 0.2)
        local highlight = Instance.new("Highlight")
        highlight.Name = espName
        highlight.FillColor = color
        highlight.FillTransparency = 0.8
        highlight.OutlineColor = color
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Adornee = obj
        highlight.Parent = obj

        -- Billboard label
        local billboard = Instance.new("BillboardGui")
        billboard.Name = espName .. "_Label"
        billboard.Adornee = root
        billboard.Size = UDim2.new(0, 100, 0, 20)
        -- Generators text moved higher for better visibility
        billboard.StudsOffset = Vector3.new(0, isPlayer and 3.5 or 3.8, 0)
        billboard.AlwaysOnTop = true
        billboard.MaxDistance = 1000
        billboard.Parent = obj

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = color
        label.TextStrokeTransparency = 0.5
        label.TextStrokeColor3 = Color3.new(0, 0, 0)
        label.TextSize = 15
        label.FontFace = Font.new("rbxasset://fonts/families/AccanthisADFStd.json")
        label.Parent = billboard

        -- Player health
        if isPlayer then
            local humanoid = obj:FindFirstChildOfClass("Humanoid")
            if humanoid then
                label.Text = obj.Name .. " (100%)"
                local conn = humanoid.HealthChanged:Connect(function()
                    if label.Parent then
                        label.Text = obj.Name .. " (" .. math.floor((humanoid.Health / humanoid.MaxHealth) * 100) .. "%)"
                    end
                end)
                healthConnections[obj] = conn
            else
                label.Text = obj.Name
            end
        else
            -- Generator progress or item name
            local progress = obj:FindFirstChild("Progress")
            if progress and progress:IsA("NumberValue") then
                label.Text = math.floor(progress.Value) .. "%"
                local conn = progress.Changed:Connect(function()
                    if label.Parent then
                        label.Text = math.floor(progress.Value) .. "%"
                    end
                end)
                progressConnections[obj] = conn
            else
                label.Text = obj.Name
            end
        end
    end)
end

-- Remove ESP from object
local function removeESP(obj, espName)
    if not obj then return end
    pcall(function()
        if obj:FindFirstChild(espName) then obj[espName]:Destroy() end
        if obj:FindFirstChild(espName .. "_Label") then obj[espName .. "_Label"]:Destroy() end
        if healthConnections[obj] then
            healthConnections[obj]:Disconnect()
            healthConnections[obj] = nil
        end
        if progressConnections[obj] then
            progressConnections[obj]:Disconnect()
            progressConnections[obj] = nil
        end
    end)
end

-- Apply ESP to all killers currently in folder
local function applyKillersESP()
    if not killersFolder then return end
    for _, killer in ipairs(killersFolder:GetChildren()) do
        if killer:IsA("Model") then
            addESP(killer, "Visual_ESP_Killer", Color3.fromRGB(255, 0, 0), true)
        end
    end
end

-- Apply ESP to all survivors currently in folder
local function applySurvivorsESP()
    if not survivorsFolder then return end
    for _, survivor in ipairs(survivorsFolder:GetChildren()) do
        if survivor:IsA("Model") then
            addESP(survivor, "Visual_ESP_Survivor", Color3.fromRGB(255, 255, 0), true)
        end
    end
end

-- Apply ESP to all generators in current map → NARANJA
local function applyGeneratorsESP()
    local map = getCurrentMapFolder()
    if not map then return end
    for _, obj in ipairs(map:GetChildren()) do
        if obj.Name == "Generator" then
            addESP(obj, "Visual_ESP_Generator", Color3.fromRGB(255, 165, 0), false) -- Orange
        end
    end
end

-- Apply ESP to all items in current map → BLANCO
local function applyItemsESP()
    local map = getCurrentMapFolder()
    if not map then return end
    for _, obj in ipairs(map:GetChildren()) do
        if obj.Name == "BloxyCola" or obj.Name == "Medkit" then
            addESP(obj, "Visual_ESP_Item", Color3.fromRGB(255, 255, 255), false) -- White
        end
    end
end

-- Clear all map-based ESP (called when map is destroyed)
local function clearMapESP()
    local oldMap = currentMapFolder
    if not oldMap then return end
    for _, obj in ipairs(oldMap:GetChildren()) do
        if obj.Name == "Generator" then
            removeESP(obj, "Visual_ESP_Generator")
        elseif obj.Name == "BloxyCola" or obj.Name == "Medkit" then
            removeESP(obj, "Visual_ESP_Item")
        end
    end
end

-- Setup player folder connections (Killers & Survivors)
local function setupPlayerConnections()
    for _, conn in pairs(playerConnections) do
        if conn.Connected then conn:Disconnect() end
    end
    playerConnections = {}

    if killersFolder then
        table.insert(playerConnections, killersFolder.ChildAdded:Connect(function(child)
            task.wait(0.2)
            if espKillersEnabled then
                addESP(child, "Visual_ESP_Killer", Color3.fromRGB(255, 0, 0), true)
            end
        end))
        table.insert(playerConnections, killersFolder.ChildRemoved:Connect(function(child)
            removeESP(child, "Visual_ESP_Killer")
        end))
    end

    if survivorsFolder then
        table.insert(playerConnections, survivorsFolder.ChildAdded:Connect(function(child)
            task.wait(0.2)
            if espSurvivorsEnabled then
                addESP(child, "Visual_ESP_Survivor", Color3.fromRGB(255, 255, 0), true)
            end
        end))
        table.insert(playerConnections, survivorsFolder.ChildRemoved:Connect(function(child)
            removeESP(child, "Visual_ESP_Survivor")
        end))
    end
end

-- Setup map folder watcher
local function setupMapWatcher()
    for _, conn in pairs(mapConnections) do
        if conn.Connected then conn:Disconnect() end
    end
    mapConnections = {}

    local mapRoot = workspaceService:FindFirstChild("Map")
    local ingame = mapRoot and mapRoot:FindFirstChild("Ingame")
    if not ingame then return end

    local mapAddedConn = ingame.ChildAdded:Connect(function(child)
        if child.Name == "Map" then
            task.wait(1)
            currentMapFolder = child

            child.ChildAdded:Connect(function(obj)
                task.wait(0.2)
                if espGeneratorsEnabled and obj.Name == "Generator" then
                    addESP(obj, "Visual_ESP_Generator", Color3.fromRGB(255, 165, 0), false)
                elseif espItemsEnabled and (obj.Name == "BloxyCola" or obj.Name == "Medkit") then
                    addESP(obj, "Visual_ESP_Item", Color3.fromRGB(255, 255, 255), false)
                end
            end)

            child.ChildRemoved:Connect(function(obj)
                if obj.Name == "Generator" then
                    removeESP(obj, "Visual_ESP_Generator")
                elseif obj.Name == "BloxyCola" or obj.Name == "Medkit" then
                    removeESP(obj, "Visual_ESP_Item")
                end
            end)

            if espGeneratorsEnabled then applyGeneratorsESP() end
            if espItemsEnabled then applyItemsESP() end
        end
    end)

    local mapRemovedConn = ingame.ChildRemoved:Connect(function(child)
        if child.Name == "Map" then
            clearMapESP()
            currentMapFolder = nil
        end
    end)

    table.insert(mapConnections, mapAddedConn)
    table.insert(mapConnections, mapRemovedConn)

    local existingMap = getCurrentMapFolder()
    if existingMap then
        currentMapFolder = existingMap
        task.spawn(function()
            task.wait(2)
            if espGeneratorsEnabled then applyGeneratorsESP() end
            if espItemsEnabled then applyItemsESP() end
        end)
    end
end

-- Initial setup
-- 原版只在这里取一次 Killers/Survivors 与 Map，换局时 workspace.Players / Map 会被重建，
-- 之后 ESP 就永久失效。这里改成低频巡检：引用一变化就重绑连接。
local espBoundPlayers, espBoundMap = nil, nil

local function espBindPlayers()
    local players = workspaceService:FindFirstChild("Players")
    if not players then return end
    local k = players:FindFirstChild("Killers")
    local sv = players:FindFirstChild("Survivors")
    if espBoundPlayers == players and k == killersFolder and sv == survivorsFolder then return end
    espBoundPlayers = players
    killersFolder = k
    survivorsFolder = sv
    setupPlayerConnections()
    if espKillersEnabled then applyKillersESP() end
    if espSurvivorsEnabled then applySurvivorsESP() end
end

local function espBindMap()
    local mapRoot = workspaceService:FindFirstChild("Map")
    local ingame = mapRoot and mapRoot:FindFirstChild("Ingame")
    if not ingame then return end
    if espBoundMap == ingame then return end
    espBoundMap = ingame
    setupMapWatcher()
end

task.spawn(function()
    task.wait(2)
    pcall(espBindPlayers)
    pcall(espBindMap)
    while true do
        task.wait(2)
        -- Unload 后必须能退出，否则重复注入会叠出 N 个巡检线程
        if getgenv and getgenv().EN_X1_STOP then break end
        pcall(espBindPlayers)
        pcall(espBindMap)
    end
end)

-- UI Controls
EspSection:Toggle({
    Title = EN_T("Esp Killers"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        espKillersEnabled = state
        if state then applyKillersESP() else
            if killersFolder then
                for _, k in ipairs(killersFolder:GetChildren()) do
                    removeESP(k, "Visual_ESP_Killer")
                end
            end
        end
    end
})

EspSection:Toggle({
    Title = EN_T("Esp Survivors"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        espSurvivorsEnabled = state
        if state then applySurvivorsESP() else
            if survivorsFolder then
                for _, s in ipairs(survivorsFolder:GetChildren()) do
                    removeESP(s, "Visual_ESP_Survivor")
                end
            end
        end
    end
})

EspSection:Toggle({
    Title = EN_T("Esp Generators"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        espGeneratorsEnabled = state
        if state then applyGeneratorsESP() else
            local map = getCurrentMapFolder()
            if map then
                for _, gen in ipairs(map:GetChildren()) do
                    if gen.Name == "Generator" then
                        removeESP(gen, "Visual_ESP_Generator")
                    end
                end
            end
        end
    end
})

EspSection:Toggle({
    Title = EN_T("Esp Items"),
    Type = "Checkbox",
    Default = false,
    Callback = function(state)
        espItemsEnabled = state
        if state then applyItemsESP() else
            local map = getCurrentMapFolder()
            if map then
                for _, item in ipairs(map:GetChildren()) do
                    if item.Name == "BloxyCola" or item.Name == "Medkit" then
                        removeESP(item, "Visual_ESP_Item")
                    end
                end
            end
        end
    end
})


----------------------------------------------------------------
-- Character Tab
----------------------------------------------------------------
local CharacterTab = Window:Tab({
    Title = EN_T("Character"),
    Icon = "user",
    Locked = false,
})

----------------------------------------------------------------
-- Killers Section
----------------------------------------------------------------
local KillersSection = CharacterTab:Section({
    Title = EN_T("Killers"),
    Opened = true,
})

KillersSection:Button({
    Title = EN_T("Slasher (no URL)"),
    Locked = true,
    -- 原版是 loadstring(game:HttpGet(""))()，点一下必然抛错，这里直接不回包
    Callback = function() end
})

----------------------------------------------------------------
-- Survivors Section
----------------------------------------------------------------
local SurvivorsSection = CharacterTab:Section({
    Title = EN_T("Survivors"),
    Opened = true,
})

SurvivorsSection:Button({
    Title = "Veeronica",
    Callback = function()
        loadstring(game:HttpGet("https://gist.githubusercontent.com/gloveringdevting/67624464d0d1f0c753c2d3780fae61b3/raw/GlovSaken%2520(Veeronica)"))()
    end
})

----------------------------------------------------------------
-- Sentinels Section
----------------------------------------------------------------
local SentinelsSection = CharacterTab:Section({
    Title = EN_T("Sentinels"),
    Opened = true,
})

SentinelsSection:Button({
    Title = "Guest1337",
    Callback = function()
        loadstring(game:HttpGet("https://gist.githubusercontent.com/gloveringdevting/67624464d0d1f0c753c2d3780fae61b3/raw/GlovSaken%2520(Guest1337)"))()
    end
})

SentinelsSection:Button({
    Title = "Shedletsky",
    Callback = function()
        loadstring(game:HttpGet("https://gist.githubusercontent.com/gloveringdevting/67624464d0d1f0c753c2d3780fae61b3/raw/GlovSaken%2520(Shedletsky)"))()
    end
})

SentinelsSection:Button({
    Title = "Chance",
    Callback = function()
        loadstring(game:HttpGet("https://gist.githubusercontent.com/gloveringdevting/67624464d0d1f0c753c2d3780fae61b3/raw/GlovSaken%2520(Chance)"))()
    end
})

SentinelsSection:Button({
    Title = "TwoTime",
    Callback = function()
        loadstring(game:HttpGet("https://gist.githubusercontent.com/gloveringdevting/67624464d0d1f0c753c2d3780fae61b3/raw/GlovSaken%2520(TwoTime)"))()
    end
})

----------------------------------------------------------------
-- Supports Section
----------------------------------------------------------------
local SupportsSection = CharacterTab:Section({
    Title = EN_T("Supports"),
    Opened = true,
})

SupportsSection:Button({
    Title = "Dusekkar",
    Callback = function()
        loadstring(game:HttpGet("https://gist.githubusercontent.com/gloveringdevting/67624464d0d1f0c753c2d3780fae61b3/raw/GlovSaken%2520(Dusekkar)"))()
    end
})

SupportsSection:Button({
    Title = EN_T("Elliot (no URL)"),
    Locked = true,
    Callback = function() end
})

----------------------------------------------------------------
-- Interface Tab
----------------------------------------------------------------
-- ===== EN_X1 第 4/5 段 · 接上一段末尾 =====
local InterfaceTab = Window:Tab({
    Title = EN_T("Interface"),
    Icon = "scan",
    Locked = false,
})

----------------------------------------------------------------
-- UI Functions Section
----------------------------------------------------------------
local UIFunctionsSection = InterfaceTab:Section({ 
    Title = EN_T("UI Functions"),
    Opened = true,
})

-- Unload：清掉战斗模块、浮动按钮、网络钩子和加载标记，之后可以重新注入
InterfaceTab:Button({
    Title = EN_T("Unload (reload required)"),
    Locked = false,
    Callback = function()
        pcall(function()
            local qg = getgenv()._QG
            if qg and qg.cleanup then qg.cleanup() end
        end)
        pcall(function()
            local old = getgenv()._QG_OLD_NAMECALL
            if old and hookmetamethod then hookmetamethod(game, "__namecall", old) end
        end)
        if getgenv then
            getgenv().EN_X1_STOP = true
            getgenv()._QG = nil
            getgenv()._QG_OLD_NAMECALL = nil
            getgenv().EN_X1_LOADED = nil
        end
        pcall(function() Window:Destroy() end)
    end,
})

-- Close UI
InterfaceTab:Button({
    Title = EN_T("Close UI (UI only)"),
    Locked = false,
    Callback = function()
        Window:Destroy()
    end
})

-- =====================================================================
-- QE 战斗模块（融合自 QE_X1）：自动格挡 / 判定框 / 浮动开关
--   · 触发：杀手攻击音效 + 攻击动画 双通道，任一命中即进入判定
--   · 判定：优先用杀手自带的 QueryHitbox，没有就用根部位 + 前移量构造数学盒
--   · 门限：冷却 / 视野锥 / 隔墙 / 贴身无视朝向，全部可调
--   · 浮动开关可拖到任意位置，和菜单里的开关双向同步
-- 整块包在 IIFE 里，不占用顶层 200 个 local 的名额
-- =====================================================================
;(function()
    local LP = playersService.LocalPlayer
    local PG = LP:WaitForChild("PlayerGui", 10)
    if not PG then
        warn("[QE] 拿不到 PlayerGui，战斗模块跳过")
        return
    end
    local WS = workspace

    ------------------------------------------------------------------
    -- 配置
    ------------------------------------------------------------------
    local QEB = {
        AutoBlock     = false,
        BoxExtend     = 16,     -- 判定框向前延伸（studs），0 = 只用游戏原始判定
        VisionRange   = 20,     -- 这个距离内不看朝向
        VisionAngle   = 160,    -- 视野锥总角度
        WallCheck     = true,   -- true = 隔墙不格挡
        FacingCheck   = true,
        Cooldown      = 0.10,
        Delay         = 0.02,
        ShowVisual    = false,
        UseUnverified = false,
        LogUnknown    = false,
        BoxOffset     = 3.5,
        BoxMul        = 2.2,
    }

    ------------------------------------------------------------------
    -- ID 库（NIGHTSAKEN 实测四表 + DCX 隔离表）
    ------------------------------------------------------------------
    local PUNCH = {
    ["87259391926321"]=true,["99100240941590"]=true,["72685103823181"]=true,["81905101227053"]=true,
    ["113936304594883"]=true,["140703210927645"]=true,["136007065400978"]=true,["129843313690921"]=true,
    ["86709774283672"]=true,["108807732150251"]=true,["138040001965654"]=true,["86096387000557"]=true,
    ["119850211147676"]=true,["131696603025265"]=true,["119462383658044"]=true,["133491532453922"]=true,
    ["76649505662612"]=true,["71190646367497"]=true,["72182155407310"]=true,["82605295530067"]=true,
    ["138407964761603"]=true,["133292581373127"]=true,["116427323741607"]=true,["90970641235403"]=true,
    ["87716278630738"]=true,["82036084568393"]=true,["138936949998619"]=true,["78440860685556"]=true,
    ["123825742002486"]=true,["125854302746190"]=true,["132298811847315"]=true,["135209101640984"]=true,
    ["18568553101"]=true,["423041300"]=true,["423041325"]=true,["423041356"]=true,
    ["81114852524420"]=true,["82772022662025"]=true,["108911997126897"]=true,["117216912143451"]=true,
    ["82137285150006"]=true,["102808968188291"]=true,["116616310968045"]=true,["117828699507982"]=true,
}
    local SLASH = {
    ["104625283622511"]=true,["105316545074913"]=true,["105458270463374"]=true,
    ["105658601731267"]=true,["106427068964975"]=true,["106538427162796"]=true,
    ["106774825859733"]=true,["106860049270347"]=true,["108196996477620"]=true,
    ["109246041199659"]=true,["109572851772132"]=true,["109667959938617"]=true,
    ["110153465553223"]=true,["112609100667470"]=true,["113041754598835"]=true,
    ["114126519127454"]=true,["114266653674439"]=true,["114348932845243"]=true,
    ["114506382930939"]=true,["116107946837042"]=true,["116618003477002"]=true,
    ["117384979233854"]=true,["118298475669935"]=true,["120059928759346"]=true,
    ["120112897026015"]=true,["120161287604619"]=true,["120950360130737"]=true,
    ["121080480916189"]=true,["121293883585738"]=true,["121858217776572"]=true,
    ["12222208"]=true,["122709416391891"]=true,["123172382755876"]=true,
    ["123556520269026"]=true,["124269076578545"]=true,["124523003071322"]=true,
    ["124705663396411"]=true,["125403313786645"]=true,["126038164510727"]=true,
    ["126131675979001"]=true,["126171487400618"]=true,
    ["127154365553241"]=true,["127245564598429"]=true,["128137868531863"]=true,
    ["129260077168659"]=true,["129405885079224"]=true,["129638875679599"]=true,
    ["129853747901446"]=true,["129921445546291"]=true,["130321333480982"]=true,
    ["130812999515723"]=true,["130958529065375"]=true,["133509103047518"]=true,
    ["134720314512566"]=true,["134815821722409"]=true,["135372846369700"]=true,
    ["135853087227453"]=true,["136472776382806"]=true,["138547840635558"]=true,
    ["138938529389204"]=true,["139688966958293"]=true,["18885909645"]=true,
    ["70371667919898"]=true,["70785407091644"]=true,["70948173568515"]=true,
    ["73248483552036"]=true,["74707328554358"]=true,["77375846492436"]=true,
    ["80073963691293"]=true,["80277760801310"]=true,["80540530406270"]=true,
    ["81299297965542"]=true,["81362825527808"]=true,["82336352305186"]=true,
    ["82843272472677"]=true,["83829782357897"]=true,["84069821282466"]=true,
    ["84116622032112"]=true,["87294535821555"]=true,["87989533095285"]=true,
    ["88451353906104"]=true,["88970503168421"]=true,["90289023448875"]=true,
    ["90620531468240"]=true,["91509234639766"]=true,["91775720375859"]=true,
    ["92567970681901"]=true,["93069721274110"]=true,["93366464803829"]=true,
    ["94958041603347"]=true,["95216132788412"]=true,["96587400766332"]=true,
    ["99824350842479"]=true,["99829427721752"]=true,["80640560792047"]=true,
}
    local SOUND = {
    ["rbxassetid://101199185291628"]=true,["rbxassetid://101553872555606"]=true,["rbxassetid://101698569375359"]=true,
    ["rbxassetid://104910828105172"]=true,["rbxassetid://105204810054381"]=true,["rbxassetid://105516183226360"]=true,
    ["rbxassetid://105840448036441"]=true,["rbxassetid://106836941416453"]=true,["rbxassetid://108610718831698"]=true,
    ["rbxassetid://108651070773439"]=true,["rbxassetid://108907358619313"]=true,["rbxassetid://109348678063422"]=true,
    ["rbxassetid://109570290393196"]=true,["rbxassetid://113413858159336"]=true,["rbxassetid://135256560060972"]=true,
    ["rbxassetid://114742322778642"]=true,["rbxassetid://115026634746636"]=true,["rbxassetid://115678417928765"]=true,
    ["rbxassetid://116468089135195"]=true,["rbxassetid://116581754553533"]=true,["rbxassetid://117173212095661"]=true,
    ["rbxassetid://117231507259853"]=true,["rbxassetid://118562842802948"]=true,["rbxassetid://119583605486352"]=true,
    ["rbxassetid://119664480754070"]=true,["rbxassetid://119942598489800"]=true,["rbxassetid://120749612844426"]=true,
    ["rbxassetid://121954639447247"]=true,["rbxassetid://12222216"]=true,["rbxassetid://123497933758952"]=true,
    ["rbxassetid://123835423223220"]=true,["rbxassetid://123923371062204"]=true,["rbxassetid://124234993291213"]=true,
    ["rbxassetid://124903763333174"]=true,["rbxassetid://125213046326879"]=true,["rbxassetid://127557531826290"]=true,
    ["rbxassetid://128195973631079"]=true,["rbxassetid://128367348686124"]=true,["rbxassetid://128856426573270"]=true,
    ["rbxassetid://131123355704017"]=true,["rbxassetid://131406927389838"]=true,["rbxassetid://132581672170205"]=true,
    ["rbxassetid://133709029886490"]=true,["rbxassetid://135319730390518"]=true,["rbxassetid://136323728355613"]=true,
    ["rbxassetid://137809737339569"]=true,["rbxassetid://139996647355899"]=true,["rbxassetid://140242176732868"]=true,
    ["rbxassetid://18511965048"]=true,["rbxassetid://70739368096233"]=true,["rbxassetid://71805956520207"]=true,
    ["rbxassetid://73662192846371"]=true,["rbxassetid://74809026448465"]=true,["rbxassetid://74842815979546"]=true,
    ["rbxassetid://75330693422988"]=true,["rbxassetid://77649238882198"]=true,["rbxassetid://79391273191671"]=true,
    ["rbxassetid://79612713897495"]=true,["rbxassetid://79980897195554"]=true,["rbxassetid://80516583309685"]=true,
    ["rbxassetid://82221759983649"]=true,["rbxassetid://84307400688050"]=true,["rbxassetid://85853080745515"]=true,
    ["rbxassetid://86174610237192"]=true,["rbxassetid://88589682639517"]=true,["rbxassetid://89004992452376"]=true,
    ["rbxassetid://92869747208256"]=true,["rbxassetid://93299090238530"]=true,["rbxassetid://94317217837143"]=true,
    ["rbxassetid://94632255644411"]=true,["rbxassetid://95079963655241"]=true,["rbxassetid://96117920303138"]=true,
    ["rbxassetid://96594507550917"]=true,["rbxassetid://98111231282218"]=true,["rbxassetid://98675142200448"]=true,
    ["rbxassetid://98733709078792"]=true,["rbxassetid://98742773509325"]=true,["rbxassetid://99215225043220"]=true,
    ["rbxassetid://99856718263455"]=true,["rbxassetid://99918466107008"]=true,
    ["rbxassetid://95863147467940"]=true,
    ["rbxassetid://112809109188560"]=true,
    ["rbxassetid://10627013904874"]=true
}
    local DUSEK = { ["rbxassetid://121353303159875"]=true,["rbxassetid://107120030929069"]=true,["rbxassetid://118933622288262"]=true,["rbxassetid://77894750279891"]=true }
    local UNVERIFIED = {
        ["18885937766"]=true,["18885940850"]=true,["71834552297085"]=true,["72722244508749"]=true,
        ["81702359653578"]=true,["91628732643385"]=true,["96959123077498"]=true,["98456918873918"]=true,
        ["99050723653468"]=true,["101736016625776"]=true,["102228729296384"]=true,["105200830849301"]=true,
        ["105415540898010"]=true,["106300477136129"]=true,["107444859834748"]=true,["109431876587852"]=true,
        ["111415926592375"]=true,["112395455254818"]=true,["113037804008732"]=true,["114159864966636"]=true,
        ["114356208094580"]=true,["115403107018365"]=true,["116527305931161"]=true,["119181003138006"]=true,
        ["121086746534252"]=true,["124619925708292"]=true,["126355327951215"]=true,["126830014841198"]=true,
        ["126896426760253"]=true,["127793641088496"]=true,["128414736976503"]=true,["128647082364719"]=true,
        ["133363345661032"]=true,["135884061951801"]=true,["137294836274819"]=true,["139309647473555"]=true,
        ["139572948362741"]=true,["139835501933932"]=true,["142851739482716"]=true,["144729402831182"]=true,
        ["146129483729104"]=true,["149382754027381"]=true,["149407362817394"]=true,["152406193748293"]=true,
        ["152685274910382"]=true,["155783209463712"]=true,["155963182749103"]=true,["158934728164927"]=true,
        ["159241073628471"]=true,["161204837592841"]=true,["162518947361928"]=true,["164527384912036"]=true,
        ["165796836274819"]=true,["167849203748192"]=true,["169074729103728"]=true,["170284936182745"]=true,
        ["172352618294736"]=true,["173562849103728"]=true,["175630507382641"]=true,["176849203718492"]=true,
        ["178908396471532"]=true,["179284736192845"]=true,["182186285362741"]=true,["182563748192037"]=true,
        ["183948573829104"]=true,["184857362910485"]=true,["185464174273819"]=true,["185766251091826"]=true,
        ["185849273618492"]=true,["186675140182207"]=true,["187584039273648"]=true,["188284736192845"]=true,
        ["188492928364089"]=true,["188742063182736"]=true,["189401817455420"]=true,["190310706546861"]=true,
        ["191219595638202"]=true,["191562849103728"]=true,["192019952091647"]=true,["192128484729543"]=true,
        ["194849203718492"]=true,["195297840982736"]=true,["198575729873641"]=true
    }

    local SOUND_N, ATK_N, DUSEK_N = {}, {}, {}
    for k in pairs(SOUND) do SOUND_N[tostring(k):gsub("%D", "")] = true end
    for k in pairs(PUNCH) do ATK_N[tostring(k):gsub("%D", "")] = true end
    for k in pairs(SLASH) do ATK_N[tostring(k):gsub("%D", "")] = true end
    for k in pairs(DUSEK) do DUSEK_N[tostring(k):gsub("%D", "")] = true end

    local function idNorm(v) return tostring(v or ""):gsub("%D", "") end
    local function isAttackAnim(id)
        local n = idNorm(id)
        if ATK_N[n] or DUSEK_N[n] then return true end
        return QEB.UseUnverified and UNVERIFIED[n] == true
    end
    local function isAttackSound(id)
        local n = idNorm(id)
        if SOUND_N[n] or ATK_N[n] then return true end
        return QEB.UseUnverified and UNVERIFIED[n] == true
    end

    local M1_KW = { "swing","slash","m1","swipe","stab","lunge","claw","punch","basicattack","lightattack" }

    ------------------------------------------------------------------
    -- 杀手判定参数
    ------------------------------------------------------------------
    local KILLER_HB = {
        ["c00lkidd"]  = { dura = 0.27, life = 0.27, width = 5, length = 8, height = 5 },
        ["Slasher"]   = { dura = 0.35, life = 0.35 },
        ["1x1x1x1"]   = { dura = 0.45, life = 0.45 },
        ["JohnDoe"]   = { dura = 0.45, life = 0.45 },
        ["John Doe"]  = { dura = 0.45, life = 0.45 },
        ["Nosferatu"] = { dura = 0.42, life = 0.42 },
        ["Sixer"]     = { dura = 0.42, life = 0.42, distance = 6.0 },
        ["Noli"]      = { dura = 0.38, life = 0.38 },
        ["Azure"]     = { dura = 0.37, life = 0.37 },
    }
    local DEFAULT_HB = { dura = 0.26, life = 0.26 }
    local hbKeys
    local function getHb(name)
        if not name then return DEFAULT_HB end
        if not hbKeys then
            hbKeys = {}
            for k in pairs(KILLER_HB) do table.insert(hbKeys, k) end
            -- 最长匹配优先，避免 JohnDoe / John Doe 这类互相覆盖
            table.sort(hbKeys, function(a, b) return #a > #b end)
        end
        for _, k in ipairs(hbKeys) do
            if string.find(name, k, 1, true) then return KILLER_HB[k] end
        end
        return DEFAULT_HB
    end

    ------------------------------------------------------------------
    -- 远程事件（两条路径都试）
    ------------------------------------------------------------------
    local _remote, _remoteFailAt
    local function getRemote()
        if _remote and _remote.Parent then return _remote end
        if _remoteFailAt and (os.clock() - _remoteFailAt) < 3 then return nil end
        local mods = replicatedStorage:FindFirstChild("Modules")
        local net = mods and mods:FindFirstChild("Network")
        if not net then _remoteFailAt = os.clock(); return nil end
        local re = net:FindFirstChild("RemoteEvent")
        if not re then
            local deep = net:FindFirstChild("Network")
            re = deep and deep:FindFirstChild("RemoteEvent")
        end
        if re then _remote = re; return re end
        _remoteFailAt = os.clock()
        return nil
    end

    local function getKillersFolder()
        local pf = WS:FindFirstChild("Players")
        return pf and pf:FindFirstChild("Killers")
    end

    ------------------------------------------------------------------
    -- 格挡发包
    ------------------------------------------------------------------
    local _blocking, _lastBlockAt = false, 0
    local function fireBlock()
        if _blocking then return false end
        local now = os.clock()
        if now - _lastBlockAt < (QEB.Cooldown or 0) then return false end
        local re = getRemote()
        if not re then return false end
        _lastBlockAt = now
        _blocking = true
        pcall(function()
            re:FireServer("UseActorAbility", { buffer.fromstring("\003\005\000\000\000Block") })
        end)
        task.delay(0.10, function() _blocking = false end)
        return true
    end

    ------------------------------------------------------------------
    -- 判定框：QueryHitbox 优先，否则根部位 + 前移量
    ------------------------------------------------------------------
    local function buildFrame(model, root)
        local cf, size
        local qh = model:FindFirstChild("QueryHitbox", true)
        if qh and qh:IsA("BasePart") then
            cf = qh.CFrame * CFrame.new(0, 0, -QEB.BoxOffset)
            size = qh.Size * QEB.BoxMul
        else
            local hb = getHb(model.Name)
            local m = QEB.BoxMul
            size = Vector3.new(
                (hb.width  or 5) * m,
                (hb.height or 5) * m,
                (hb.length or 8) * m)
            cf = root.CFrame * CFrame.new(0, 0, -(hb.distance or QEB.BoxOffset))
        end
        local ext = math.max(0, QEB.BoxExtend or 0)
        if ext > 0 then
            -- 中心前移一半、长度加满：只往前长，后端不动
            cf = cf * CFrame.new(0, 0, -ext * 0.5)
            size = size + Vector3.new(0, 0, ext)
        end
        return cf, size
    end

    local function overlapsSelf(cf, size)
        local ch = LP.Character
        if not ch then return false end
        local hrp = ch:FindFirstChild("HumanoidRootPart")
        -- 少数游戏把角色部件设成 CanQuery=false，此时空间查询永远返回空，
        -- 退回"把根部位转到盒子局部空间"的纯数学判断
        if hrp and not hrp.CanQuery then
            local v = cf:VectorToObjectSpace(hrp.Position)
            return math.abs(v.X) <= size.X / 2 + 1
               and math.abs(v.Y) <= size.Y / 2 + 1
               and math.abs(v.Z) <= size.Z / 2 + 1
        end
        local op = OverlapParams.new()
        op.MaxParts = 1
        op.FilterType = Enum.RaycastFilterType.Include
        op.FilterDescendantsInstances = { ch }
        local ok, parts = pcall(function() return WS:GetPartBoundsInBox(cf, size, op) end)
        return ok and parts and #parts > 0
    end

    local function facingOK(root)
        if not QEB.FacingCheck then return true end
        local ch = LP.Character
        local myRoot = ch and ch:FindFirstChild("HumanoidRootPart")
        if not myRoot then return true end
        local d = root.Position - myRoot.Position
        if d.Magnitude <= QEB.VisionRange then return true end
        if d.Magnitude < 1e-3 then return true end
        local dot = root.CFrame.LookVector:Dot(d.Unit)
        local ang = math.deg(math.acos(math.clamp(dot, -1, 1)))
        return ang <= QEB.VisionAngle / 2
    end

    local function losOK(model, root)
        if not QEB.WallCheck then return true end
        local ch = LP.Character
        local myRoot = ch and ch:FindFirstChild("HumanoidRootPart")
        if not myRoot then return false end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
        params.FilterDescendantsInstances = { ch }
        local res = WS:Raycast(myRoot.Position, root.Position - myRoot.Position, params)
        if not res then return true end
        return res.Instance:IsDescendantOf(model)
    end

    ------------------------------------------------------------------
    -- 命中检测
    ------------------------------------------------------------------
-- ===== EN_X1 第 5/5 段 · 接上一段末尾 =====
    local _seen, _unknownLogged = {}, {}
    -- _active 必须在这里就声明：checkModel 会读它，放在后面声明会解析成全局 nil，
    -- 表现为"开关点亮但永远不触发"，且不报错
    local _active = false

    local function checkModel(model)
        if not QEB.AutoBlock or not _active then return end
        if not model or not model.Parent then return end
        local myCh = LP.Character
        if not myCh or model == myCh then return end
        if playersService:GetPlayerFromCharacter(model) == LP then return end

        local now = os.clock()
        if _seen[model] and now < _seen[model] then return end
        _seen[model] = now + 0.15

        local hb = getHb(model.Name)
        task.spawn(function()
            local visual, outline
            if QEB.ShowVisual then
                visual = Instance.new("Part")
                visual.Name = "QE_BlockBox"
                visual.Anchored = true
                visual.CanCollide = false
                visual.CanTouch = false
                visual.CanQuery = false
                visual.CastShadow = false
                visual.Material = Enum.Material.ForceField
                visual.Color = Color3.fromRGB(255, 255, 255)
                visual.Transparency = 0.8
                visual.Parent = WS
                outline = Instance.new("SelectionBox")
                outline.Adornee = visual
                outline.Color3 = Color3.fromRGB(255, 255, 255)
                outline.LineThickness = 0.05
                outline.Parent = visual
            end

            local deadline = os.clock() + (hb.dura or 0.26)
            while os.clock() < deadline do
                if not model.Parent then break end
                local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("RootPart")
                if not root then break end
                local cf, size = buildFrame(model, root)
                if visual then
                    visual.CFrame = cf
                    visual.Size = size
                end
                if overlapsSelf(cf, size) and facingOK(root) and losOK(model, root) then
                    if visual then
                        visual.Color = Color3.fromRGB(0, 255, 0)
                        visual.Transparency = 0.55
                        if outline then outline.Color3 = Color3.fromRGB(0, 255, 0) end
                    end
                    local function go()
                        if LP.Character ~= myCh then return end
                        fireBlock()
                    end
                    if (QEB.Delay or 0) > 0 then task.delay(QEB.Delay, go) else go() end
                    break
                end
                runService.Heartbeat:Wait()
            end

            if visual then
                local life = (hb.life or 0.3) + 0.15
                task.delay(life, function()
                    if outline then pcall(function() outline:Destroy() end) end
                    pcall(function() visual:Destroy() end)
                end)
            end
        end)
    end

    ------------------------------------------------------------------
    -- 监听挂载
    ------------------------------------------------------------------
    local _hookedSnd, _hookedAnim, _hookedModel = {}, {}, {}
    local _killerConn

    local function isMe(m)
        return m and (playersService:GetPlayerFromCharacter(m) == LP or m.Name == LP.Name)
    end

    local function hookSound(snd, model)
        if not snd or not snd:IsA("Sound") or _hookedSnd[snd] then return end
        _hookedSnd[snd] = true
        snd.Played:Connect(function()
            if not _active or not QEB.AutoBlock then return end
            local nm = snd.Name:lower()
            local byName = false
            for _, kw in ipairs(M1_KW) do
                if nm:find(kw, 1, true) then byName = true; break end
            end
            if not (byName or isAttackSound(snd.SoundId)) then return end
            checkModel(model or snd:FindFirstAncestorOfClass("Model"))
        end)
    end

    local function hookAnimator(model)
        if not model or not model:IsA("Model") or isMe(model) then return end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        local animator = hum:FindFirstChildOfClass("Animator")
        if not animator or _hookedAnim[animator] then return end
        _hookedAnim[animator] = true
        animator.AnimationPlayed:Connect(function(track)
            if not _active or not QEB.AutoBlock then return end
            if not track or not track.Animation then return end
            local raw = track.Animation.AnimationId
            if isAttackAnim(raw) then
                checkModel(model)
                return
            end
            -- 开着日志时每条只打一次，打一局就能把该杀手真实用的 ID 收齐
            if QEB.LogUnknown then
                local n = idNorm(raw)
                if n ~= "" and not _unknownLogged[n] then
                    _unknownLogged[n] = true
                    print(string.format("[QE] unknown anim id=%s model=%s anim=%s",
                        n, tostring(model.Name), tostring(track.Animation.Name)))
                end
            end
        end)
    end

    local function hookModel(m)
        if not m or not m:IsA("Model") or isMe(m) then return end
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("Sound") then pcall(hookSound, d, m) end
        end
        pcall(hookAnimator, m)
        m.DescendantAdded:Connect(function(d)
            if not _active then return end
            if d:IsA("Sound") then
                pcall(hookSound, d, m)
            elseif d:IsA("Animator") then
                pcall(hookAnimator, m)
            end
        end)
    end

    local function startAB()
        if _active then return true end
        local kf = getKillersFolder()
        if not kf then
            warn("[QE] 没找到 workspace.Players.Killers：进对局后再开自动格挡")
            return false
        end
        _active = true
        for _, c in ipairs(kf:GetChildren()) do
            if c:IsA("Model") and not _hookedModel[c] then
                _hookedModel[c] = true
                pcall(hookModel, c)
            end
        end
        if _killerConn then pcall(function() _killerConn:Disconnect() end) end
        _killerConn = kf.ChildAdded:Connect(function(c)
            if not _active then return end
            if c:IsA("Model") and not _hookedModel[c] then
                _hookedModel[c] = true
                pcall(hookModel, c)
            end
        end)
        return true
    end

    local function stopAB()
        _active = false
        if _killerConn then
            pcall(function() _killerConn:Disconnect() end)
            _killerConn = nil
        end
        table.clear(_seen)
    end

    ------------------------------------------------------------------
    -- 统一开关入口（菜单开关 / 浮动按钮共用）
    ------------------------------------------------------------------
    local abToggle
    local syncing = false
    local refreshFloat = function() end

    local function setAutoBlock(on, fromUI)
        on = on and true or false
        if on then
            -- 先置位再装钩子：钩子装好前的第一帧也能判定
            QEB.AutoBlock = true
            if not _active and not startAB() then
                QEB.AutoBlock = false
                -- 启动失败（不在对局）时把界面上的开关也退回去，避免"灯亮着但没生效"
                if abToggle then
                    syncing = true
                    pcall(function() abToggle:Set(false) end)
                    pcall(function() abToggle:SetValue(false) end)
                    syncing = false
                end
                refreshFloat()
                return false
            end
        else
            QEB.AutoBlock = false
            stopAB()
        end
        if abToggle and not fromUI then
            syncing = true
            pcall(function() abToggle:Set(on) end)
            pcall(function() abToggle:SetValue(on) end)
            syncing = false
        end
        refreshFloat()
        return true
    end

    ------------------------------------------------------------------
    -- 浮动按钮
    ------------------------------------------------------------------
    local floatGui
    local function buildFloat()
        for _, g in ipairs(PG:GetChildren()) do
            if g.Name == "EN_X1_FloatBlock" then pcall(function() g:Destroy() end) end
        end

        local gui = Instance.new("ScreenGui")
        gui.Name = "EN_X1_FloatBlock"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 100
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.Parent = PG
        floatGui = gui

        -- 原来 92x92，手机上挡视野也不好拖，缩到 64（两行 12 号字放得下）
        local SIZE = 64
        local vp = (WS.CurrentCamera and WS.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)

        local function clampPos(p)
            local cam = WS.CurrentCamera
            local vs = (cam and cam.ViewportSize) or vp
            return Vector2.new(
                math.clamp(p.X, 0, math.max(0, vs.X - SIZE)),
                math.clamp(p.Y, 0, math.max(0, vs.Y - SIZE)))
        end

        -- 记住上次拖到的位置，重载后不用再拖一遍
        local savedPos = getgenv().EN_FloatPos
        local cur
        if type(savedPos) == "table" and type(savedPos.x) == "number" and type(savedPos.y) == "number" then
            cur = clampPos(Vector2.new(savedPos.x, savedPos.y))
        else
            cur = clampPos(Vector2.new(14, math.floor(vp.Y * 0.5 - SIZE * 0.5)))
        end

        local btn = Instance.new("TextButton")
        btn.Name = "AutoBlockFloat"
        btn.Size = UDim2.fromOffset(SIZE, SIZE)
        btn.Position = UDim2.fromOffset(math.floor(cur.X), math.floor(cur.Y))
        btn.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
        btn.BackgroundTransparency = 0.12
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.TextWrapped = true
        btn.TextSize = 12
        btn.Font = Enum.Font.GothamBold
        btn.TextColor3 = Color3.fromRGB(232, 232, 238)
        btn.Text = EN_T("AutoBlock\nOFF")
        btn.Active = true
        btn.Parent = gui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 9)
        corner.Parent = btn

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 2
        stroke.Color = Color3.fromRGB(88, 88, 100)
        stroke.Transparency = 0.4
        stroke.Parent = btn

        refreshFloat = function()
            if QEB.AutoBlock then
                btn.BackgroundColor3 = Color3.fromRGB(26, 138, 78)
                btn.TextColor3 = Color3.new(1, 1, 1)
                btn.Text = EN_T("AutoBlock\nON")
                stroke.Color = Color3.fromRGB(64, 224, 132)
                stroke.Transparency = 0.05
            else
                btn.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
                btn.TextColor3 = Color3.fromRGB(232, 232, 238)
                btn.Text = EN_T("AutoBlock\nOFF")
                stroke.Color = Color3.fromRGB(88, 88, 100)
                stroke.Transparency = 0.4
            end
        end
        refreshFloat()
        getgenv().EN_RefreshFloat = refreshFloat   -- 切语言时同步按钮上的字

        local dragging, moved, lastPos = false, 0, nil
        local function isPress(t)
            return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
        end

        btn.InputBegan:Connect(function(input)
            if not isPress(input.UserInputType) then return end
            dragging = true
            moved = 0
            lastPos = input.Position
            cur = clampPos(btn.AbsolutePosition)
        end)

        userInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            local t = input.UserInputType
            if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then return end
            -- 用上次坐标做差而不是 raw Delta：有的执行器 Delta 恒为 0，触屏还带 DPI 缩放
            local d = lastPos and (input.Position - lastPos) or input.Delta
            lastPos = input.Position
            moved = moved + math.abs(d.X) + math.abs(d.Y)
            cur = clampPos(cur + Vector2.new(d.X, d.Y))
            btn.Position = UDim2.fromOffset(math.floor(cur.X), math.floor(cur.Y))
        end)

        -- 收尾放在全局 InputEnded 上。原来只监听按钮自己的 InputEnded：
        -- 指针一拖出按钮范围就收不到松手事件，dragging 卡死在 true，
        -- 之后鼠标一动按钮就跟着满屏飞
        userInputService.InputEnded:Connect(function(input)
            if not dragging then return end
            if not isPress(input.UserInputType) then return end
            dragging = false
            lastPos = nil
            getgenv().EN_FloatPos = { x = math.floor(cur.X), y = math.floor(cur.Y) }
            if moved < 8 then
                setAutoBlock(not QEB.AutoBlock)
            end
        end)
    end

    ------------------------------------------------------------------
    -- 界面
    ------------------------------------------------------------------
    local CombatTab = Window:Tab({
        Title = EN_T("Combat"),
        Icon = "shield",
    })

    local ABSec = CombatTab:Section({
        Title = EN_T("AutoBlock"),
        Opened = true,
    })

    abToggle = ABSec:Toggle({
        Title = EN_T("Enable AutoBlock (sound + anim)"),
        Type = "Checkbox",
        Default = false,
        Callback = function(v)
            if syncing then return end
            setAutoBlock(v, true)
        end,
    })

    ABSec:Slider({
        Title = EN_T("Hitbox extend (block range)"),
        Step = 1,
        Value = { Min = 0, Max = 60, Default = 16 },
        Callback = function(v) QEB.BoxExtend = v end,
    })

    ABSec:Slider({
        Title = EN_T("Ignore facing within"),
        Step = 1,
        Value = { Min = 0, Max = 60, Default = 20 },
        Callback = function(v) QEB.VisionRange = v end,
    })

    ABSec:Slider({
        Title = EN_T("Vision angle"),
        Step = 5,
        Value = { Min = 60, Max = 360, Default = 160 },
        Callback = function(v) QEB.VisionAngle = v end,
    })

    ABSec:Slider({
        Title = EN_T("Cooldown (s)"),
        Step = 0.01,
        Value = { Min = 0, Max = 0.50, Default = 0.10 },
        Callback = function(v) QEB.Cooldown = v end,
    })

    ABSec:Slider({
        Title = EN_T("Trigger delay (s)"),
        Step = 0.01,
        Value = { Min = 0, Max = 0.30, Default = 0.02 },
        Callback = function(v) QEB.Delay = v end,
    })

    ABSec:Toggle({
        Title = EN_T("Block through walls (less safe)"),
        Type = "Checkbox",
        Default = false,
        Callback = function(v) QEB.WallCheck = not v end,
    })

    ABSec:Toggle({
        Title = EN_T("Show hitbox"),
        Type = "Checkbox",
        Default = false,
        Callback = function(v) QEB.ShowVisual = v end,
    })

    local DebugSec = CombatTab:Section({
        Title = EN_T("Diagnostics"),
        Opened = false,
    })

    DebugSec:Toggle({
        Title = EN_T("Use unverified IDs (DCX batch)"),
        Type = "Checkbox",
        Default = false,
        Callback = function(v) QEB.UseUnverified = v end,
    })

    DebugSec:Toggle({
        Title = EN_T("Log unmatched anim IDs (F9)"),
        Type = "Checkbox",
        Default = false,
        Callback = function(v) QEB.LogUnknown = v end,
    })

    buildFloat()

    getgenv()._QG = {
        QEB = QEB,
        setAutoBlock = setAutoBlock,
        cleanup = function()
            stopAB()
            if floatGui then
                pcall(function() floatGui:Destroy() end)
                floatGui = nil
            end
        end,
    }
end)()
