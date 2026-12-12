-- ===== JM 第 1/6 段 · 从这里开始 =====
--[[
    XZC最后记忆 v1.0
    ────────────────────────────────────────────────
    基于 TURN hub v2.76（by 小雨）改造
    改动：自动格挡的判定方式由「圆圈 + 扇形」改为判定盒（QE 方式）
          优先使用杀手 QueryHitbox 前移放大，没有时按尺寸表兜底
]]

--========================= 服务 =========================
local Players      = game:GetService("Players")
local RS           = game:GetService("ReplicatedStorage")
local WS           = game:GetService("Workspace")
local Debris       = game:GetService("Debris")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting     = game:GetService("Lighting")
local UIS          = game:GetService("UserInputService")
local TCS          = game:GetService("TextChatService")
local SoundService = game:GetService("SoundService")
local Stats        = game:GetService("Stats")
local LP           = Players.LocalPlayer
local PlayerGui    = LP:WaitForChild("PlayerGui")

pcall(function()
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and (g.Name:find("Obsidian") or g.Name == "TURN_HUD") then g:Destroy() end
    end
end)

--========================= Obsidian =========================
local repo    = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
pcall(function() Library:SetNotifySound("rbxassetid://4590657391", 3) end)

local gameName = game.Name
pcall(function()
    local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
    if info and info.Name then gameName = info.Name end
end)

local Window = Library:CreateWindow({
    Title = "XZC最后记忆", Footer = "v1.0 · 判定盒版 | " .. tostring(gameName),
    NotifySide = "Right", ShowCustomCursor = true,
})

local Tabs = {
    ["自动格挡"] = Window:AddTab("自动格挡", "shield"),
    ["HDT"] = Window:AddTab("HDT", "move"),
    ["自动化"]   = Window:AddTab("自动化",   "cpu"),
    ["杀手端"]   = Window:AddTab("杀手端",   "sword"),
    ["功能"]     = Window:AddTab("功能",     "zap"),
    ["视觉"]     = Window:AddTab("视觉",     "eye"),
    ["杂项"]     = Window:AddTab("杂项",     "wrench"),
    ["体力"]     = Window:AddTab("体力",     "heart"),
    ["界面设置"] = Window:AddTab("界面设置", "settings"),
}

local function notify(t, d)
    pcall(function() Library:Notify({Title=t, Description=d, Time=2}) end)
end

--========================= 全局设置 =========================
local Settings = {
    -- 发包
    AutoBlock = false, AutoPunch = false,
    BlockReadyCheck = false,        -- 2.35 版实测关掉更稳（冷却时发包无副作用）
    BlockFlash = true,

    -- 检测方式（判定盒，QE 方式）
    BlockRadius   = 12,            -- 旧圆形半径，保留兼容
    BoxDistance   = 16,            -- 判定框向前延伸（studs）
    BoxMul        = 2.2,           -- 判定框倍率
    BoxOffset     = 3.5,           -- 没有 QueryHitbox 时的前移量
    BoxFacing     = false,         -- 朝向检测
    BoxAngle      = 160,           -- 朝向角度
    BoxRange      = 20,            -- 这个距离内不查朝向
    BlockWatch    = 0.8,           -- 单次攻击监视时长
    RefireOn      = false,         -- 命中后持续补发
    BlockRefire   = 0.12,
    BlockClose    = false,         -- 5 格内动画一开始就挡

    -- 门控
    WallCheck = false,          -- 射线容易把地板/家具当墙，默认关
    KillerPause = true,            -- 我是杀手时不格挡/不自瞄
    Debug = false,                 -- 控制台调试日志

    -- 三源触发
    SoundBlockIDs = true,          -- 音效 ID 库瞬时格挡
    AttrBlock = false,             -- 属性计数/前摇驱动
    AttrTrigger = false,           -- 攻击类属性翻 true 触发（默认关，防误挡）
    AttrWatch = false,             -- 打印属性变化
    FullLibraryM1 = true,          -- 全库攻击动画扫描

    -- 可视化（判定框）
    ShowBox = true,
    BoxTransparency = 0.8,
    BoxColor = Color3.fromRGB(255, 255, 255),
    RangeColor = Color3.fromRGB(255, 215, 0),

    -- 自瞄
    ManualPunchAim = true,
    PunchAimDuration = 0.75,
    PunchAimRange = 30,
    AimCamLock = true,
    AimLead = 0.1,
    AimHotkeys = false,

    -- HDT 智能格挡
    HDT = false,
    HDTSnap = false,
    HDTRange = 20,
    HDTDash = 8,
    HDTHold = 1.5,
    HDTLoose = false,

    -- 杀手端
    KillerRage = false,
    KillerRageRange = 15,
    KillerRageDelay = 0,

    -- 自动化
    AutoGen = false, GenCooldown = 3, SpeedUpCD = false,
    AutoEscape = false, EscapeCooldown = 0.5,
    AutoDisarm = false,
    AutoPickup = false,
    JDTrail = false,
    DisableFootprints = false,
    SmallerSpike = false,
    NoliControl = false,
    ControllableDash = false,
    EnableOverride = false, GridSize = 6,
    DisableNoliNPC = false,
    NoliFakeSound = false,
    NoliTimerFix = false,

    -- ESP
    ESP = false, ESPKiller = true, ESPSurvivor = true,
    ESPGenerator = true, ESPItem = false, ESPOther = false,
    ShowText = true, ESPDistance = true, ShowHP = true,
    GenHideDone = true, GenPuzzleIcon = true,
    GlobalHighlight = false,
    KillerColor = Color3.fromRGB(255,60,60),
    SurvivorColor = Color3.fromRGB(60,255,120),
    GenColor = Color3.fromRGB(60,200,255),
    ItemColor = Color3.fromRGB(255,210,60),
    OtherColor = Color3.fromRGB(200,200,255),
    GlobalHLColor = Color3.fromRGB(255,255,255),

    -- 画面
    ExtendedFOV = 70, ShowChat = false, SpoofDevice = "Original",
    ShowPrivacy = false, HideInjury = true, DisableBlindness = true,
    NoFilters = false, Fullbright = false, FPSPing = false,

    -- 体力
    StaminaPreset = "Original",
    InfiniteStamina = false,

    -- HUD
    HUDButton = true,
}

--========================= 工具函数 =========================
local function getGameMap()
    local map = WS:FindFirstChild("Map")
    local ingame = map and map:FindFirstChild("Ingame")
    return ingame and ingame:FindFirstChild("Map")
end
local function getInGame()
    local map = WS:FindFirstChild("Map")
    return map and map:FindFirstChild("Ingame")
end
local function safeFind(parent, name, recursive)
    if not parent then return nil end
    local ok, res = pcall(function() return parent:FindFirstChild(name, recursive) end)
    return ok and res or nil
end
local function getKillersFolder()
    local pf = WS:FindFirstChild("Players")
    return (pf and pf:FindFirstChild("Killers")) or WS:FindFirstChild("Killers")
end
local function getSurvivorsFolder()
    local pf = WS:FindFirstChild("Players")
    return (pf and pf:FindFirstChild("Survivors")) or WS:FindFirstChild("Survivors")
end
local function myChar()
    return LP.Character
end
local function myRoot()
    local c = myChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function myHumanoid()
    local c = myChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function playerQuery()
    local c = myChar()
    return c and (c:FindFirstChild("QueryHitbox") or c:FindFirstChild("HumanoidRootPart"))
end
local function isNearPlayers(dist)
    local root = myRoot()
    if not root then return false end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if r and (r.Position - root.Position).Magnitude < dist then return true end
        end
    end
    return false
end

-- 跨模块回调（避免顺序依赖）
local HOOK = {}

--========================= 能力检测 =========================
local hasRequire = false
do
    local ok = pcall(function() return require(RS) end)
    if ok then hasRequire = true end
end
local hasHook   = (rawget(_G, "hookfunction") and rawget(_G, "getnamecallmethod")) and true or false
local hasGetGC  = rawget(_G, "getgc") and true or false

local FireSignal = nil
do
    local function pick(f)
        if type(f) == "function" then return f end
        return nil
    end
    local ok1, f1 = pcall(function() return firesignal end)
    if ok1 then FireSignal = pick(f1) end
    if not FireSignal then
        local ok2, f2 = pcall(function() return fire_signal end)
        if ok2 then FireSignal = pick(f2) end
    end
    if not FireSignal and type(getgenv) == "function" then
        local ok3, f3 = pcall(function() return getgenv().firesignal end)
        if ok3 then FireSignal = pick(f3) end
    end
end

--========================= 发包模块 =========================
local BlockRemote = nil
local RemotePathUsed = "未找到"
local LastFireMethod = "未尝试"

local function isRemoteInstance(inst)
    if not inst then return false end
    local ok, res = pcall(function()
        return inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent")
    end)
    return ok and res or false
end

local REMOTE_PATHS = {
    { "Modules", "Network", "Network", "RemoteEvent" },
    { "Modules", "Network", "RemoteEvent" },
}

local function tryPath(path)
    local ok, node = pcall(function()
        local cur = RS
        for i, name in ipairs(path) do
            cur = cur:WaitForChild(name, i == 1 and 6 or 2)
            if not cur then return nil end
        end
        return cur
    end)
    if ok then
        for _, p in ipairs({ node, node and node:FindFirstChildOfClass("RemoteEvent") }) do
            if isRemoteInstance(p) then return p end
        end
    end
    return nil
end

local function scanRemoteCandidates()
    local out, seen = {}, {}
    local budget = 800
    local function walk(obj, depth, path)
        if depth > 4 or budget <= 0 or seen[obj] then return end
        seen[obj] = true
        for _, c in ipairs(obj:GetChildren()) do
            budget = budget - 1
            if budget <= 0 then return end
            local p = path .. "." .. c.Name
            if isRemoteInstance(c) then table.insert(out, { inst = c, path = p }) end
            local cn = c.Name:lower()
            if depth < 4 and (cn:find("network", 1, true) or cn:find("remote", 1, true)
                or cn:find("event", 1, true) or cn:find("ability", 1, true)
                or cn:find("module", 1, true)) then
                walk(c, depth + 1, p)
            end
        end
    end
    pcall(function() walk(RS, 0, "ReplicatedStorage") end)
    return out
end

local remoteFailAt = 0

local function ensureRemote()
    if BlockRemote and BlockRemote.Parent then return BlockRemote end
    -- 找不到时 2 秒内不再重扫：scanRemoteCandidates 要遍历 800 个节点，
    -- 每次格挡都扫一遍会明显卡顿
    if tick() - remoteFailAt < 2 then return nil end
    BlockRemote = nil

    local ok0, r0 = pcall(function()
        local modules = RS:FindFirstChild("Modules")
        if not modules then return nil end
        local net = modules:FindFirstChild("Network", true)
        if not net then return nil end
        local inner = net:FindFirstChild("Network")
        local target = inner or net
        return target:FindFirstChildOfClass("RemoteEvent") or net:FindFirstChildOfClass("RemoteEvent")
    end)
    if ok0 and isRemoteInstance(r0) then
        BlockRemote = r0
        RemotePathUsed = "Modules/Network"
        return r0
    end

    for _, path in ipairs(REMOTE_PATHS) do
        local r = tryPath(path)
        if r then
            BlockRemote = r
            RemotePathUsed = table.concat(path, ".")
            return r
        end
    end

    for _, c in ipairs(scanRemoteCandidates()) do
        if c.path:lower():find("network", 1, true) or c.inst.Name:lower() == "remoteevent" then
            BlockRemote = c.inst
            RemotePathUsed = "scan:" .. c.path
            return c.inst
        end
    end
    remoteFailAt = tick()
    return nil
end

local function getRemote()
    return ensureRemote()
end

-- 发包：照 Plus 1.94 —— firesignal 点真实按钮优先，没有才发 Remote（字符串 + 表 各一次）
local buttonCache = {}

local function getAbilityButton(name)
    local cached = buttonCache[name]
    if cached and cached.Parent then return cached end
    buttonCache[name] = nil
    local mainUI = PlayerGui:FindFirstChild("MainUI")
    if not mainUI then return nil end
    local ac = mainUI:FindFirstChild("AbilityContainer")
    if not ac then return nil end
    local btn = ac:FindFirstChild(name) or ac:FindFirstChild(name, true)
    if not btn then return nil end
    buttonCache[name] = btn
    return btn
end

-- 能力请求载荷：Forsaken 走的是 buffer，不是纯字符串。
-- 结构： + int32 长度 + 技能名（和 QE/XZC 里实测可用的完全一致）。
local function abilityBuffer(name)
    local ok, b = pcall(function()
        return buffer.fromstring(string.pack("<Bi4", 3, #name) .. name)
    end)
    if ok and b then return b end
    return nil
end

-- 发包层：只负责“Block/Punch”执行，不改变任何范围/面向参数。
-- 顺序：Remote + buffer → Remote + 字符串 → 点真实按钮。
-- 原来先 firesignal 点按钮、pcall 成功就 return，但按钮信号不一定真的
-- 触发技能逻辑，会变成「发了但没挡」的假成功，所以改回 Remote 优先。
local function fireAbility(name)
    local r = ensureRemote()

    if r and r.Parent then
        local buf = abilityBuffer(name)
        if buf then
            local ok = pcall(function()
                r:FireServer("UseActorAbility", { buf })
            end)
            if ok then
                LastFireMethod = "remote-buffer:" .. name
                return "remote"
            end
        end
        -- 执行器没有 buffer 库时才退回字符串载荷
        local ok2 = pcall(function()
            r:FireServer("UseActorAbility", name)
            r:FireServer("UseActorAbility", { name })
        end)
        if ok2 then
            LastFireMethod = "remote-string:" .. name
            return "remote"
        end
    end

    local btn = getAbilityButton(name)
    if FireSignal and btn then
        local ok3 = pcall(function()
            FireSignal(btn.MouseButton1Down)
            FireSignal(btn.MouseButton1Click)
        end)
        if ok3 then
            LastFireMethod = "click:" .. name
            return "click"
        end
    end

    -- UI/Remote 可能刚好在重建，刷新一次再试
    buttonCache[name] = nil
    btn = getAbilityButton(name)
    r = ensureRemote()
    if r and r.Parent then
        local buf = abilityBuffer(name)
        if buf then
            local ok4 = pcall(function() r:FireServer("UseActorAbility", { buf }) end)
            if ok4 then
                LastFireMethod = "remote-buffer-retry:" .. name
                return "remote"
            end
        end
    end
    if FireSignal and btn then
        local ok5 = pcall(function()
            FireSignal(btn.MouseButton1Down)
            FireSignal(btn.MouseButton1Click)
        end)
        if ok5 then
            LastFireMethod = "click-retry:" .. name
            return "click"
        end
    end
    return "failed"
end

local COOLDOWN_LABELS = { CooldownTime = true, Cooldown = true, TimeLeft = true, Timer = true }

local function abilityReady(name)
    local btn = getAbilityButton(name)
    if not btn then return true end
    local ok, ready = pcall(function()
        for _, c in ipairs(btn:GetDescendants()) do
            if c:IsA("TextLabel") and COOLDOWN_LABELS[c.Name] then
                local t = tostring(c.Text)
                if t ~= "" and t ~= "0" and t ~= "0.0" and (tonumber(t) or 0) ~= 0 then
                    return false
                end
            end
        end
        return true
    end)
    return (not ok) or ready ~= false
end

local function blockReady()
    if not Settings.BlockReadyCheck then return true end
    return abilityReady("Block")
end

-- 出拳：MoonBlock 写法，直接发 Punch 缓冲包
local function firePunch()
    return fireAbility("Punch") ~= "failed"
end

-- 自动出拳：格挡确认（TimesHit / Overheal 变化）立刻出拳，0.12 秒兜底
local function firePunchCounter()
    local sent = false
    local conns = {}
    local function cleanup()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        conns = {}
    end
    local function send()
        if sent then return end
        sent = true
        cleanup()
        if not Settings.AutoPunch then return end
        if Settings.KillerPause and _G.TURN_AmKiller then return end
        firePunch()
    end

    local char = myChar()
    if char then
        table.insert(conns, char:GetAttributeChangedSignal("TimesHit"):Connect(function()
            task.delay(0.03, send)
        end))
    end
    local hum = myHumanoid()
    if hum then
        table.insert(conns, hum:GetAttributeChangedSignal("Overheal"):Connect(function()
            task.delay(0.03, send)
        end))
    end

    task.delay(0.12, send)
    task.delay(0.8, cleanup)
end

local hdtSuppressUntil = 0

local function fireBlock(killer)
    if Settings.KillerPause and _G.TURN_AmKiller then return end
    if not blockReady() then
        if Settings.Debug then print("[TURN] 冷却未好，跳过格挡") end
        return
    end
    hdtSuppressUntil = tick() + 0.6
    local method = fireAbility("Block")
    if Settings.Debug then
        dbg("格挡发包: " .. tostring(method) .. " / " .. tostring(LastFireMethod))
    end

    if Settings.BlockFlash and killer and HOOK.blockFlash then
        pcall(HOOK.blockFlash, killer)
    end
    if Settings.HDT and Settings.HDTSnap and HOOK.hdtStartNear then
        task.spawn(function() pcall(HOOK.hdtStartNear) end)
    end
    if Settings.AutoPunch then firePunchCounter() end
end

--========================= 出拳自瞄 =========================
local aimTarget   = nil
local aimEndTime  = 0
local aimPrevCamType = nil
local aimPrevAutoRotate = nil

local function getClosestKiller(maxDist)
    maxDist = maxDist or 30
    local root = myRoot()
    if not root then return nil end
    local killers = getKillersFolder()
    if not killers then return nil end
    local closest, best = nil, maxDist
    for _, k in ipairs(killers:GetChildren()) do
        if k:IsA("Model") and Players:GetPlayerFromCharacter(k) then
            local kr = k:FindFirstChild("HumanoidRootPart")
            if kr then
                local d = (kr.Position - root.Position).Magnitude
                if d < best then closest, best = k, d end
            end
        end
    end
    return closest
end

local function restoreAimState()
    local hum = myHumanoid()
    if hum and aimPrevAutoRotate ~= nil then
        pcall(function() hum.AutoRotate = true end)
    end
    aimPrevAutoRotate = nil
    local cam = WS.CurrentCamera
    if cam and aimPrevCamType ~= nil and cam.CameraType == Enum.CameraType.Scriptable then
        pcall(function() cam.CameraType = aimPrevCamType end)
    end
    aimPrevCamType = nil
end

local function cancelAim()
    aimTarget = nil
    aimEndTime = 0
    restoreAimState()
end

local function faceNow(killer)
    local root, hum = myRoot(), myHumanoid()
    if not (root and hum) then return end
    local kr = killer:FindFirstChild("HumanoidRootPart") or killer:FindFirstChild("QueryHitbox")
    if not kr then return end
    if aimPrevAutoRotate == nil then aimPrevAutoRotate = hum.AutoRotate end
    if hum.AutoRotate then pcall(function() hum.AutoRotate = false end) end

    local vel = kr.AssemblyLinearVelocity
    if typeof(vel) ~= "Vector3" then vel = Vector3.new() end
    local aimPos = kr.Position + vel * (Settings.AimLead or 0.1)
    local mp = root.Position
    local flat = Vector3.new(aimPos.X, mp.Y, aimPos.Z)
    if (flat - mp).Magnitude > 0.05 then
        root.CFrame = CFrame.lookAt(mp, flat)
    end
end

local function startAim(killer, duration)
    if not killer or not killer.Parent then return end
    aimTarget  = killer
    aimEndTime = tick() + (duration or Settings.PunchAimDuration or 0.75)
    faceNow(killer)
end

local function punchAimTick()
    -- 没在自瞄时直接退出，别每帧都去找角色和根部位
  -- ===== JM 第 2/6 段 · 接上一段末尾 =====
    if aimEndTime <= 0 then
        if aimPrevAutoRotate ~= nil or aimPrevCamType ~= nil then restoreAimState() end
        return
    end
    if not Settings.ManualPunchAim then
        if aimPrevAutoRotate ~= nil or aimPrevCamType ~= nil then restoreAimState() end
        return
    end
    if Settings.KillerPause and _G.TURN_AmKiller then
        if aimPrevAutoRotate ~= nil or aimPrevCamType ~= nil then restoreAimState() end
        return
    end

    local root, hum = myRoot(), myHumanoid()
    if not (root and hum) then
        if aimPrevAutoRotate ~= nil or aimPrevCamType ~= nil then restoreAimState() end
        return
    end
    if tick() > aimEndTime then
        if aimPrevAutoRotate ~= nil or aimPrevCamType ~= nil then restoreAimState() end
        return
    end

    local target = aimTarget
    if not target or not target.Parent then
        if aimPrevAutoRotate ~= nil or aimPrevCamType ~= nil then restoreAimState() end
        return
    end

    local kr = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("QueryHitbox")
    if not kr then return end

    if aimPrevAutoRotate == nil then aimPrevAutoRotate = hum.AutoRotate end
    if hum.AutoRotate then pcall(function() hum.AutoRotate = false end) end

    local vel = kr.AssemblyLinearVelocity
    if typeof(vel) ~= "Vector3" then vel = Vector3.new() end
    local aimPos = kr.Position + vel * (Settings.AimLead or 0.1)
    local mp = root.Position
    local flat = Vector3.new(aimPos.X, mp.Y, aimPos.Z)
    local dist = (flat - mp).Magnitude
    if dist > 0.05 then
        local want = CFrame.lookAt(mp, flat)
        if dist < 8 then
            root.CFrame = want
        else
            root.CFrame = root.CFrame:Lerp(want, 0.65)
        end
    end

    local cam = WS.CurrentCamera
    if cam and Settings.AimCamLock then
        if aimPrevCamType == nil then aimPrevCamType = cam.CameraType end
        if cam.CameraType ~= Enum.CameraType.Scriptable then
            pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
        end
        local dir = flat - mp
        if dir.Magnitude > 0.1 then
            local unit = Vector3.new(dir.X, 0, dir.Z).Unit
            local curOff = cam.CFrame.Position - mp
            local camDist = math.clamp(curOff.Magnitude, 6, 30)
            local camHeight = math.clamp(curOff.Y, 1, 8)
            local camPos = mp + Vector3.new(0, camHeight + 1.5, 0) - unit * camDist
            local lookPoint = kr.Position + Vector3.new(0, 1.5, 0)
            cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(camPos, lookPoint), 0.6)
        end
    elseif cam and aimPrevCamType ~= nil then
        pcall(function() cam.CameraType = aimPrevCamType end)
        aimPrevCamType = nil
    end
end

RunService.RenderStepped:Connect(function()
    pcall(punchAimTick)
end)

local function aimOnce()
    if not Settings.ManualPunchAim then return end
    if Settings.KillerPause and _G.TURN_AmKiller then return end
    local killer = getClosestKiller(Settings.PunchAimRange)
    if killer then startAim(killer, Settings.PunchAimDuration) end
end

-- Punch 按钮绑定（轮询重绑，兼容 UI 重建）
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local punchBtn = getAbilityButton("Punch")
            if punchBtn and not punchBtn:GetAttribute("TURN_AimBound") then
                punchBtn:SetAttribute("TURN_AimBound", true)
                punchBtn.MouseButton1Down:Connect(aimOnce)
                punchBtn.MouseButton1Click:Connect(aimOnce)
            end
        end)
    end
end)

-- 技能键触发自瞄（可选）
UIS.InputBegan:Connect(function(input, gp)
    if gp or not Settings.AimHotkeys or not Settings.ManualPunchAim then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local kc = input.KeyCode
    if kc == Enum.KeyCode.E or kc == Enum.KeyCode.Q or kc == Enum.KeyCode.F or kc == Enum.KeyCode.R
        or kc == Enum.KeyCode.One or kc == Enum.KeyCode.Two or kc == Enum.KeyCode.Three or kc == Enum.KeyCode.Four then
        aimOnce()
    end
end)

-- 充能监听：Punch 亮起即出拳
-- 我是杀手？(用于 KillerPause)
task.spawn(function()
    local last = false
    while true do
        task.wait(0.5)
        pcall(function()
            local char = myChar()
            local value = false
            if char then
                local kf = getKillersFolder()
                if kf and char:IsDescendantOf(kf) then
                    value = true
                else
                    local flag = nil
                    pcall(function() flag = char:GetAttribute("IsKiller") end)
                    if flag == true then value = true end
                end
            end
            if value ~= last then
                last = value
                _G.TURN_AmKiller = value
                if Settings.Debug then print("[TURN] 我是杀手 = " .. tostring(value)) end
            end
        end)
    end
end)

--========================= AutoBlock 核心 =========================
-- 攻击关键词：词边界匹配，避免 eye/bomb 之类误判
local ATTACK_KEYWORDS = {
    "slash", "attack", "stab", "punch", "swing", "perforat", "pummel",
    "behead", "slam", "lunge", "chomp", "bite", "swipe", "strike",
    "golemslash", "m1", "primary", "melee", "weapon",
    "carvingslash", "gashingwound", "crushinggrasp", "choke",
}
local IGNORE_KEYWORDS = {
    "eye", "bomb", "trap", "domain", "camera", "emote", "idle", "walk", "run", "jump",
}

local function startsWord(orig, lower, word)
    local s = 1
    while true do
        local a = lower:find(word, s, true)
        if not a then return false end
        if a == 1 then return true end
        local prev = orig:sub(a - 1, a - 1)
        local cur = orig:sub(a, a)
        if (not prev:match("%a")) or (prev:match("%l") and cur:match("%u")) then
            return true
        end
        s = a + 1
    end
end

local function matchAny(text, list)
    if not text or text == "" then return false end
    local variants = { (text:gsub("%s+", "_")), (text:gsub("%s+", "")) }
    for _, v in ipairs(variants) do
        local lower = v:lower()
        for _, word in ipairs(list) do
            if startsWord(v, lower, word) then return true end
        end
    end
    return false
end

local function isIgnored(text) return matchAny(text, IGNORE_KEYWORDS) end
local function isAttackName(text)
    if not text then return false end
    if isIgnored(text) then return false end
    return matchAny(text, ATTACK_KEYWORDS)
end

-- 音效 ID 库：命中即挡（杀手音效表，20 格内生效）
-- 音效库：来自「全杀手音效」表，20 格内命中即挡
local SOUND_BLOCK_IDS = {
    ["115279644374552"] = true, -- c00lkidd
    ["101992139107271"] = true, -- Slasher
    ["112804719674547"] = true, -- Slasher
    ["87547447319480"] = true, -- #Flowers
    ["96848111589528"] = true, -- 新增
    ["108046627147848"] = true, -- Ennard
    ["82523503683150"] = true, -- 新增
    ["17577462807"] = true, -- Artful
    ["81637260987855"] = true, -- JohnDoe
    ["81949895430660"] = true, -- Noli
    ["91114859004757"] = true, -- 1x1x1x1
    ["117297744119258"] = true, -- Pursuer
    ["6051772613"] = true, -- Pursuer
    ["92874610447303"] = true, -- DrakoBloxxer
    ["120569278578629"] = true, -- Sixer
    ["74238153433253"] = true, -- Guest666
    ["125050445249688"] = true, -- Nosferatu
    ["117612231009955"] = true, -- Springbrap
    ["133709029886490"] = true, -- !Azure
    ["135041815780073"] = true, -- 新增
}

--========================= 全库 M1 动画扫描 =========================
local BLOCKABLE_ATTACKS = {
    slash = true, enragedslash = true, stab = true, attack = true,
    punch = true, swing = true, golemslash = true,
}

local function animTypeOfKey(key)
    if type(key) ~= "string" then return nil end
    local k = key:lower():gsub("[%s_%-]", "")
    if k:find("enragedslash", 1, true) then return "enragedslash" end
    if k:find("golemslash", 1, true) then return "golemslash" end
    if k:find("slash", 1, true) then return "slash" end
    if k:find("stab", 1, true) then return "stab" end
    if k:find("punch", 1, true) then return "punch" end
    if k:find("swing", 1, true) then return "swing" end
    if k:find("attack", 1, true) then return "attack" end
    return nil
end

local function collectAnimTypes(t, out, depth)
    depth = depth or 0
    if depth > 4 or type(t) ~= "table" then return end
    for k, v in pairs(t) do
        local typ = animTypeOfKey(k)
        if typ then
            local function push(x)
                if type(x) == "string" then
                    local id = x:match("%d+")
                    if id then out[id] = typ end
                elseif type(x) == "table" then
                    for _, y in pairs(x) do push(y) end
                end
            end
            push(v)
        end
        if type(v) == "table" then collectAnimTypes(v, out, depth + 1) end
    end
end

local M1AttackIds = {}
local M1AnimTypes = {}

local function grabStrings(v, out, depth)
    depth = depth or 0
    if depth > 4 then return end
    if type(v) == "string" then
        local id = v:match("%d+")
        if id then out[id] = true end
    elseif type(v) == "table" then
        for _, x in pairs(v) do grabStrings(x, out, depth + 1) end
    end
end

local function collectByMatch(tbl, out, matcher, depth)
    depth = depth or 0
    if depth > 4 or type(tbl) ~= "table" then return end
    for k, v in pairs(tbl) do
        if type(k) == "string" and matcher(k) then grabStrings(v, out) end
        if type(v) == "table" then collectByMatch(v, out, matcher, depth + 1) end
    end
end

local function scanConfigAnimations(cfg)
    if not cfg or not cfg:IsA("ModuleScript") then return end
    local ok, data = pcall(require, cfg)
    if not ok or type(data) ~= "table" or type(data.Animations) ~= "table" then return end
    collectByMatch(data.Animations, M1AttackIds, isAttackName)
    collectAnimTypes(data.Animations, M1AnimTypes)
end

local function scanAllM1Animations()
    table.clear(M1AttackIds)
    table.clear(M1AnimTypes)
    local assets = RS:FindFirstChild("Assets")
    if not assets then return 0 end
    local folders = {
        assets:FindFirstChild("Killers"),
        assets:FindFirstChild("Skins"),
        assets:FindFirstChild("VIP"),
        assets:FindFirstChild("Abilities"),
    }
    local scanned = 0
    for _, folder in ipairs(folders) do
        if folder then
            for _, obj in ipairs(folder:GetDescendants()) do
                if obj:IsA("ModuleScript") and obj.Name == "Config" then
                    pcall(scanConfigAnimations, obj)
                end
                scanned = scanned + 1
                if scanned % 20 == 0 then task.wait() end
            end
        end
    end
    local total = 0
    for _ in pairs(M1AttackIds) do total = total + 1 end
    return total
end

task.spawn(function()
    for _ = 1, 60 do
        local kf = getKillersFolder()
        if kf and #kf:GetChildren() > 0 then break end
        task.wait(0.5)
    end
    if Settings.FullLibraryM1 then
        local n = scanAllM1Animations()
        if Settings.Debug then print("[TURN] 全库攻击动作扫描完成: " .. tostring(n)) end
    end
end)

_G.TURN_ReloadM1DB = function()
    return scanAllM1Animations()
end

--========================= 黑白名单配置 =========================
local SAFE_ANIM_KEYS = { "idle","walk","run","sprint","emote","victory","death","spawn","jump","fall","land","fallloop","crouch","sit","climb","swim","pose","taunt","dance","wave" }

local function isSafeKey(key, safeKeys)
    if type(key) ~= "string" then return false end
    local kl = key:lower()
    for _, k in ipairs(safeKeys) do
        if kl:find(k, 1, true) then return true end
    end
    return false
end

local function collectAllAnims(t, all, safe, depth)
    depth = depth or 0
    if depth > 4 or type(t) ~= "table" then return end
    for k, v in pairs(t) do
        local s = isSafeKey(k, SAFE_ANIM_KEYS)
        if type(v) == "string" then
            local id = v:match("%d+")
            if id then all[id] = true; if s then safe[id] = true end end
        elseif type(v) == "table" then collectAllAnims(v, all, safe, depth + 1) end
    end
end

local function collectAttackSounds(t, out, depth)
    depth = depth or 0
    if depth > 4 or type(t) ~= "table" then return end
    for k, v in pairs(t) do
        if type(k) == "string" and animTypeOfKey(k) then
            local function push(x)
                if type(x) == "string" then
                    local id = x:match("%d+")
                    if id then out[id] = true end
                elseif type(x) == "table" and not x.SoundId and not x.ID then
                    for _, y in pairs(x) do push(y) end
                end
            end
            push(v)
        end
        if type(v) == "table" then collectAttackSounds(v, out, depth + 1) end
    end
end

--========================= 杀手配置定位 =========================
local killerAnimIds       = setmetatable({}, {__mode="k"})
local killerAnimTypes     = setmetatable({}, {__mode="k"})
local killerSafeAnimIds   = setmetatable({}, {__mode="k"})
local killerSoundIds      = setmetatable({}, {__mode="k"})
local killerDataAt        = setmetatable({}, {__mode="k"})

local KILLER_ALIASES = { ["Guest 666"]="Sixer", ["Guest666"]="Sixer" }

local displayNameMap = nil
local function getDisplayNameMap()
    if displayNameMap then return displayNameMap end
    local assets = RS:FindFirstChild("Assets")
    local kf = assets and assets:FindFirstChild("Killers")
    if not kf then return nil end
    local map = {}
    for _, f in ipairs(kf:GetChildren()) do
        local c = f:FindFirstChild("Config")
        if c and c:IsA("ModuleScript") then
            local ok, data = pcall(require, c)
            if ok and type(data) == "table" and type(data.DisplayName) == "string" then
                map[data.DisplayName] = f
            end
        end
    end
    displayNameMap = map
    return map
end

local function findKillerConfig(killer)
    local assets = RS:FindFirstChild("Assets")
    local kf = assets and assets:FindFirstChild("Killers")
    if not kf then return nil end
    local name, alias = killer.Name, KILLER_ALIASES[killer.Name]

    local base = kf:FindFirstChild(name) or (alias and kf:FindFirstChild(alias))
    if not base then
        local map = getDisplayNameMap()
        base = map and (map[name] or (alias and map[alias])) or nil
    end
    if not base then
        for _, cand in ipairs({ "!" .. name, alias and ("!" .. alias) or "" }) do
            if cand ~= "" then
                local f = kf:FindFirstChild(cand)
                if f then base = f; break end
            end
        end
    end
    if not base then return nil end

    local skin = killer:GetAttribute("SkinName") or killer:GetAttribute("Skin")
    if type(skin) == "string" and skin ~= "" then
        local skins = assets:FindFirstChild("Skins")
        local sk = skins and skins:FindFirstChild("Killers")
        local ks = sk and (sk:FindFirstChild(name) or sk:FindFirstChild(base.Name))
        local sf = ks and ks:FindFirstChild(skin)
        local sc = sf and sf:FindFirstChild("Config", true)
        if sc and sc:IsA("ModuleScript") then return sc end
    end

    local c = base:FindFirstChild("Config", true)
    return (c and c:IsA("ModuleScript")) and c or nil
end

local function buildKillerIds(killer)
    local animAll, animSafe, sndAll = {}, {}, {}
    local animTypes = {}
    local cfg = findKillerConfig(killer)
    if cfg then
        local ok, d = pcall(require, cfg)
        if ok and type(d) == "table" then
            if type(d.Animations) == "table" then
                collectAllAnims(d.Animations, animAll, animSafe)
                collectAnimTypes(d.Animations, animTypes)
            end
            if type(d.Sounds) == "table" then
                collectAttackSounds(d.Sounds, sndAll)
            end
        end
    end
    killerAnimIds[killer]     = animAll
    killerAnimTypes[killer]   = animTypes
    killerSafeAnimIds[killer] = animSafe
    killerSoundIds[killer]    = sndAll
    killerDataAt[killer]      = tick()
end

local function rebuildAllKillers()
    local kf = getKillersFolder()
    if not kf then return end
    for _, k in ipairs(kf:GetChildren()) do
        if k:IsA("Model") then pcall(buildKillerIds, k) end
    end
end

--========================= 几何 / 门控 =========================
local function attackPart(killer)
    return killer:FindFirstChild("QueryHitbox")
        or killer:FindFirstChild("HumanoidRootPart")
        or killer:FindFirstChild("RootPart")
end

local function circleHitsMe(center, radius)
    local pq = playerQuery()
    if not pq then return false end
    local ok, hits = pcall(function()
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Include or Enum.RaycastFilterType.Whitelist
        params.FilterDescendantsInstances = {pq}
        return WS:GetPartBoundsInRadius(center, radius, params)
    end)
    return ok and hits ~= nil and #hits > 0
end

-- 是否落在杀手的攻击判定盒里（与可视化用同一个几何函数）
--========================= 判定盒（QE 方式） =========================
-- 优先用杀手自带的 QueryHitbox（游戏自己的攻击判定框），前移 + 放大；
-- 没有 QueryHitbox 时按杀手尺寸表 / 根部位构造数学盒。
-- 判定用 GetPartBoundsInBox 纯查询，不生成额外实例。
local KILLER_HITBOX = {
    ["c00lkidd"] = { width = 5, length = 8, height = 5 },
    ["Sixer"]    = { distance = 6.0 },
}
local DEFAULT_HITBOX = {}

local _hitboxKeys = nil
local function getKillerHitbox(killerName)
    if not killerName then return DEFAULT_HITBOX end
    if not _hitboxKeys then
        _hitboxKeys = {}
        for name in pairs(KILLER_HITBOX) do table.insert(_hitboxKeys, name) end
        table.sort(_hitboxKeys, function(a, b) return #a > #b end)
    end
    for _, name in ipairs(_hitboxKeys) do
        if string.find(killerName, name, 1, true) then return KILLER_HITBOX[name] end
    end
    return DEFAULT_HITBOX
end

-- QueryHitbox 每 20~30ms 就要查一次，原来每次都递归遍历整个杀手模型（FindFirstChild 带 true）。
-- 缓存引用，部件被销毁时自动失效重找。
local qhCache = setmetatable({}, {__mode = "k"})

local function abGetQueryFrame(killer, kr)
    local cf, size
    local qh = qhCache[killer]
    if not (qh and qh.Parent) then
        qh = killer:FindFirstChild("QueryHitbox") or killer:FindFirstChild("QueryHitbox", true)
        if qh and qh:IsA("BasePart") then qhCache[killer] = qh else qh = nil end
    end
    if qh then
        cf = qh.CFrame * CFrame.new(0, 0, -Settings.BoxOffset)
        size = qh.Size * Settings.BoxMul
    else
        local hbCfg = getKillerHitbox(killer.Name)
        local m = Settings.BoxMul
        size = Vector3.new(
            (hbCfg.width or 6) * m,
            (hbCfg.height or 6) * m,
            (hbCfg.length or 9) * m)
        cf = kr.CFrame * CFrame.new(0, 0, -(hbCfg.distance or Settings.BoxOffset))
    end
    -- 向前延伸：中心前移一半、长度加满，后端不动，不会变成身后也能挡
    local extend = math.max(0, Settings.BoxDistance or 0)
    if extend > 0 then
        cf = cf * CFrame.new(0, 0, -extend * 0.5)
        size = size + Vector3.new(0, 0, extend)
    end
    return cf, size
end

-- 采样点：只看 HRP 单点会比原来「整个角色进框」严格，容易站在框边缘却不触发
local AB_SELF_PARTS = { "Head", "UpperTorso", "LowerTorso", "Torso" }

local function abOverlapSelf(cf, size)
    local ch = myChar()
    if not ch then return false end
    local hrp = ch:FindFirstChild("HumanoidRootPart")
    -- 有 HRP 就用坐标换算：纯数学、零物理查询，和可视化框用同一套判断。
    -- 原写法是「HRP 不可查询」才走这里，正常对局走 GetPartBoundsInBox +
    -- 每次新建 OverlapParams，监视窗口 0.8s 里能刷 40 次，格挡时卡顿主要来自它。
    if hrp then
        local sx, sy, sz = size.X / 2 + 1, size.Y / 2 + 1, size.Z / 2 + 1
        local function inBox(pos)
            local v = cf:VectorToObjectSpace(pos)
            return math.abs(v.X) <= sx and math.abs(v.Y) <= sy and math.abs(v.Z) <= sz
        end
        if inBox(hrp.Position) then return true end
        for _, nm in ipairs(AB_SELF_PARTS) do
            local part = ch:FindFirstChild(nm)
            if part and part:IsA("BasePart") and inBox(part.Position) then return true end
        end
        return false
    end
    local op = OverlapParams.new()
    op.MaxParts = 1
    op.FilterType = Enum.RaycastFilterType.Include
    op.FilterDescendantsInstances = { ch }
    return #WS:GetPartBoundsInBox(cf, size, op) > 0
end

local function boxFacingOK(killer, kr)
    if not Settings.BoxFacing then return true end
    local root = myRoot()
    if not root then return true end
    local dist = (root.Position - kr.Position).Magnitude
    if dist <= Settings.BoxRange then return true end
    local dot = kr.CFrame.LookVector:Dot((root.Position - kr.Position).Unit)
    local ang = math.deg(math.acos(math.clamp(dot, -1, 1)))
    return ang <= Settings.BoxAngle / 2
end

local function insideHitbox(killer)
    local kr = killer and (killer:FindFirstChild("HumanoidRootPart") or attackPart(killer))
    if not kr then return false, "no-pos" end
    local cf, size = abGetQueryFrame(killer, kr)
    if not abOverlapSelf(cf, size) then return false, "判定框外" end
    if not boxFacingOK(killer, kr) then return false, "不在朝向内" end
    return true
end

local wallCache = setmetatable({}, {__mode = "k"})

local function wallBetween(killer)
    if not Settings.WallCheck then return false end
    -- 监视循环 30ms 一轮，射线没必要每轮重打；同一杀手 0.15 秒内复用结果
    local nowT = tick()
    local rec = wallCache[killer]
    if rec and nowT - rec.at < 0.15 then return rec.blocked end
    local function done(v)
        wallCache[killer] = { at = nowT, blocked = v }
        return v
    end
    local char, root = myChar(), myRoot()
    if not (char and root) then return done(false) end
  -- ===== JM 第 3/6 段 · 接上一段末尾 =====
    local kr = killer:FindFirstChild("HumanoidRootPart") or attackPart(killer)
    if not kr then return done(false) end
    local ok, blocked = pcall(function()
        local from = root.Position + Vector3.new(0, 1.5, 0)
        local to = kr.Position + Vector3.new(0, 1.5, 0)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { char, killer }
        local hit = WS:Raycast(from, to - from, params)
        return hit ~= nil and hit.Instance ~= nil and hit.Instance.CanCollide == true
    end)
    return done(ok and blocked == true)
end

--========================= 可视化（判定框） =========================
local overlayGroups = {}   -- [killer] = { box = Part, outline = SelectionBox }

-- 只有收到动画/音效信号的杀手才显示判定框；signalUntil[killer] = 过期时刻
local signalUntil = setmetatable({}, {__mode = "k"})
local VisCtl = { previewUntil = 0 }   -- 「预览判定框」按钮用

local function destroyGroup(g)
    if g.box then pcall(function() g.box:Destroy() end) end
end

local function clearOverlay()
    for _, g in pairs(overlayGroups) do destroyGroup(g) end
    overlayGroups = {}
end

local function nearestKillerModel(range)
    local root = myRoot()
    if not root then return nil end
    local kf = getKillersFolder()
    if not kf then return nil end
    local best, bestDist = nil, range or math.huge
    for _, k in ipairs(kf:GetChildren()) do
        if k:IsA("Model") then
            local hum = k:FindFirstChildOfClass("Humanoid")
            local kr = k:FindFirstChild("HumanoidRootPart") or attackPart(k)
            if kr and (not hum or hum.Health > 0) then
                local d = (kr.Position - root.Position).Magnitude
                if d < bestDist then best, bestDist = k, d end
            end
        end
    end
    return best
end

local function drawKiller(killer, kr)
    local g = overlayGroups[killer]
    if not g then
        local box = Instance.new("Part")
        box.Name = "TURN_HitboxVis"
        box.Anchored = true
        box.CanCollide = false
        box.CanTouch = false
        box.CanQuery = false
        box.CastShadow = false
        box.Material = Enum.Material.ForceField
        box.Color = Settings.BoxColor
        box.Transparency = Settings.BoxTransparency
        box.Size = Vector3.new(1, 1, 1)
        box.Parent = WS

        local outline = Instance.new("SelectionBox")
        outline.Adornee = box
        outline.Color3 = Settings.BoxColor
        outline.LineThickness = 0.03
        outline.Transparency = 0.5
        outline.SurfaceTransparency = 1
        outline.Parent = box

        g = { box = box, outline = outline }
        overlayGroups[killer] = g
    end

    local cf, size = abGetQueryFrame(killer, kr)
    g.box.CFrame = cf
    g.box.Size = size

    -- 角色确实在框里时变绿。这里用坐标换算，不走物理查询：
    -- 可视化 30Hz × 杀手数，用 GetPartBoundsInBox 会白烧性能
    local inside = false
    local myr = myRoot()
    if myr then
        local v = cf:VectorToObjectSpace(myr.Position)
        inside = math.abs(v.X) <= size.X / 2
             and math.abs(v.Y) <= size.Y / 2
             and math.abs(v.Z) <= size.Z / 2
    end
    local col = inside and Color3.fromRGB(0, 255, 90) or Settings.BoxColor
    g.box.Color = col
    g.box.Transparency = inside and 0.55 or Settings.BoxTransparency
    g.outline.Color3 = col
    g.outline.Transparency = 0.5
    g.outline.SurfaceTransparency = 1
end

local function updateOverlay()
    if not Settings.ShowBox then
        if next(overlayGroups) then clearOverlay() end
        return
    end

    local now = tick()
    local alive = {}
    local kf = getKillersFolder()
    if kf then
        for _, k in ipairs(kf:GetChildren()) do
            if k:IsA("Model") then
                local hum = k:FindFirstChildOfClass("Humanoid")
                local kr = k:FindFirstChild("HumanoidRootPart") or attackPart(k)
                if kr and (not hum or hum.Health > 0) then
                    alive[k] = true
                    -- 平时不画：只有「刚收到动画/音效信号」或点了预览才画框
                    local untilT = math.max(signalUntil[k] or 0, VisCtl.previewUntil or 0)
                    if now <= untilT then
                        pcall(drawKiller, k, kr)
                    else
                        local g = overlayGroups[k]
                        if g and g.box and g.box.Parent then
                            g.box.Transparency = 1
                            if g.outline then
                                g.outline.Transparency = 1
                                g.outline.SurfaceTransparency = 1
                            end
                        end
                    end
                end
            end
        end
    end

    for k, g in pairs(overlayGroups) do
        if not alive[k] or not k.Parent then
            destroyGroup(g)
            overlayGroups[k] = nil
        end
    end
end

-- 可视化 30Hz 上限
local overlayAcc = 0
RunService.RenderStepped:Connect(function(dt)
    overlayAcc = overlayAcc + dt
    if overlayAcc < 0.033 then return end
    overlayAcc = 0
    pcall(updateOverlay)
end)

-- 格挡成功：把杀手整体闪一下绿色
-- 每次新建 + Debris 销毁 Highlight 都会让渲染管线重建，手机上格挡瞬间的顿挫主要来自这里。
-- 改成按杀手复用一个 Highlight，只重播 Tween。
local flashPool = setmetatable({}, {__mode = "k"})
local flashTweens = setmetatable({}, {__mode = "k"})

local function blockFlash(killer)
    if not Settings.BlockFlash or not killer or not killer.Parent then return end
    local col = Color3.fromRGB(0, 255, 120)
    local hl = flashPool[killer]
    if not (hl and hl.Parent) then
        hl = Instance.new("Highlight")
        hl.Name = "TURN_BlockFlash"
        hl.Adornee = killer
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = killer
        flashPool[killer] = hl
    end
    local old = flashTweens[killer]
    if old then pcall(function() old:Cancel() end) end
    hl.FillColor = col
    hl.OutlineColor = col
    hl.FillTransparency = 0.25
    hl.OutlineTransparency = 0.1
    local tw = TweenService:Create(hl, TweenInfo.new(0.35), { FillTransparency = 1, OutlineTransparency = 1 })
    flashTweens[killer] = tw
    pcall(function() tw:Play() end)
end
HOOK.blockFlash = blockFlash

--========================= 自动格挡：M1 检测器（重写） =========================
local lastBlockAt = setmetatable({}, {__mode = "k"})

local ANIM_SAFE = {
    "idle", "walk", "run", "sprint", "jump", "fall", "land", "emote", "dance", "taunt",
    "pose", "sit", "crouch", "climb", "swim", "spawn", "death", "die", "revive",
    "equip", "unequip", "stun", "getup", "standup", "recover", "hit", "hurt", "flinch",
    "block", "guard",
}

local function textHas(text, list)
    if type(text) ~= "string" then return false end
    local t = string.lower(text)
    for _, w in ipairs(list) do
        if t:find(w, 1, true) then return true end
    end
    return false
end

-- 屏幕上直接显示调试信息（不用开 F9 也能看）
local dbgGui, dbgLabel
local function dbg(msg)
    if not Settings.Debug then return end
    pcall(function() print("[TURN] " .. msg) end)
    pcall(function()
        if not (dbgGui and dbgGui.Parent) then
            dbgGui = Instance.new("ScreenGui")
            dbgGui.Name = "TURN_DBG"
            dbgGui.ResetOnSpawn = false
            dbgGui.DisplayOrder = 999997
            dbgGui.Parent = PlayerGui
            dbgLabel = Instance.new("TextLabel")
            dbgLabel.Size = UDim2.new(0, 560, 0, 150)
            dbgLabel.Position = UDim2.fromOffset(10, 130)
            dbgLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            dbgLabel.BackgroundTransparency = 0.25
            dbgLabel.TextColor3 = Color3.fromRGB(120, 255, 160)
            dbgLabel.Font = Enum.Font.Code
            dbgLabel.TextSize = 13
            dbgLabel.TextXAlignment = Enum.TextXAlignment.Left
            dbgLabel.TextYAlignment = Enum.TextYAlignment.Top
            dbgLabel.TextWrapped = true
            dbgLabel.Text = ""
            dbgLabel.Parent = dbgGui
        end
        dbgLabel.Text = string.sub(msg .. "\n" .. dbgLabel.Text, 1, 800)
    end)
end

-- 判断这个动画是不是 M1：先查杀手 Config 库 → 全库 M1 库 → 名字关键词
local function isM1Anim(killer, id, animName)
    if id then
        local types = killerAnimTypes[killer]
        local t = types and types[id]
        if t and BLOCKABLE_ATTACKS[t] then return true, "cfg:" .. t end

        local mt = M1AnimTypes[id]
        if mt and BLOCKABLE_ATTACKS[mt] then return true, "db:" .. mt end

        if M1AttackIds[id] then return true, "db:m1" end

        local allA = killerAnimIds[killer]
        if allA and allA[id] then return true, "killer-db" end
    end

    if animName and animName ~= "" and isAttackName(animName)
        and not textHas(animName, ANIM_SAFE) then
        return true, "name"
    end
    return false
end

local function nearestKillerNear(pos)
    local kf = getKillersFolder()
    if not kf then return nil, math.huge end
    local best, bestD = nil, math.huge
    for _, k in ipairs(kf:GetChildren()) do
        if k:IsA("Model") then
            local hum = k:FindFirstChildOfClass("Humanoid")
            local kr = k:FindFirstChild("HumanoidRootPart")
            if kr and (not hum or hum.Health > 0) then
                local d = (kr.Position - pos).Magnitude
                if d < bestD then best, bestD = k, d end
            end
        end
    end
    return best, bestD
end

local function soundWorldPos(s)
    local p = s.Parent
    while p and p ~= WS and p ~= SoundService do
        if p:IsA("BasePart") then return p.Position end
        if p:IsA("Model") then
            local hrp = p:FindFirstChild("HumanoidRootPart") or p.PrimaryPart
            if hrp then return hrp.Position end
        end
        p = p.Parent
    end
    return nil
end

-- M1 检测：判定改为判定盒（QE 方式）。
-- 动画/音效只是“预警信号”，不能在信号瞬间直接格挡；因为真正攻击判定
-- 可能稍后才进入判定框。收到信号后，在短窗口内持续调用 insideHitbox()，
-- 只有「此刻角色确实在盒内」才允许进入发包层。
local blockWatchToken = setmetatable({}, {__mode = "k"})

local function attackSignal(killer, why)
    if not Settings.AutoBlock then return end
    if not killer or not killer.Parent then return end
    if Settings.KillerPause and _G.TURN_AmKiller then return end

    local hum = killer:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return end

    -- 同一个杀手连续收到动画+音效信号时，只保留最新一次监视窗口。
    local token = (blockWatchToken[killer] or 0) + 1
    blockWatchToken[killer] = token

    -- 判定框只在这个窗口内出现，信号过去就自动收起
    local watchDur = math.max(tonumber(Settings.BlockWatch) or 0.8, 0.15)
    signalUntil[killer] = tick() + watchDur

    task.spawn(function()
        local watch = watchDur
        local deadline = tick() + watch

        while tick() < deadline do
            if not Settings.AutoBlock or not killer.Parent then return end
            if blockWatchToken[killer] ~= token then return end
            if Settings.KillerPause and _G.TURN_AmKiller then return end

            local hum2 = killer:FindFirstChildOfClass("Humanoid")
            if hum2 and hum2.Health <= 0 then return end

            -- 信号只是预警，真正是否格挡由判定盒决定：此刻角色在盒内才发包。
            local okZone, zoneWhy = insideHitbox(killer)
            if okZone then
                if not (Settings.WallCheck and wallBetween(killer)) then
                    local now = tick()
                    if now - (lastBlockAt[killer] or 0) >= 0.12 then
                        lastBlockAt[killer] = now
                        dbg("格挡 <- " .. tostring(why) .. " " .. killer.Name .. " [判定框内]")
                        fireBlock(killer)
                        -- 挡完再留 0.25 秒，让框闪一下确认命中，然后收起
                        signalUntil[killer] = tick() + 0.25
                        return
                    end
                else
                    dbg("等待格挡 -> 有墙 " .. killer.Name)
                end
            elseif Settings.Debug then
                dbg("等待格挡 <- " .. tostring(why) .. " -> " .. tostring(zoneWhy) .. " " .. killer.Name)
            end

            task.wait(0.03)
        end

        if Settings.Debug then
            dbg("M1 监视结束，期间未满足 V2.75 原范围/面向条件: " .. tostring(killer.Name))
        end
    end)
end

-- 动画：同时监听模型里所有 Animator（不只 Humanoid 下的那一个）
local hookedAnims = setmetatable({}, {__mode = "k"})

local function hookOneAnimator(anim, killer)
    if hookedAnims[anim] then return end
    hookedAnims[anim] = true
    anim.AnimationPlayed:Connect(function(track)
        if not Settings.AutoBlock or not track or not track.Animation then return end
        local aid = track.Animation.AnimationId
        local id = type(aid) == "string" and aid:match("%d+") or nil
        local nm = tostring(track.Animation.Name or "")
        local isM1, why = isM1Anim(killer, id, nm)
        if not isM1 then return end
        if track.Looped then return end
        if track.Length and track.Length > 2.5 then return end
        attackSignal(killer, "anim(" .. tostring(why) .. "):" .. tostring(id) .. "/" .. nm)
    end)
end

local killerHookBound = setmetatable({}, {__mode = "k"})

local function hookKillerAnimators(killer)
    for _, d in ipairs(killer:GetDescendants()) do
        if d:IsA("Animator") then hookOneAnimator(d, killer) end
    end
    -- 这个函数被 1 秒轮询反复调用。原写法每调一次就多接一个 DescendantAdded，
    -- 一分钟后每个杀手挂着 60 个连接，之后每次新增部件跑 60 遍，越玩越卡。
    if killerHookBound[killer] then return end
    killerHookBound[killer] = true
    pcall(function()
        killer.DescendantAdded:Connect(function(d)
            if d:IsA("Animator") then hookOneAnimator(d, killer) end
        end)
    end)
end

-- 音效：只认 20 条 ID
local hookedSoundsG = setmetatable({}, {__mode = "k"})
local lastSoundAt = {}

local function onAnySound(s)
    if not Settings.AutoBlock or not Settings.SoundBlockIDs then return end
    local id = tostring(s.SoundId):match("%d+")
    if not id or not SOUND_BLOCK_IDS[id] then return end

    local now = tick()
    if now - (lastSoundAt[id] or 0) < 0.12 then return end
    lastSoundAt[id] = now

    local root = myRoot()
    local pos = soundWorldPos(s)
    local killer
    if pos then killer = nearestKillerNear(pos) end
    if not killer and root then killer = nearestKillerNear(root.Position) end
    if not killer then
        dbg("音效 " .. id .. " 命中但附近没有杀手")
        return
    end
    attackSignal(killer, "sound-id:" .. id)
end

local function hookAnySound(s)
    if hookedSoundsG[s] then return end
    hookedSoundsG[s] = true
    pcall(function()
        s.Played:Connect(function() onAnySound(s) end)
    end)
    pcall(function()
        s:GetPropertyChangedSignal("IsPlaying"):Connect(function()
            if s.IsPlaying then onAnySound(s) end
        end)
    end)
end

task.spawn(function()
    local desc = WS:GetDescendants()
    for i, d in ipairs(desc) do
        if d:IsA("Sound") then hookAnySound(d) end
        if i % 500 == 0 then task.wait() end
    end
    pcall(function()
        for _, d in ipairs(SoundService:GetDescendants()) do
            if d:IsA("Sound") then hookAnySound(d) end
        end
    end)
end)
WS.DescendantAdded:Connect(function(d)
    if d:IsA("Sound") then hookAnySound(d) end
end)
pcall(function()
    SoundService.DescendantAdded:Connect(function(d)
        if d:IsA("Sound") then hookAnySound(d) end
    end)
end)

-- 杀手模型：补数据库 + 挂 Animator
task.spawn(function()
    while task.wait(1) do
        local kf = getKillersFolder()
        if kf then
            for _, k in ipairs(kf:GetChildren()) do
                if k:IsA("Model") then
                    if not killerAnimIds[k] then pcall(buildKillerIds, k) end
                    -- 只在首次绑定；后续新增 Animator 由 DescendantAdded 负责，
                    -- 不必每秒把整个杀手模型的子物体再遍历一遍
                    if not killerHookBound[k] then pcall(hookKillerAnimators, k) end
                end
            end
        end
    end
end)

--========================= HDT 智能格挡（贴脸 + 锁视角） =========================
local HDT_BLOCK_ANIM_IDS = {
    ["95383833479364"]  = true,
    ["86551890639162"]  = true,
    ["111056888239218"] = true,
    ["86527493842168"]  = true,
    ["106071738324081"] = true,
    ["81352929123131"]  = true,
    ["96431411613186"]  = true,
    ["123500898537074"] = true,
    ["87965811631337"]  = true,
    ["75613466344402"]  = true,
}
local HDT_LOOSE_IDS = {
    ["72722244508749"] = true, ["96959123077498"] = true, ["95802026624883"] = true,
    ["140671644163156"] = true, ["100926346851492"] = true,
    ["114506382930939"] = true, ["127245564598429"] = true, ["99829427721752"] = true,
    ["138938529389204"] = true, ["111647315359080"] = true, ["92567970681901"] = true,
    ["124269076578545"] = true, ["94958041603347"] = true, ["109667959938617"] = true,
    ["130958529065375"] = true, ["118298475669935"] = true, ["126830014841198"] = true,
    ["126355327951215"] = true, ["121086746534252"] = true, ["18885909645"] = true,
    ["72182155407310"] = true, ["82605295530067"] = true, ["138407964761603"] = true,
    ["133292581373127"] = true, ["116427323741607"] = true, ["90970641235403"] = true,
    ["87716278630738"] = true, ["82036084568393"] = true, ["102517104852347"] = true,
    ["127040663332045"] = true,
}
local BLOCK_NAME_BAD = { "break", "breakblock", "blockbreak", "unblock", "blocked", "blockhit" }

local function isBlockAnim(id, name)
    if id and HDT_BLOCK_ANIM_IDS[id] then return true end
    if not Settings.HDTLoose then return false end
    if id and HDT_LOOSE_IDS[id] then return true end
    if type(name) == "string" then
        local n = name:lower()
        if n:find("block", 1, true) then
            for _, bad in ipairs(BLOCK_NAME_BAD) do
                if n:find(bad, 1, true) then return false end
            end
            return true
        end
    end
    return false
end

local hdt = { active = false, target = nil, untilT = 0, conn = nil, bv = nil, saved = nil, lastStart = 0, lastDamage = 0 }

local function stopHDT()
    if hdt.conn then pcall(function() hdt.conn:Disconnect() end) end
    hdt.conn = nil
    if hdt.bv then pcall(function() hdt.bv:Destroy() end) end
    hdt.bv = nil
    if hdt.saved then
        local hum = myHumanoid()
        if hum then
            pcall(function()
                hum.WalkSpeed = hdt.saved.walk
                hum.JumpPower = hdt.saved.jump
                hum.AutoRotate = true
            end)
        end
        hdt.saved = nil
    end
    hdt.active = false
    hdt.target = nil
end

local function beginHDT(target)
    if hdt.active or not target or not target.Parent then return end
    local root, hum = myRoot(), myHumanoid()
    local tr = target:FindFirstChild("HumanoidRootPart")
    if not (root and hum and tr) then return end

    hdt.active = true
    hdt.target = target

    -- 触发瞬间立刻面向杀手
    local t0 = target:FindFirstChild("HumanoidRootPart")
    if t0 then
        local mp0 = root.Position
        local tp0 = t0.Position
        if Vector3.new(tp0.X - mp0.X, 0, tp0.Z - mp0.Z).Magnitude > 0.1 then
            root.CFrame = CFrame.lookAt(mp0, Vector3.new(tp0.X, mp0.Y, tp0.Z))
        end
    end
    local dur = math.max(Settings.HDTHold or 1.5, 0.3)
    hdt.untilT = tick() + dur
    hdt.saved = { walk = hum.WalkSpeed, jump = hum.JumpPower }
    hum.WalkSpeed = 0
    hum.JumpPower = 0
    hum.AutoRotate = false

    local bv = Instance.new("BodyVelocity")
    bv.Name = "TURN_HDT"
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = Vector3.zero
    bv.Parent = root
    hdt.bv = bv

    local startY = root.Position.Y
    local started = tick()

    hdt.conn = RunService.RenderStepped:Connect(function()
        if not hdt.active then return end
        local ok = pcall(function()
            local r = myRoot()
            if not r then stopHDT() return end
            local t = target.Parent and target:FindFirstChild("HumanoidRootPart")
            if not t then stopHDT() return end
            if tick() > hdt.untilT then stopHDT() return end

            local mp, tp = r.Position, t.Position
            local to = Vector3.new(tp.X - mp.X, 0, tp.Z - mp.Z)
            local dist = to.Magnitude
            if dist <= 1.5 then stopHDT() return end

            local dir = to.Unit
            local base = math.max(tonumber(Settings.HDTDash) or 8, 6)
            local el = tick() - started
            local speed = base * (0.5 + 0.5 * math.clamp(el / 0.15, 0, 1))
            if dist < 8 then
                speed = speed * math.clamp((dist - 1.5) / 6.5, 0.3, 1)
            end
            if hdt.bv and hdt.bv.Parent then
                hdt.bv.Velocity = Vector3.new(dir.X * speed, 0, dir.Z * speed)
            end

            r.CFrame = CFrame.lookAt(mp, Vector3.new(tp.X, mp.Y, tp.Z))
            local yd = math.abs(r.Position.Y - startY)
            if yd > 1.5 then
                local rot = r.CFrame - r.CFrame.Position
                r.CFrame = CFrame.new(r.Position.X, startY, r.Position.Z) * rot
            end
        end)
        if not ok then stopHDT() end
    end)

    task.delay(dur + 0.2, function()
        if hdt.active then stopHDT() end
    end)
end

local function startHDTNear()
  -- ===== JM 第 4/6 段 · 接上一段末尾 =====
    if not Settings.HDT then return end
    local k = nearestKillerModel(Settings.HDTRange)
    if k then
        hdt.lastStart = tick()
        beginHDT(k)
    end
end
HOOK.hdtStartNear = startHDTNear

-- 点 Block 按钮 → 贴脸
task.spawn(function()
    while true do
        pcall(function()
            local btn = getAbilityButton("Block")
            if btn and not btn:GetAttribute("TURN_HDTBtn") then
                btn:SetAttribute("TURN_HDTBtn", true)
                btn.MouseButton1Down:Connect(function()
                    if not Settings.HDT or hdt.active then return end
                    -- 自动格挡自己发的点击不触发贴脸，只有手动按才贴
                    if tick() < hdtSuppressUntil then return end
                    startHDTNear()
                end)
            end
        end)
        task.wait(1)
    end
end)

-- 自己的格挡动画 → 贴脸
task.spawn(function()
    while true do
        pcall(function()
            local hum = myHumanoid()
            local anim = hum and hum:FindFirstChildOfClass("Animator")
            if not anim or anim:GetAttribute("TURN_HDTBound") then return end
            anim:SetAttribute("TURN_HDTBound", true)
            if hum then
                local prev = hum.Health
                hum.HealthChanged:Connect(function(n)
                    if n < prev then hdt.lastDamage = tick() end
                    prev = n
                end)
            end
            anim.AnimationPlayed:Connect(function(track)
                if not Settings.HDT or hdt.active then return end
                if tick() - hdt.lastDamage < 0.2 then return end
                if tick() < hdtSuppressUntil then return end
                if tick() - hdt.lastStart < 1.5 then return end
                local aid, nm = nil, ""
                pcall(function()
                    aid = tostring(track.Animation and track.Animation.AnimationId or ""):match("%d+")
                    nm = track.Animation and tostring(track.Animation.Name) or ""
                end)
                if not isBlockAnim(aid, nm) then return end
                local tp = 0
                pcall(function() tp = track.TimePosition or 0 end)
                if tp > 0.25 then return end
                if Settings.Debug then print(string.format("[TURN] HDT 触发: %s %s", tostring(aid), nm)) end
                startHDTNear()
            end)
        end)
        task.wait(2)
    end
end)

-- 兜底：Idle 时恢复 AutoRotate
task.spawn(function()
    while task.wait(0.5) do
        if hdt.active then continue end
        if tick() <= aimEndTime then continue end
        local hum = myHumanoid()
        if hum and hum.AutoRotate == false then pcall(function() hum.AutoRotate = true end) end
    end
end)

--========================= 杀手端：自动狂暴 =========================
local KILLER_RAGE_ANIM_IDS = {
    ["108025753034278"] = true,
    ["73234898364890"] = true,
}
local rageLastFire = 0

local function findRageButton()
    local mainUI = PlayerGui:FindFirstChild("MainUI")
    local ac = mainUI and mainUI:FindFirstChild("AbilityContainer", true)
    if not ac then return nil end
    for _, n in ipairs({ "RagingPace", "Raging", "Rage", "Berserk", "Frenzy", "Enrage", "Madness" }) do
        local b = ac:FindFirstChild(n, true)
        if b and b:IsA("GuiButton") then return b end
    end
    for _, d in ipairs(ac:GetDescendants()) do
        if d:IsA("GuiButton") then
            local n = string.lower(tostring(d.Name))
            if n:find("rage", 1, true) or n:find("berserk", 1, true) or n:find("frenzy", 1, true) then
                return d
            end
        end
    end
    return nil
end

local function rageReady()
    local btn = findRageButton()
    if not btn then return true end
    local cd = btn:FindFirstChild("CooldownTime", true)
    if cd and cd:IsA("TextLabel") then
        local t = tostring(cd.Text)
        if t ~= "" and t ~= "0" and t ~= "0.0" and (tonumber(t) or 0) ~= 0 then return false end
    end
    return true
end

local function survivorsAttacking(range)
    local root = myRoot()
    if not root then return false end
    local folder = getSurvivorsFolder()
    if not folder then return false end
    for _, s in ipairs(folder:GetChildren()) do
        if s:IsA("Model") then
            local sr = s:FindFirstChild("HumanoidRootPart")
            if sr and (sr.Position - root.Position).Magnitude <= range then
                local h = s:FindFirstChildOfClass("Humanoid")
                local anim = h and h:FindFirstChildOfClass("Animator")
                if anim then
                    for _, t in ipairs(anim:GetPlayingAnimationTracks()) do
                        local aid
                        pcall(function()
                            aid = tostring(t.Animation and t.Animation.AnimationId or ""):match("%d+")
                        end)
                        local tp = 0
                        pcall(function() tp = t.TimePosition or 0 end)
                        if aid and KILLER_RAGE_ANIM_IDS[aid] and tp < 0.45 then return true end
                    end
                end
            end
        end
    end
    return false
end

task.spawn(function()
    while task.wait(0.1) do
        pcall(function()
            if not Settings.KillerRage or not _G.TURN_AmKiller then return end
            if tick() - rageLastFire < 2 then return end
            if not rageReady() then return end
            if not survivorsAttacking(Settings.KillerRageRange) then return end
            if (Settings.KillerRageDelay or 0) > 0 then task.wait(Settings.KillerRageDelay) end
            if not Settings.KillerRage then return end
            rageLastFire = tick()
            local btn = findRageButton()
            if btn and FireSignal then
                pcall(function()
                    FireSignal(btn.MouseButton1Down)
                    FireSignal(btn.MouseButton1Click)
                end)
                return
            end
            fireAbility("RagingPace")
        end)
    end
end)

--========================= HUD 格挡按钮（克隆游戏按钮，可点） =========================
local hud = { inst = nil, last = 0 }

local function hudTint()
    local btn = hud.inst
    if not btn or not btn.Parent then return end
    local col = Settings.AutoBlock and Color3.fromRGB(0, 255, 60) or Color3.fromRGB(255, 0, 0)
    pcall(function()
        if btn:IsA("ImageButton") or btn:IsA("ImageLabel") then btn.ImageColor3 = col end
    end)
    for _, d in ipairs(btn:GetDescendants()) do
        if d:IsA("ImageLabel") or d:IsA("ImageButton") then
            pcall(function() d.ImageColor3 = col end)
        elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then
            pcall(function() d.BackgroundColor3 = col end)
        end
    end
end

local function hudToggle()
    if tick() - hud.last < 0.3 then return end
    hud.last = tick()
    Settings.AutoBlock = not Settings.AutoBlock
    if HOOK.setAutoBlock then pcall(HOOK.setAutoBlock, Settings.AutoBlock) end
    hudTint()
end

local hudBound = setmetatable({}, {__mode = "k"})

local function hudBind(clone)
    if hudBound[clone] then return end
    hudBound[clone] = true

    -- 每次绑定都重建点击层：脚本重载后旧连接已失效，旧层会吃点击
    local old = clone:FindFirstChild("TURN_ClickCatcher")
    if old then pcall(function() old:Destroy() end) end

    local catcher = Instance.new("TextButton")
    catcher.Name = "TURN_ClickCatcher"
    catcher.Size = UDim2.fromScale(1, 1)
    catcher.BackgroundTransparency = 1
    catcher.Text = ""
    catcher.ZIndex = 1000
    catcher.Selectable = false
    catcher.Active = true
    catcher.AutoButtonColor = false
    catcher.Parent = clone
    catcher.MouseButton1Click:Connect(hudToggle)

    if clone:IsA("GuiButton") then
        pcall(function() clone.MouseButton1Click:Connect(hudToggle) end)
    end
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("GuiButton") and d.Name ~= "TURN_ClickCatcher" then
            pcall(function() d.MouseButton1Click:Connect(hudToggle) end)
        end
    end
end

task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if not Settings.HUDButton then
                if hud.inst and hud.inst.Parent then hud.inst:Destroy() end
                hud.inst = nil
                return
            end

            local mainUI = PlayerGui:FindFirstChild("MainUI")
            local container = mainUI and mainUI:FindFirstChild("AbilityContainer", true)
            if not container then return end
            local src = container:FindFirstChild("Block") or container:FindFirstChild("Clone")
            if not src then return end

            if not (hud.inst and hud.inst.Parent) then
                local existing = container:FindFirstChild("TURN_BlockHUD")
                if existing then
                    hud.inst = existing
                    hudBind(existing)
                else
                    local clone = src:Clone()
                    clone.Name = "TURN_BlockHUD"
                    pcall(function() clone.LayoutOrder = 4 end)
                    for _, d in ipairs(clone:GetDescendants()) do
                        if d:IsA("TextLabel") or d:IsA("TextButton") then
                            local t = string.lower(tostring(d.Text))
                            if t:find("block") or t:find("parry") or t:find("clone") then
                                d.Text = ""
                                d.Visible = false
                            end
                        end
                        if d:IsA("GuiObject") then pcall(function() d.Active = true end) end
                    end
                    pcall(function() clone.Parent = container end)
                    hud.inst = clone
                    hudBind(clone)
                end
            end

            hudTint()
        end)
    end
end)

--========================= 自动发电机 =========================
local GenState = { Solving = false, LastEnd = -math.huge }

local function puzzleOpen()
    return PlayerGui:FindFirstChild("PuzzleUI") ~= nil
end

task.spawn(function()
    while task.wait(0.25) do
        pcall(function()
            if not Settings.AutoGen or GenState.Solving then return end
            if tick() - GenState.LastEnd < 2 then return end
            if not puzzleOpen() then return end

            local root = myRoot()
            local map = getGameMap()
            if not (root and map) then return end

            for _, gen in ipairs(map:GetChildren()) do
                if gen:IsA("Model") and gen.Name:find("Generator") and gen:FindFirstChild("Main") then
                    if (gen.Main.Position - root.Position).Magnitude < 6.7 then
                        GenState.Solving = true
                        task.spawn(function()
                            pcall(function()
                                local remotes = gen:FindFirstChild("Remotes")
                                local progress = gen:FindFirstChild("Progress")
                                local re = remotes and remotes:FindFirstChildOfClass("RemoteEvent")
                                if not re then return end

                                local lastProgress = progress and progress.Value or 0
                                local stalled = 0

                                while Settings.AutoGen and gen.Parent and puzzleOpen() do
                                    if progress and progress.Value >= 100 then break end
                                    local cd = Settings.GenCooldown
                                    if not isNearPlayers(32) and Settings.SpeedUpCD then
                                        cd = math.max(1, Settings.GenCooldown * 0.5)
                                    end
                                    task.wait(cd + math.random() * 0.2 - 0.1)
                                    if not Settings.AutoGen or not gen.Parent or not puzzleOpen() then break end
                                    pcall(function() re:FireServer() end)

                                    if progress then
                                        if progress.Value > lastProgress then
                                            lastProgress = progress.Value
                                            stalled = 0
                                        else
                                            stalled = stalled + 1
                                            if stalled >= 8 then
                                                if Settings.Debug then warn("[TURN] 发电机进度不动，暂停本次") end
                                                break
                                            end
                                        end
                                    end
                                end
                            end)
                            GenState.LastEnd = tick()
                            GenState.Solving = false
                        end)
                        break
                    end
                end
            end
        end)
    end
end)

--========================= AutoEscape（Nosferatu 钩子） =========================
task.spawn(function()
    local activeQTE = setmetatable({}, {__mode="k"})
    while task.wait(0.1) do
        if not Settings.AutoEscape then continue end
        local temp = PlayerGui:FindFirstChild("TemporaryUI")
        if not temp then continue end
        for _, ui in ipairs(temp:GetChildren()) do
            if ui.Name:upper() == "QTE" and ui:FindFirstChildOfClass("UIAspectRatioConstraint") and not activeQTE[ui] then
                activeQTE[ui] = true
                task.spawn(function()
                    while ui and ui.Visible and Settings.AutoEscape do
                        local cd = Settings.EscapeCooldown
                        task.wait(cd * (0.8 + math.random() * 0.4))
                        if not ui or not ui.Visible or not Settings.AutoEscape then break end
                        local killers = getKillersFolder()
                        if killers then
                            for _, k in ipairs(killers:GetChildren()) do
                                if k.Name:lower() == "nosferatu" then
                                    local p = Players:GetPlayerFromCharacter(k)
                                    local re = ensureRemote()
                                    if p and re then
                                        pcall(function() re:FireServer(p.Name .. "NosHookQTE", {true}) end)
                                    end
                                end
                            end
                        end
                    end
                end)
            end
        end
    end
end)

--========================= AutoDisarm（Azure 陷阱） =========================
if hasHook and hasRequire then
    task.spawn(function()
        local hooked = false
        local hookfunction = rawget(_G, "hookfunction")
        local startedAt = tick()
        while not hooked and tick() - startedAt < 20 do
            local assets = RS:FindFirstChild("Assets")
            local killers = assets and assets:FindFirstChild("Killers")
            local azure = killers and (killers:FindFirstChild("Azure") or killers:FindFirstChild("!Azure"))
            local qte = azure and azure:FindFirstChild("cl_ConstructQTE", true)
            if qte then
                local ok, module = pcall(require, qte)
                if ok and type(module) == "table" and type(module.new) == "function" then
                    local orig
                    orig = hookfunction(module.new, function(self, ...)
                        local obj = orig(self, ...)
                        task.delay(0.05, function()
                            if type(obj) == "table" and type(obj.AddProgress) == "function" then
                                if Settings.AutoDisarm then pcall(function() obj:AddProgress(100) end) end
                            end
                        end)
                        return obj
                    end)
                    if type(orig) == "function" then hooked = true end
                end
            end
            if not hooked then task.wait(0.5) end
        end
    end)
end

--========================= AutoPickup =========================
task.spawn(function()
    while task.wait(0.5) do
        if not Settings.AutoPickup then continue end
        local root = myRoot()
        if not root then continue end
        local ingame = getInGame()
        if not ingame then continue end
        for _, tool in ipairs(ingame:GetDescendants()) do
            if tool:IsA("Tool") and not (tool.Parent and tool.Parent:FindFirstChildOfClass("Humanoid")) then
                local prompt = tool:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then
                    local params = OverlapParams.new()
                    params.FilterType = Enum.RaycastFilterType.Include or Enum.RaycastFilterType.Whitelist
                    params.FilterDescendantsInstances = {tool}
                    local ok, hits = pcall(function() return WS:GetPartBoundsInRadius(root.Position, 4.5, params) end)
                    if ok and hits and #hits > 0 then
                        pcall(function()
                            if fireproximityprompt then fireproximityprompt(prompt)
                            else prompt:InputHoldBegin(); prompt:InputHoldEnd() end
                        end)
                    end
                end
            end
        end
    end
end)

--========================= John Doe 修复 =========================
task.spawn(function()
    while task.wait(0.4) do
        if not (Settings.JDTrail or Settings.DisableFootprints or Settings.SmallerSpike) then continue end
        local ingame = getInGame()
        if not ingame then continue end
        for _, child in ipairs(ingame:GetChildren()) do
            if Settings.JDTrail and child.Name:find("JohnDoeTrail") then
                for _, p in ipairs(child:GetChildren()) do
                    if p:IsA("BasePart") then p.CanTouch = false end
                end
            end
            if Settings.DisableFootprints and child.Name:find("Shadows") then
                for _, p in ipairs(child:GetChildren()) do
                    if p:IsA("BasePart") then p.CanTouch = false end
                end
            end
            if Settings.SmallerSpike and child.Name == "SpikeCollision" and child:IsA("BasePart") then
                child.Size = Vector3.new(11, 3.5, 3.5)
                child.Shape = Enum.PartType.Cylinder
            end
        end
    end
end)

--========================= Noli =========================
local NoliConfig = nil
task.spawn(function()
    local assets = RS:FindFirstChild("Assets")
    local killers = assets and assets:FindFirstChild("Killers")
    local noli = killers and (killers:FindFirstChild("Noli") or killers:FindFirstChild("!Noli"))
    local cfg = noli and noli:FindFirstChild("Config", true)
    if cfg then
        local ok, data = pcall(require, cfg)
        if ok and type(data) == "table" then NoliConfig = data end
    end
end)

local function applyNoliConfig()
    if not NoliConfig then return false end
    local entries = {
        {Name = "InitialTurnDuration", V = 0.005, D = 1.5},
        {Name = "TurnSpeed", V = 10000, D = 1},
        {Name = "InitialTurnMult", V = 1000, D = 6.6},
    }
    local seen = {}
    local function search(tbl)
        if seen[tbl] then return end
        seen[tbl] = true
        for k, v in pairs(tbl) do
            if type(k) == "string" then
                for _, e in ipairs(entries) do
                    if k:find(e.Name) and not k:find(e.Name .. "OG") then
                        if not tbl[e.Name .. "OG"] then tbl[e.Name .. "OG"] = tbl[k] end
                        tbl[k] = Settings.NoliControl and e.V or tbl[e.Name .. "OG"]
                    end
                end
            end
            if type(v) == "table" then search(v) end
        end
    end
    search(NoliConfig)
    return true
end

task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if Settings.DisableNoliNPC then
                local kf = getKillersFolder()
                if kf then
                    for _, k in ipairs(kf:GetChildren()) do
                        if k.Name:lower() == "noli" and not Players:GetPlayerFromCharacter(k) then
                            k.Parent = Lighting
                            pcall(function() k:PivotTo(k:GetPivot() * CFrame.new(0, -100, 0)) end)
                        end
                    end
                end
            end
            if Settings.NoliFakeSound then
                local themes = WS:FindFirstChild("Themes")
                if themes then
                    for _, s in ipairs(themes:GetChildren()) do
                        if s:IsA("Sound") and s.Name:find("FakeLayer") then s:Destroy() end
                    end
                end
            end
            if Settings.NoliTimerFix then
                local tv = safeFind(RS, "RoundTimer")
                if tv then
                    local timeLeft = tv:GetAttribute("TimeLeft")
                    local rTimer = PlayerGui:FindFirstChild("RoundTimer")
                    local ui = rTimer and rTimer:FindFirstChild("Time", true)
                    if timeLeft and ui then
                        ui.Text = string.format("%d:%02d", math.floor(timeLeft / 60), math.floor(timeLeft % 60))
                    end
                end
            end
        end)
    end
end)

--========================= ControllableDash =========================
task.spawn(function()
    local function hookChar(char)
        local root = char:WaitForChild("HumanoidRootPart", 5)
        if not root then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        root.ChildAdded:Connect(function(c)
            if c:IsA("LinearVelocity") and Settings.ControllableDash and char.Name:lower():find("lkid") then
                local mag = c.LineDirection.Magnitude
                local function update()
                    if Settings.ControllableDash and hum.MoveDirection ~= Vector3.zero then
                        c.LineDirection = c.LineDirection:Lerp(hum.MoveDirection * mag, 0.1)
                    end
                end
                hum:GetPropertyChangedSignal("MoveDirection"):Connect(update)
            end
        end)
    end
    if LP.Character then hookChar(LP.Character) end
    LP.CharacterAdded:Connect(hookChar)
end)

--========================= EnableOverride（发电机网格） =========================
task.spawn(function()
    if not hasRequire then return end
    local mg = RS:FindFirstChild("Minigames", true)
    local flow = mg and (mg:FindFirstChild("FlowGame", true) or mg:FindFirstChild("FlowBoard"))
    if not flow then return end
    local ok, module = pcall(require, flow)
    if not ok or type(module) ~= "table" or type(module.new) ~= "function" then return end
    local orig = module.new
    module.new = function(...)
        local args = { ... }
        if Settings.EnableOverride and (type(args[2]) == "number" or not args[2]) then
            args[2] = Settings.GridSize
        end
        return orig(table.unpack(args))
    end
end)

--========================= ESP =========================
local espCache = {}

local GEN_ICONS = {
    ConnectServerMinigame = 99080479259815,
    GearServerMinigame    = 81454811776080,
    FlowServerMinigame    = 110241164394153,
    LockServerMinigame    = 108612249774904,
}

local function removeESP(obj)
    local d = espCache[obj]
    if not d then return end
    pcall(function() if d.hl then d.hl:Destroy() end end)
    pcall(function() if d.bb then d.bb:Destroy() end end)
    espCache[obj] = nil
end

local function createESP(obj, color, textFunc, iconId)
    if not obj or not obj.Parent then return end
    local d = espCache[obj]
    if d then
        if d.hl then d.hl.FillColor = color; d.hl.OutlineColor = color end
        if d.lbl then
            d.lbl.TextColor3 = color
            local now = tick()
            if textFunc and now - (d.textAt or 0) > 0.3 then
                d.textAt = now
        -- ===== JM 第 5/6 段 · 接上一段末尾 =====
                local ok, txt = pcall(textFunc)
                if ok and txt ~= d.lbl.Text then d.lbl.Text = txt end
            end
            if d.bb then d.bb.Enabled = Settings.ShowText end
        end
        if d.img then
            if iconId then
                d.img.Image = "rbxassetid://" .. tostring(iconId)
                d.img.Visible = true
                d.img.ImageColor3 = color
            else
                d.img.Visible = false
            end
        end
        return
    end

    local hl = Instance.new("Highlight")
    hl.Name = "TURN_ESP"
    hl.Adornee = obj
    hl.FillColor = color
    hl.FillTransparency = 0.5
    hl.OutlineColor = color
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = obj

    local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
        or obj:FindFirstChild("Main") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
    local bb, lbl, img
    if root then
        bb = Instance.new("BillboardGui")
        bb.Name = "TURN_ESPText"
        bb.Adornee = root
        bb.Size = UDim2.new(0, 200, 0, 34)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Enabled = Settings.ShowText

        lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = color
        lbl.TextStrokeTransparency = 0
        lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 14
        lbl.Text = textFunc and textFunc() or obj.Name
        lbl.Parent = bb

        img = Instance.new("ImageLabel")
        img.Size = UDim2.new(0, 28, 0, 28)
        img.Position = UDim2.new(0.5, -14, 1, -6)
        img.BackgroundTransparency = 1
        img.ImageColor3 = color
        img.Visible = false
        img.Parent = bb

        bb.Parent = root
    end

    espCache[obj] = { hl = hl, bb = bb, lbl = lbl, img = img }
end

-- 某对象是否属于玩家角色（用于给名字/血量/距离）
local function charInfo(m)
    local hum = m:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end
    local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")
    local dist = 0
    local myr = myRoot()
    if root and myr then dist = math.floor((root.Position - myr.Position).Magnitude) end
    return hum, dist
end

local function espTick()
    if not Settings.ESP and not Settings.GlobalHighlight then
        for obj in pairs(espCache) do removeESP(obj) end
        return
    end

    local active = {}
    local pf = WS:FindFirstChild("Players")
    local myr = myRoot()
    local my = myChar()

    local function consider(m, isKiller)
        if not m or m == my then return end
        local hum = m:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            removeESP(m)
            return
        end
        local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")
        local dist = 0
        if root and myr then dist = math.floor((root.Position - myr.Position).Magnitude) end
        local function label()
            local t = m.Name
            if Settings.ShowHP then t = t .. string.format(" HP:%d", math.floor(hum.Health)) end
            if Settings.ESPDistance then t = t .. string.format(" [%dm]", dist) end
            return t
        end
        if isKiller then
            if Settings.ESPKiller then
                active[m] = { c = Settings.KillerColor, t = label }
            elseif Settings.GlobalHighlight then
                active[m] = { c = Settings.GlobalHLColor, t = label }
            end
        else
            if Settings.ESPSurvivor then
                active[m] = { c = Settings.SurvivorColor, t = label }
            elseif Settings.GlobalHighlight then
                active[m] = { c = Settings.GlobalHLColor, t = label }
            end
        end
    end

    local kf = pf and pf:FindFirstChild("Killers")
    local sf = pf and pf:FindFirstChild("Survivors")
    if kf then
        for _, m in ipairs(kf:GetChildren()) do
            if m:IsA("Model") then consider(m, true) end
        end
    end
    if sf then
        for _, m in ipairs(sf:GetChildren()) do
            if m:IsA("Model") then consider(m, false) end
        end
    end
    if pf then
        for _, m in ipairs(pf:GetChildren()) do
            if m:IsA("Model") and m ~= my and m.Parent == pf and not (kf and m:IsDescendantOf(kf)) and not (sf and m:IsDescendantOf(sf)) then
                if m:FindFirstChildOfClass("Humanoid") then
                    local isKiller = m:GetAttribute("IsKiller") == true
                        or m:GetAttribute("Username") ~= nil
                        or m:GetAttribute("SkinName") ~= nil
                    consider(m, isKiller)
                end
            end
        end
    end

        -- 发电机
        if Settings.ESPGenerator or Settings.GlobalHighlight then
            local map = getGameMap()
            if map then
                for _, g in ipairs(map:GetChildren()) do
                    if g:IsA("Model") and g.Name:find("Generator") then
                        local progress = g:FindFirstChild("Progress")
                        local done = progress and progress.Value >= 100
                        local hide = Settings.GenHideDone and Settings.ESPGenerator and done
                        if not hide then
                            local isCat = Settings.ESPGenerator
                            local puzzle = g:GetAttribute("Puzzle")
                            local icon = (Settings.GenPuzzleIcon and puzzle) and GEN_ICONS[puzzle] or nil
                            active[g] = {
                                c = isCat and Settings.GenColor or Settings.GlobalHLColor,
                                icon = icon,
                                t = function()
                                    local p = progress and progress.Value or 0
                                    local main = g:FindFirstChild("Main")
                                    local d2 = 0
                                    if main and myr then d2 = math.floor((main.Position - myr.Position).Magnitude) end
                                    local t = string.format("发电机 %d%%", p)
                                    if Settings.ESPDistance then t = t .. string.format(" [%dm]", d2) end
                                    return t
                                end,
                            }
                        end
                    end
                end
            end
        end

        -- 物品
        if Settings.ESPItem or Settings.GlobalHighlight then
            local ingame = getInGame()
            if ingame then
                for _, t in ipairs(ingame:GetDescendants()) do
                    if t:IsA("Tool") and not (t.Parent and t.Parent:FindFirstChildOfClass("Humanoid")) then
                        local isCat = Settings.ESPItem
                        active[t] = {
                            c = isCat and Settings.ItemColor or Settings.GlobalHLColor,
                            t = function() return (isCat and "物品: " or "") .. t.Name end,
                        }
                    end
                end
            end
        end

        -- 其他实体
        if Settings.ESPOther then
            local ingame = getInGame()
            if ingame then
                local SPECIAL = {
                    VineModel = "藤蔓", GroundBulbModel = "灯泡", SubspaceTripmine = "地雷",
                    PizzaDeliveryRig = "NPC", TaphTripwire = "电线",
                    BuildermanDispenser = "贩卖机", BuildermanSentry = "哨兵",
                    Document = "文件", Gear = "齿轮",
                }
                for _, v in ipairs(ingame:GetChildren()) do
                    if v:IsA("Model") then
                        for key, label in pairs(SPECIAL) do
                            if v.Name:find(key) then
                                active[v] = { c = Settings.OtherColor, t = function() return label end }
                                break
                            end
                        end
                    end
                end
            end
        end

    for obj, data in pairs(active) do
        pcall(function() createESP(obj, data.c, data.t, data.icon) end)
    end
    for obj in pairs(espCache) do
        if not active[obj] or not obj.Parent then removeESP(obj) end
    end
end

task.spawn(function()
    while task.wait(0.1) do
        local ok, err = pcall(espTick)
        if not ok then warn("[TURN] ESP 出错: " .. tostring(err)) end
    end
end)

--========================= 画面：全滤镜 / 提亮 =========================
local savedLight = nil

local function saveLight()
    if savedLight then return end
    savedLight = {
        Brightness = Lighting.Brightness,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        GlobalShadows = Lighting.GlobalShadows,
        EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
        ExposureCompensation = Lighting.ExposureCompensation,
        FogEnd = Lighting.FogEnd,
        ClockTime = Lighting.ClockTime,
    }
end

local function applyFullbright()
    saveLight()
    Lighting.Brightness = 3
    Lighting.Ambient = Color3.fromRGB(200, 200, 200)
    Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
    Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 1
    Lighting.ExposureCompensation = 1
    Lighting.ClockTime = 14
    if Lighting.FogEnd < 100000 then Lighting.FogEnd = 100000 end
end

local function restoreLight()
    if not savedLight then return end
    pcall(function()
        Lighting.Brightness = savedLight.Brightness
        Lighting.Ambient = savedLight.Ambient
        Lighting.OutdoorAmbient = savedLight.OutdoorAmbient
        Lighting.GlobalShadows = savedLight.GlobalShadows
        Lighting.EnvironmentDiffuseScale = savedLight.EnvironmentDiffuseScale
        Lighting.ExposureCompensation = savedLight.ExposureCompensation
        Lighting.FogEnd = savedLight.FogEnd
        Lighting.ClockTime = savedLight.ClockTime
    end)
    savedLight = nil
end

task.spawn(function()
    while task.wait(0.5) do
        if Settings.Fullbright then pcall(applyFullbright) else pcall(restoreLight) end
    end
end)

task.spawn(function()
    while task.wait(0.2) do
        if not Settings.NoFilters then continue end
        pcall(function()
            local roots = { Lighting }
            local cam = WS.CurrentCamera
            if cam then table.insert(roots, cam) end
            for _, root in ipairs(roots) do
                for _, obj in ipairs(root:GetDescendants()) do
                    if (obj:IsA("PostEffect") or obj:IsA("Atmosphere")) and obj.Enabled ~= false then
                        obj.Enabled = false
                    end
                end
            end
            if Lighting.FogEnd < 100000 then Lighting.FogEnd = 100000 end
        end)
    end
end)

task.spawn(function()
    while task.wait(0.4) do
        pcall(function()
            if Settings.HideInjury then
                local temp = PlayerGui:FindFirstChild("TemporaryUI")
                if temp then
                    for _, v in ipairs(temp:GetDescendants()) do
                        if (v.Name == "redFlash" or v.Name == "injuredVignette") and v:IsA("GuiObject") then
                            v.Visible = false
                        end
                    end
                end
                local hd = Lighting:FindFirstChild("HealthDesaturation")
                if hd then hd.Enabled = false end
            end
            if Settings.DisableBlindness then
                for _, v in ipairs(Lighting:GetDescendants()) do
                    if v:IsA("BlurEffect") and (v.Name:find("Blind") or v.Name == "BlindnessBlur") then
                        v.Enabled = false
                    end
                end
            end
        end)
    end
end)

--========================= FPS + Ping =========================
local FPS = { enabled = false, gui = nil, conn = nil, frames = 0, elapsed = 0, label = nil }

local function buildFPSGui()
    FPS.gui = Instance.new("ScreenGui")
    FPS.gui.Name = "TURN_FPSPing"
    FPS.gui.ResetOnSpawn = false
    FPS.gui.IgnoreGuiInset = true
    FPS.gui.DisplayOrder = 999998
    FPS.gui.Parent = PlayerGui

    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(1, 0)
    f.Position = UDim2.new(1, -2, 0, -1)
    f.Size = UDim2.fromOffset(122, 22)
    f.BackgroundColor3 = Color3.fromRGB(15, 30, 20)
    f.BackgroundTransparency = 0.15
    f.BorderSizePixel = 0
    f.Parent = FPS.gui
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = f

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -4, 1, 0)
    lbl.Position = UDim2.fromOffset(4, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(80, 255, 130)
    lbl.Text = "FPS: -- | PING: -- ms"
    lbl.Parent = f
    FPS.label = lbl
end

local function setFPSPing(v)
    if v then
        FPS.enabled = true
        if not FPS.gui or not FPS.gui.Parent then buildFPSGui() end
        FPS.gui.Enabled = true
        FPS.frames, FPS.elapsed = 0, 0
        if not FPS.conn then
            FPS.conn = RunService.RenderStepped:Connect(function(dt)
                if not FPS.enabled then return end
                FPS.frames = FPS.frames + 1
                FPS.elapsed = FPS.elapsed + dt
                if FPS.elapsed >= 1 then
                    local fps = math.floor(FPS.frames / FPS.elapsed + 0.5)
                    FPS.frames, FPS.elapsed = 0, 0
                    local ping = "--"
                    pcall(function()
                        local ns = Stats:FindFirstChild("Network")
                        local ssi = ns and ns:FindFirstChild("ServerStatsItem")
                        local dp = ssi and ssi:FindFirstChild("Data Ping")
                        if dp then ping = math.floor(dp:GetValue() + 0.5) end
                    end)
                    if FPS.label then
                        FPS.label.Text = "FPS: " .. fps .. " | PING: " .. ping .. " ms"
                    end
                end
            end)
        end
    else
        FPS.enabled = false
        if FPS.conn then pcall(function() FPS.conn:Disconnect() end); FPS.conn = nil end
        if FPS.gui and FPS.gui.Parent then FPS.gui.Enabled = false end
    end
end

--========================= 杂项：FOV / 聊天 / 设备 / 隐私 =========================
local function doSpoofDevice(val)
    if val == "Original" then
        local map = {Keyboard="PC", MouseButton1="PC", MouseButton2="PC", MouseMovement="PC", Touch="Mobile", Gamepad1="Console"}
        val = map[UIS:GetLastInputType().Name] or "PC"
    elseif val == "Nothing" then
        val = nil
    end
    local re = ensureRemote()
    if not re then return end
    pcall(function()
        re:FireServer("SetDevice", {val})
        re:FireServer("SetDevice", val)
    end)
end

task.spawn(function()
    pcall(function()
        LP:GetAttributeChangedSignal("Device"):Connect(function()
            if Settings.SpoofDevice ~= "Original" and Settings.SpoofDevice ~= "Nothing"
                and LP:GetAttribute("Device") ~= Settings.SpoofDevice then
                doSpoofDevice(Settings.SpoofDevice)
            end
        end)
    end)
    LP.CharacterAdded:Connect(function()
        task.wait(2)
        if Settings.SpoofDevice ~= "Original" then doSpoofDevice(Settings.SpoofDevice) end
    end)
end)

task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if Settings.ShowChat then
                local cfg = TCS:FindFirstChildOfClass("ChatWindowConfiguration")
                if cfg and not cfg.Enabled then cfg.Enabled = true end
            end
        end)
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            local cam = WS.CurrentCamera
            local pd = LP:FindFirstChild("PlayerData")
            local fovVal = pd and (pd:FindFirstChild("FieldOfView", true) or pd:FindFirstChild("FOV", true))
            if Settings.ExtendedFOV and Settings.ExtendedFOV ~= 70 then
                if cam and cam.FieldOfView ~= Settings.ExtendedFOV + 0 then
                    cam.FieldOfView = Settings.ExtendedFOV
                end
                if fovVal and fovVal.Value ~= Settings.ExtendedFOV then
                    pcall(function() fovVal.Value = Settings.ExtendedFOV end)
                end
            elseif fovVal and fovVal.Value ~= 70 then
                pcall(function() fovVal.Value = 70 end)
            end
        end)
    end
end)

local function handlePrivacy(p)
    if not p or p == LP then return end
    local pdata = p:FindFirstChild("PlayerData")
    local privacy = pdata and pdata:FindFirstChild("Privacy", true)
    if not privacy then return end
    for _, v in ipairs(privacy:GetChildren()) do
        if v:IsA("BoolValue") then
            if Settings.ShowPrivacy then v.Value = false end
        end
    end
end

task.spawn(function()
    Players.PlayerAdded:Connect(function(p) task.delay(2, handlePrivacy, p) end)
    task.wait(2)
    for _, p in ipairs(Players:GetPlayers()) do handlePrivacy(p) end
end)

--========================= 体力系统 =========================
local MainModule = nil

local function getMaxStamina()
    if not MainModule then return 100 end
    local maxS
    pcall(function() maxS = MainModule.MaxStamina end)
    if not maxS then pcall(function() maxS = rawget(MainModule, "MaxStamina") end) end
    return maxS or 100
end

local function forceStaminaFull()
    if not MainModule then return false end
    local maxS = getMaxStamina()
    local cur
    pcall(function() cur = MainModule.Stamina end)
    if cur and cur >= maxS - 0.01 then return true end
    pcall(function() rawset(MainModule, "Stamina", maxS) end)
    local sig
    pcall(function() sig = MainModule.StaminaChanged or rawget(MainModule, "StaminaChanged") end)
    if sig then
        pcall(function()
            if type(sig) == "function" then sig()
            elseif sig.Fire then sig:Fire()
            elseif sig.Event and sig.Event.Fire then sig.Event:Fire()
            end
        end)
    end
    return true
end

local function tryFindMainModule()
    if MainModule then return true end

    if hasRequire then
        local ok, res = pcall(function()
            return require(RS:WaitForChild("Systems", 2):WaitForChild("Character", 2):WaitForChild("Game", 2):WaitForChild("Sprinting", 2))
        end)
        if ok and type(res) == "table" and (rawget(res, "Stamina") ~= nil or rawget(res, "StaminaChanged") ~= nil) then
            MainModule = res
            return true
        end
    end

    if hasGetGC then
        local getgc = rawget(_G, "getgc")
        if getgc then
            local ok, gc = pcall(getgc, true)
            if ok and type(gc) == "table" then
                for _, obj in ipairs(gc) do
                    if type(obj) == "table" then
                        if rawget(obj, "Stamina") ~= nil and rawget(obj, "StaminaChanged") ~= nil then
                            MainModule = obj
                            return true
                        end
                    end
                end
            end
        end
    end

    for _, obj in ipairs(RS:GetDescendants()) do
        if obj:IsA("ModuleScript") and obj.Name:find("Sprint") then
            local ok, res = pcall(require, obj)
            if ok and type(res) == "table" and (rawget(res, "Stamina") ~= nil or rawget(res, "StaminaChanged") ~= nil) then
                MainModule = res
                return true
            end
        end
    end
    return false
end

local function hookStaminaMeta()
    if not MainModule then return end
    local getraw = rawget(_G, "getrawmetatable")
    local setro  = rawget(_G, "setreadonly")
    if not (getraw and setro) then return end
    local ok, mt = pcall(getraw, MainModule)
    if not ok or not mt then return end
    local oldNewIndex = rawget(mt, "__newindex")
    local oldIndex = rawget(mt, "__index")
    pcall(function()
        setro(mt, false)
        mt.__newindex = function(t, k, v)
            if k == "Stamina" and Settings.InfiniteStamina then
                rawset(t, k, getMaxStamina())
                return
            end
            if oldNewIndex then
                if pcall(oldNewIndex, t, k, v) then return end
            end
            rawset(t, k, v)
        end
        mt.__index = function(t, k)
            if k == "Stamina" and Settings.InfiniteStamina then
                return getMaxStamina()
            end
            if oldIndex then
                local ok2, res = pcall(oldIndex, t, k)
                if ok2 then return res end
            end
            return nil
        end
        setro(mt, true)
    end)
end

task.spawn(function()
    while task.wait(1) do
        if not MainModule then tryFindMainModule() end
        if MainModule then
            if not _G.TURN_StaminaHooked then
                _G.TURN_StaminaHooked = true
                pcall(hookStaminaMeta)
            end
            if Settings.InfiniteStamina then forceStaminaFull() end
        end
    end
end)

task.spawn(function()
    while task.wait(0.05) do
        if Settings.InfiniteStamina and MainModule then forceStaminaFull() end
    end
end)
-- ===== JM 第 6/6 段 · 接上一段末尾 =====

RunService.Heartbeat:Connect(function(dt)
    if Settings.InfiniteStamina and MainModule then
        forceStaminaFull()
        return
    end
    if not MainModule then return end
    local preset = Settings.StaminaPreset
    if preset == "Original" then return end
    local maxS = getMaxStamina()
    local cur
    pcall(function() cur = MainModule.Stamina end)
    if not maxS or not cur then return end
    if preset == "Realistic" then
        if cur < maxS * 0.8 then
            local add = maxS * 0.0025 * dt * 60
            pcall(function() rawset(MainModule, "Stamina", math.min(cur + add, maxS)) end)
        end
    elseif preset == "Semi-Realistic" then
        if cur < maxS * 0.8 then
            local add = maxS * 0.005 * dt * 60
            pcall(function() rawset(MainModule, "Stamina", math.min(cur + add, maxS)) end)
        end
    end
end)

--========================= 诊断工具 =========================
local function networkDiagnostic()
    print("========== TURN hub 发包诊断 ==========")
    print("[Remote] 路径: " .. tostring(RemotePathUsed))
    print("[Remote] 实例: " .. (BlockRemote and BlockRemote:GetFullName() or "未找到"))
    print("[Fire  ] firesignal: " .. (FireSignal and "可用" or "不可用（仅走 remote）"))
    print("[Fire  ] 最近方法: " .. tostring(LastFireMethod))
    print("[Fire  ] 方式: firesignal 优先 / Remote(string+table) 兜底")
    print("[Ability] Block 按钮: " .. tostring(getAbilityButton("Block") ~= nil) .. " | Punch 按钮: " .. tostring(getAbilityButton("Punch") ~= nil))
    print("[Ability] Block 就绪: " .. tostring(abilityReady("Block")))

    local cands = scanRemoteCandidates()
    print("[Scan  ] 候选 Remote: " .. #cands)
    for i, c in ipairs(cands) do
        if i > 8 then print("          ...") break end
        print("          " .. c.path)
    end

    local kf = getKillersFolder()
    if kf then
        for _, k in ipairs(kf:GetChildren()) do
            if k:IsA("Model") then
                pcall(buildKillerIds, k)
                local a, s = 0, 0
                if killerAnimIds[k] then for _ in pairs(killerAnimIds[k]) do a = a + 1 end end
                if killerSoundIds[k] then for _ in pairs(killerSoundIds[k]) do s = s + 1 end end
                local part = attackPart(k)
                print(string.format("[Killer] %s | 动画ID=%d 音效ID=%d | 判定部位=%s", k.Name, a, s, part and part.Name or "无"))
            end
        end
    else
        print("[Killer] 找不到 Killers 文件夹")
    end

    local m1 = 0
    for _ in pairs(M1AttackIds) do m1 = m1 + 1 end
    print("[全库  ] 攻击动画 ID: " .. m1)

    local snd = 0
    for _ in pairs(SOUND_BLOCK_IDS) do snd = snd + 1 end
    local hdtIds = 0
    for _ in pairs(HDT_BLOCK_ANIM_IDS) do hdtIds = hdtIds + 1 end
    print("[音效库] 条目: " .. snd .. " | 命中即直接格挡")
    print("[HDT   ] 格挡动画 ID: " .. hdtIds .. " | 开启: " .. tostring(Settings.HDT) .. " | 宽松: " .. tostring(Settings.HDTLoose))
    print(string.format("[检测  ] 判定框前伸: %.1f | 倍率: %.1f | 朝向: %s | 墙体: %s",
        Settings.BoxDistance, Settings.BoxMul, tostring(Settings.BoxFacing), tostring(Settings.WallCheck)))
    print("[状态  ] 自动格挡: " .. tostring(Settings.AutoBlock) .. " | 我是杀手: " .. tostring(_G.TURN_AmKiller == true))
    print("========================================")
    notify("发包诊断", "结果已打印到控制台 (F9)")
end

local function attrText(v)
    local t = typeof(v)
    if t == "string" then return string.format("%q", v) .. " (string)" end
    return tostring(v) .. " (" .. tostring(t) .. ")"
end

local function dumpKillerAttrs()
    local kf = getKillersFolder()
    print("========== 杀手属性检测 ==========")
    if not kf then print("[属性] 找不到 Killers 文件夹") return end
    local count = 0
    for _, k in ipairs(kf:GetChildren()) do
        if k:IsA("Model") then
            count = count + 1
            local lines = {}
            local function collect(inst, label)
                local ok, attrs = pcall(function() return inst:GetAttributes() end)
                if not ok or type(attrs) ~= "table" then return end
                local names = {}
                for key in pairs(attrs) do table.insert(names, key) end
                if #names == 0 then return end
                table.sort(names)
                table.insert(lines, string.format("    [%s] %d 个属性", label, #names))
                for _, key in ipairs(names) do
                    local mark = isAttackAttrName(key) and " ★" or ""
                    table.insert(lines, string.format("      %s = %s%s", key, attrText(attrs[key]), mark))
                end
            end
            collect(k, "模型")
            local hum = k:FindFirstChildOfClass("Humanoid")
            if hum then collect(hum, "Humanoid") end
            for _, name in ipairs({ "HumanoidRootPart", "QueryHitbox", "Head" }) do
                local p = k:FindFirstChild(name)
                if p then collect(p, name) end
            end
            print("[属性] " .. k.Name)
            if #lines == 0 then print("    没有属性") end
            for _, l in ipairs(lines) do print(l) end
        end
    end
    print("[属性] 共 " .. count .. " 个杀手")
    print("==================================")
    notify("属性检测", "结果已打印到控制台 (F9)")
end

--========================= UI 构建 =========================
local function safeUI(tabName, func)
    local ok, err = pcall(func)
    if not ok then warn("[TURN] 构建 " .. tabName .. " 失败: " .. tostring(err)) end
end

local AutoBlockToggleEl, ShowRangeToggleEl, HDTToggleEl

safeUI("自动格挡", function()
    local tab = Tabs["自动格挡"]
    local L = tab:AddLeftGroupbox("AutoBlock", "shield")

    AutoBlockToggleEl = L:AddToggle("AutoBlock", {
        Text = "自动格挡 (TURN)", Default = false,
        Callback = function(v)
            Settings.AutoBlock = v
            if v then ensureRemote() end
            notify("自动格挡", v and "已开启" or "已关闭")
        end,
    })
    HOOK.setAutoBlock = function(v)
        if AutoBlockToggleEl then pcall(function() AutoBlockToggleEl:SetValue(v) end) end
    end

    pcall(function()
        L:AddKeyPicker("AutoBlockKey", { Default = "LeftAlt", NoUI = false, Text = "自动格挡快捷开关" })
    end)

    L:AddToggle("BlockReadyCheck", {
        Text = "冷却未好时不发包（默认关，更稳）", Default = false,
        Callback = function(v) Settings.BlockReadyCheck = v end,
    })
    L:AddToggle("BlockFlash", {
        Text = "格挡成功染绿杀手", Default = true,
        Callback = function(v) Settings.BlockFlash = v end,
    })
    L:AddLabel("发包方式: buffer(3/5/0/0/0 + 技能名) → Remote")
    L:AddSlider("BlockWatch", {
        Text = "单次攻击监视时长 (秒)", Default = 0.8, Min = 0.1, Max = 3, Rounding = 2,
        Callback = function(v) Settings.BlockWatch = v end,
    })
    L:AddToggle("RefireOn", {
        Text = "命中后持续补发", Default = false,
        Callback = function(v) Settings.RefireOn = v end,
    })
    L:AddSlider("BlockRefire", {
        Text = "补发间隔 (秒)", Default = 0.12, Min = 0.05, Max = 0.5, Rounding = 2,
        Callback = function(v) Settings.BlockRefire = v end,
    })
    L:AddLabel("只挡 Plus 白名单动作: slash / enragedslash / stab / attack / punch / swing / golemslash")

    local R = tab:AddRightGroupbox("检测方式与门控", "box")
    R:AddSlider("BoxDistance", { Text = "判定框前伸 (格)", Default = 16, Min = 0, Max = 40, Rounding = 1,
        Callback = function(v) Settings.BoxDistance = v; clearOverlay() end })
    R:AddSlider("BoxMul", { Text = "判定框倍率", Default = 2.2, Min = 1, Max = 4, Rounding = 1,
        Callback = function(v) Settings.BoxMul = v; clearOverlay() end })
    R:AddToggle("BoxFacing", {
        Text = "朝向检测（只挡正面）", Default = false,
        Callback = function(v) Settings.BoxFacing = v end,
    })
    R:AddSlider("BoxAngle", { Text = "朝向角度", Default = 160, Min = 30, Max = 360, Rounding = 0,
        Callback = function(v) Settings.BoxAngle = v end })
    R:AddToggle("WallCheck", {
        Text = "墙体检测（隔墙不挡，容易误判）", Default = false,
        Callback = function(v) Settings.WallCheck = v end,
    })
    R:AddToggle("KillerPause", {
        Text = "我是杀手时暂停格挡/自瞄", Default = true,
        Callback = function(v) Settings.KillerPause = v end,
    })

    R:AddToggle("SoundBlockIDs", {
        Text = "音效 ID 库格挡（20 条）", Default = true,
        Callback = function(v) Settings.SoundBlockIDs = v end,
    })
    R:AddLabel("音效命中后进入监视窗口，角色在判定框内才发包")

    R:AddToggle("AttrTrigger", {
        Text = "属性触发格挡（攻击属性翻 true）", Default = false,
        Callback = function(v) Settings.AttrTrigger = v end,
    })
    R:AddToggle("AttrBlock", {
        Text = "属性快照检测（0.05s 轮询）", Default = false,
        Callback = function(v) Settings.AttrBlock = v end,
    })
    R:AddToggle("AttrWatch", {
        Text = "打印杀手属性变化", Default = false,
        Callback = function(v) Settings.AttrWatch = v end,
    })
    R:AddToggle("FullLibraryM1", {
        Text = "全库攻击动画兜底", Default = true,
        Callback = function(v) Settings.FullLibraryM1 = v end,
    })

    R:AddButton("重载全库动画", function()
        local n = scanAllM1Animations()
        notify("动画库", "已收录 " .. tostring(n) .. " 个攻击动作")
    end)
    R:AddButton("发包诊断", networkDiagnostic)
    R:AddButton("属性检测", dumpKillerAttrs)
    R:AddLabel("格挡链路: 音效ID → 动画配置 → 全库M1 → 属性 → 判定框")

    local V = tab:AddLeftGroupbox("自瞄与出拳", "target")
    V:AddToggle("ManualPunchAim", {
        Text = "手动 Punch 时自瞄杀手", Default = true,
        Callback = function(v) Settings.ManualPunchAim = v end,
    })
    V:AddSlider("PunchAimDuration", { Text = "自瞄时长 (秒)", Default = 0.75, Min = 0.1, Max = 2, Rounding = 2,
        Callback = function(v) Settings.PunchAimDuration = v end })
    V:AddSlider("PunchAimRange", { Text = "自瞄范围 (格)", Default = 30, Min = 5, Max = 100, Rounding = 0,
        Callback = function(v) Settings.PunchAimRange = v end })
    V:AddToggle("AimCamLock", {
        Text = "自瞄时锁相机", Default = true,
        Callback = function(v) Settings.AimCamLock = v end,
    })
    V:AddSlider("AimLead", { Text = "速度预判 (秒)", Default = 0.1, Min = 0, Max = 0.4, Rounding = 2,
        Callback = function(v) Settings.AimLead = v end })
    V:AddToggle("AimHotkeys", {
        Text = "技能键 E/Q/F/R/1-4 也触发自瞄", Default = false,
        Callback = function(v) Settings.AimHotkeys = v end,
    })
    V:AddToggle("AutoPunch", {
        Text = "自动拳击（格挡成功后自动 Punch）", Default = false,
        Callback = function(v) Settings.AutoPunch = v end,
    })
    V:AddToggle("DebugLog", {
        Text = "调试面板（屏幕左上显示检测/格挡过程）", Default = false,
        Callback = function(v)
            Settings.Debug = v
            if not v and dbgGui then
                pcall(function() dbgGui:Destroy() end)
                dbgGui, dbgLabel = nil, nil
            end
        end,
    })
end)

safeUI("视觉辅助", function()
    local tab = Tabs["自动格挡"]
    local G = tab:AddRightGroupbox("可视化", "eye")
    ShowRangeToggleEl = G:AddToggle("ShowBox", {
        Text = "显示判定框（仅攻击信号期间）", Default = true,
        Callback = function(v) Settings.ShowBox = v; clearOverlay() end,
    })
    G:AddButton("预览判定框 3 秒", function()
        VisCtl.previewUntil = tick() + 3
        Settings.ShowBox = true
        notify("判定框", "预览 3 秒，显示场上所有杀手")
    end)
    G:AddSlider("BoxTransparency", { Text = "判定框透明度", Default = 0.8, Min = 0, Max = 1, Rounding = 2,
        Callback = function(v) Settings.BoxTransparency = v; clearOverlay() end })
    G:AddLabel("判定框颜色"):AddColorPicker("BoxColor", {
        Default = Settings.BoxColor,
        Callback = function(c) Settings.BoxColor = c; clearOverlay() end,
    })
    G:AddToggle("HUDButton", {
        Text = "屏幕格挡按钮（绿=开 / 红=关）", Default = true,
        Callback = function(v) Settings.HUDButton = v end,
    })
end)

safeUI("HDT", function()
    local tab = Tabs["HDT"]
    local L = tab:AddLeftGroupbox("HDT 智能格挡", "move")
    HDTToggleEl = L:AddToggle("HDT", {
        Text = "识别格挡动作后冲向杀手", Default = false,
        Callback = function(v) Settings.HDT = v; notify("智能格挡", v and "已开启" or "已关闭") end,
    })
    L:AddToggle("HDTSnap", {
        Text = "自动格挡时也贴脸", Default = false,
        Callback = function(v) Settings.HDTSnap = v end,
    })
    L:AddSlider("HDTRange", { Text = "触发范围 (格)", Default = 20, Min = 5, Max = 40, Rounding = 0,
        Callback = function(v) Settings.HDTRange = v end })
    L:AddSlider("HDTDash", { Text = "冲刺速度", Default = 8, Min = 1, Max = 30, Rounding = 1,
        Callback = function(v) Settings.HDTDash = v end })
    L:AddSlider("HDTHold", { Text = "持续时间 (秒)", Default = 1.5, Min = 0.3, Max = 3, Rounding = 1,
        Callback = function(v) Settings.HDTHold = v end })
    L:AddToggle("HDTLoose", {
        Text = "宽松动作匹配（其他幸存者也能触发）", Default = false,
        Callback = function(v) Settings.HDTLoose = v end,
    })
    L:AddLabel("按下 Block 或自己的格挡动画播放时，自动贴到杀手脸上")

    local R = tab:AddRightGroupbox("说明", "info")
    R:AddLabel("HDT 会临时接管 WalkSpeed / BodyVelocity")
    R:AddLabel("触发后 1.5 秒内自动还原，不会永久卡速度")
    R:AddLabel("配合『自动格挡时也贴脸』可实现贴身连续挡")
end)

safeUI("自动化", function()
    local tab = Tabs["自动化"]
    local L = tab:AddLeftGroupbox("自动发电机", "zap")
    L:AddToggle("AutoGen", {
        Text = "自动完成发电机（界面关闭即停）", Default = false,
        Callback = function(v) Settings.AutoGen = v end,
    })
    L:AddSlider("GenCooldown", { Text = "冷却 (秒)", Default = 3, Min = 1, Max = 8, Rounding = 2,
        Callback = function(v) Settings.GenCooldown = v end })
    L:AddToggle("SpeedUpCD", {
        Text = "无人在附近时加速", Default = false,
        Callback = function(v) Settings.SpeedUpCD = v end,
    })
    L:AddLabel("带进度检测：进度不动 8 次自动停手，防踢")

    local R = tab:AddRightGroupbox("逃脱与拾取", "log-out")
    R:AddToggle("AutoEscape", {
        Text = "自动逃脱 Nosferatu 钩子", Default = false,
        Callback = function(v) Settings.AutoEscape = v end,
    })
    R:AddSlider("EscapeCooldown", { Text = "按键冷却 (秒)", Default = 0.5, Min = 0.2, Max = 1.2, Rounding = 2,
        Callback = function(v) Settings.EscapeCooldown = v end })
    R:AddToggle("AutoDisarm", {
        Text = "自动拆除 Azure 陷阱" .. (hasHook and "" or "（不支持 hook）"),
        Default = false,
        Callback = function(v)
            if not hasHook then notify("自动拆除", "当前执行器不支持 hookfunction"); return end
            Settings.AutoDisarm = v
        end,
    })
    R:AddToggle("AutoPickup", {
        Text = "自动拾取物品/齿轮", Default = false,
        Callback = function(v) Settings.AutoPickup = v end,
    })

    local JD = tab:AddLeftGroupbox("John Doe", "sword")
    JD:AddToggle("JDTrail", { Text = "关闭拖尾伤害", Default = false,
        Callback = function(v) Settings.JDTrail = v end })
    JD:AddToggle("DisableFootprints", { Text = "关闭脚印伤害", Default = false,
        Callback = function(v) Settings.DisableFootprints = v end })
    JD:AddToggle("SmallerSpike", { Text = "缩小尖刺碰撞", Default = false,
        Callback = function(v) Settings.SmallerSpike = v end })

    local NL = tab:AddRightGroupbox("Noli", "eye-off")
    NL:AddToggle("DisableNoliNPC", { Text = "隐藏假 NPC", Default = false,
        Callback = function(v) Settings.DisableNoliNPC = v end })
    NL:AddToggle("NoliFakeSound", { Text = "删除假音效层", Default = false,
        Callback = function(v) Settings.NoliFakeSound = v end })
    NL:AddToggle("NoliTimerFix", { Text = "防假计时器（同步真实时间）", Default = false,
        Callback = function(v) Settings.NoliTimerFix = v end })
end)

safeUI("杀手端", function()
    local tab = Tabs["杀手端"]
    local L = tab:AddLeftGroupbox("自动狂暴", "sword")
    L:AddToggle("KillerRage", {
        Text = "附近幸存者出手就自动狂暴", Default = false,
        Callback = function(v) Settings.KillerRage = v end,
    })
    L:AddSlider("KillerRageRange", { Text = "触发距离 (格)", Default = 15, Min = 5, Max = 40, Rounding = 0,
        Callback = function(v) Settings.KillerRageRange = v end })
    L:AddSlider("KillerRageDelay", { Text = "触发延迟 (秒)", Default = 0, Min = 0, Max = 1, Rounding = 2,
        Callback = function(v) Settings.KillerRageDelay = v end })

    local R = tab:AddRightGroupbox("说明", "info")
    R:AddLabel("只在你是杀手时生效（自动识别角色归属）")
    R:AddLabel("优先点 Rage 按钮，其次发 RagingPace")
    R:AddLabel("同一时间 2 秒内只触发一次")
end)

safeUI("功能", function()
    local tab = Tabs["功能"]
    local L = tab:AddLeftGroupbox("角色增强", "user")
    L:AddToggle("NoliControl", {
        Text = "更好的虚空冲刺控制 (Noli)", Default = false,
        Callback = function(v)
            Settings.NoliControl = v
            if NoliConfig then applyNoliConfig() else notify("Noli 控制", "未找到 Noli Config，稍后再试") end
        end,
    })
    L:AddToggle("ControllableDash", {
        Text = "Coolkidd 冲刺可控", Default = false,
        Callback = function(v) Settings.ControllableDash = v end,
    })
    L:AddToggle("EnableOverride", {
        Text = "覆盖发电机网格大小", Default = false,
        Callback = function(v) Settings.EnableOverride = v end,
    })
    L:AddSlider("GridSize", { Text = "网格大小 (4-12)", Default = 6, Min = 4, Max = 12, Rounding = 0,
        Callback = function(v) Settings.GridSize = v end })
end)

safeUI("视觉", function()
    local tab = Tabs["视觉"]
    local L = tab:AddLeftGroupbox("ESP 开关", "eye")
    L:AddToggle("ESP", {
        Text = "ESP 总开关", Default = false,
        Callback = function(v) Settings.ESP = v; if not v then for o in pairs(espCache) do removeESP(o) end end end,
    })
    L:AddToggle("ESPKiller", { Text = "杀手 ESP", Default = true,
        Callback = function(v) Settings.ESPKiller = v end })
    L:AddToggle("ESPSurvivor", { Text = "幸存者 ESP", Default = true,
        Callback = function(v) Settings.ESPSurvivor = v end })
    L:AddToggle("ESPGenerator", { Text = "发电机 ESP", Default = true,
        Callback = function(v) Settings.ESPGenerator = v end })
    L:AddToggle("ESPItem", { Text = "物品 ESP", Default = false,
        Callback = function(v) Settings.ESPItem = v end })
    L:AddToggle("ESPOther", { Text = "其他实体 ESP", Default = false,
        Callback = function(v) Settings.ESPOther = v end })
    L:AddToggle("GlobalHighlight", {
        Text = "全实体高亮（含未分类）", Default = false,
        Callback = function(v) Settings.GlobalHighlight = v end,
    })
    L:AddToggle("ShowText", { Text = "显示文字", Default = true,
        Callback = function(v) Settings.ShowText = v end })
    L:AddToggle("ESPDistance", { Text = "显示距离", Default = true,
        Callback = function(v) Settings.ESPDistance = v end })
    L:AddToggle("ShowHP", { Text = "显示血量", Default = true,
        Callback = function(v) Settings.ShowHP = v end })
    L:AddToggle("GenHideDone", { Text = "隐藏已完成发电机", Default = true,
        Callback = function(v) Settings.GenHideDone = v end })
    L:AddToggle("GenPuzzleIcon", { Text = "发电机谜题图标", Default = true,
        Callback = function(v) Settings.GenPuzzleIcon = v end })

    local R = tab:AddRightGroupbox("颜色", "palette")
    R:AddLabel("杀手颜色"):AddColorPicker("CK", { Default = Settings.KillerColor,
        Callback = function(c) Settings.KillerColor = c end })
    R:AddLabel("幸存者颜色"):AddColorPicker("CS", { Default = Settings.SurvivorColor,
        Callback = function(c) Settings.SurvivorColor = c end })
    R:AddLabel("发电机颜色"):AddColorPicker("CG", { Default = Settings.GenColor,
        Callback = function(c) Settings.GenColor = c end })
    R:AddLabel("物品颜色"):AddColorPicker("CI", { Default = Settings.ItemColor,
        Callback = function(c) Settings.ItemColor = c end })
    R:AddLabel("其他颜色"):AddColorPicker("CO", { Default = Settings.OtherColor,
        Callback = function(c) Settings.OtherColor = c end })
    R:AddLabel("全实体高亮颜色"):AddColorPicker("CGH", { Default = Settings.GlobalHLColor,
        Callback = function(c) Settings.GlobalHLColor = c end })

    local V = tab:AddLeftGroupbox("画面", "sun")
    V:AddToggle("HideInjury", { Text = "隐藏受伤 UI / 红屏", Default = true,
        Callback = function(v) Settings.HideInjury = v end })
    V:AddToggle("DisableBlindness", { Text = "防致盲", Default = true,
        Callback = function(v) Settings.DisableBlindness = v end })
    V:AddToggle("NoFilters", { Text = "去掉全部滤镜（色彩校正/模糊/泛光/雾）", Default = false,
        Callback = function(v) Settings.NoFilters = v end })
    V:AddToggle("Fullbright", { Text = "地图全亮（关闭后还原）", Default = false,
        Callback = function(v) Settings.Fullbright = v end })
end)

safeUI("杂项", function()
    local tab = Tabs["杂项"]
    local L = tab:AddLeftGroupbox("显示", "monitor")
    L:AddSlider("ExtendedFOV", { Text = "扩展视野 (70-120)", Default = 70, Min = 70, Max = 120, Rounding = 0,
        Callback = function(v) Settings.ExtendedFOV = v end })
    L:AddToggle("ShowChat", { Text = "回合中也显示聊天", Default = false,
        Callback = function(v) Settings.ShowChat = v end })
    L:AddDropdown("SpoofDevice", {
        Text = "伪造设备", Values = {"Original", "PC", "Mobile", "Console", "Nothing"},
        Default = "Original", Multi = false,
        Callback = function(v)
            Settings.SpoofDevice = v
            if v ~= "Original" and v ~= "Nothing" then doSpoofDevice(v) end
        end,
    })
    L:AddToggle("ShowPrivacy", { Text = "显示所有人隐私信息", Default = false,
        Callback = function(v)
            Settings.ShowPrivacy = v
            for _, p in ipairs(Players:GetPlayers()) do handlePrivacy(p) end
        end })

    local R = tab:AddRightGroupbox("性能", "activity")
    R:AddToggle("FPSPing", { Text = "右上角 FPS + Ping", Default = false,
        Callback = function(v) Settings.FPSPing = v; setFPSPing(v) end })
    R:AddLabel("版本 v2.75 | 融合 TURN 检测思路")
    R:AddLabel("格挡链路: 音效库 → 动画配置 → 全库M1 → 属性 → 判定框")
end)

safeUI("体力", function()
    local tab = Tabs["体力"]
    local L = tab:AddLeftGroupbox("无限体力", "heart")
    L:AddToggle("InfiniteStamina", {
        Text = "无限体力（点击立即拉满并保持）", Default = false,
        Callback = function(v)
            Settings.InfiniteStamina = v
            if v then
                if not MainModule then tryFindMainModule() end
                if forceStaminaFull() then
                    notify("无限体力", "已开启 | 体力已拉满")
                else
                    notify("无限体力", "已开启 | 等待体力模块加载...")
                end
            else
                notify("无限体力", "已关闭")
            end
        end,
    })

    local R = tab:AddRightGroupbox("体力预设（无限关闭时生效）", "activity")
    R:AddDropdown("StaminaPreset", {
        Text = "体力预设", Values = {"Original", "Realistic", "Semi-Realistic"},
        Default = "Original", Multi = false,
        Callback = function(v) Settings.StaminaPreset = v; notify("体力预设", "已切换: " .. v) end,
    })
    R:AddLabel("Original: 原版体力恢复")
    R:AddLabel("Realistic: 真实模式缓慢恢复 (~15%/秒)")
    R:AddLabel("Semi-Realistic: 半真实更快 (~30%/秒)")
    R:AddLabel("状态: " .. (MainModule and "已连接体力模块" or "后台查找中..."))
end)

safeUI("界面设置", function()
    local tab = Tabs["界面设置"]
    local L = tab:AddLeftGroupbox("菜单", "settings")
    L:AddLabel("菜单快捷键"):AddKeyPicker("MenuKey", { Default = "RightShift", NoUI = true, Text = "菜单快捷键" })
    L:AddButton("卸载脚本", function() Library:Unload() end)
    Library.ToggleKeybind = Library.Options.MenuKey

    local hasFileAPI = (writefile and readfile and isfile and listfiles and makefolder and isfolder) and true or false
    if hasFileAPI then
        local ok, SaveManager = pcall(function() return loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))() end)
        if ok and SaveManager then
            pcall(function()
                SaveManager:SetLibrary(Library)
                SaveManager:SetFolder("TURNhub")
                SaveManager:SetIgnoreIndexes({})
                SaveManager:BuildConfigSection(tab)
                SaveManager:LoadAutoloadConfig()
            end)
            notify("配置保存", "已启用 | 在「界面设置」Tab 操作")
        else
            notify("配置保存", "SaveManager 加载失败")
        end
    else
        notify("配置保存", "当前执行器不支持文件 API")
    end
end)

--========================= 快捷键 =========================
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            local key = "LeftAlt"
            if Library.Options and Library.Options.AutoBlockKey and Library.Options.AutoBlockKey.Value then
                key = Library.Options.AutoBlockKey.Value
            end
            if _G.TURNKeyName ~= key then
                if _G.TURNKeyConn then pcall(function() _G.TURNKeyConn:Disconnect() end) end
                _G.TURNKeyName = key
                _G.TURNKeyConn = UIS.InputBegan:Connect(function(input, gp)
                    if gp then return end
                    if input.KeyCode.Name == key then
                        local toggle = Library.Options.AutoBlock
                        if toggle then pcall(function() toggle:SetValue(not toggle.Value) end) end
                    end
                end)
            end
        end)
    end
end)

--========================= 启动 =========================
task.spawn(function()
    task.wait(1)
    local msgs = {}
    if not hasRequire then table.insert(msgs, "缺少 require → 体力/网格/自动拆除 不可用") end
    if not hasHook then table.insert(msgs, "缺少 hookfunction → 自动拆除不可用") end
    if not FireSignal then table.insert(msgs, "缺少 firesignal → 仅走 RemoteEvent") end
    for _, m in ipairs(msgs) do notify("能力检测", m) end
end)

task.spawn(function()
    for _ = 1, 8 do
        if ensureRemote() then break end
        task.wait(1)
    end
    if Settings.Debug then
        print("[TURN] RemoteEvent: " .. (BlockRemote and BlockRemote:GetFullName() or "未找到") .. " | 路径: " .. RemotePathUsed)
    end
end)

pcall(function()
    task.wait(0.5)
    if FireSignal then
        notify("XZC最后记忆", "已加载 | 音效库 + 全库M1 + 属性三源格挡")
    else
        notify("XZC最后记忆", "已加载 | 建议换支持 firesignal 的执行器")
    end
end)
