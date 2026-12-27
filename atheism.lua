-- =====================================================================
-- atheism · 原版 Forsaken 辅助（v0.4.0）
-- 适用游戏：原版 Forsaken
--   PlaceId   18687417158
--   Universe  6331902150
-- 底稿：XZC v0.3.1-FD（作者：SBG）
-- v0.4.0 改动：
--   · 界面重写为自绘 UI（不再依赖 Obsidian 库），标题改为 atheism
--   · 悬浮按钮改为灰色圆形 ★，点一下展开面板（从屏幕中心向上下快速拉伸）
--   · 加载时先只弹卡密输入面板，卡密暂未设定，输入任意非空内容即可进入
--   · 服务器校验从复刻服改回原版 Forsaken（18687417158 / 6331902150）
-- v0.3.1-FD 改动（复刻服/同人服格挡技能名同义词）：
--   · 除 "Block" 外新增 Guard / Defend / Parry / Shield / Protect / Brace / Barrier /
--     Counter / Blocking / BlockAbility / RaiseShield 等同义技能名，轮换着试
--   · 新增「格挡技能名策略」：轮换（默认，每次攻击换一个）/ 全部（一次全发）/ 固定（只用第一个）
--   · 新增「自定义技能名」输入框：逗号分隔，填了只试自定义的名字
--   · 载荷长度按技能名实际长度重新编码，引号 / 纯文本两种格式同样支持
-- v0.3.0-FD 改动（恢复新版 UI 之前 QE 的全部功能与界面）：
--   · 战斗页：补回 自动出拳、出拳跟踪平滑度、调试日志、出拳自瞄预判
--   · 生存页（新）：Dusekkar 静默自瞄 / 目标选择、射击辅助瞄准 / 方式 / 锁定时长 / 360 旋转、自动抛硬币、Veeronica 自动特技、Shedletsky 自动挥砍
--   · 杀手页（新）：Noli 虚空冲刺控制、HDT 贴身（含格挡触发）
--   · 透视页（新）：杀手 / 幸存者 / 发电机 / 道具 / 装备透视与样式、清除透视
--   · 杂项页（新）：全亮、低画质、隐身（按键 + Y 轴偏移）、视野调整 / 重置、穿墙、免疫减速、去雾
--   · 自动背刺页（新）：自动背刺、冲刺背刺、自动站位、延迟检测、更直接路径、距离检测及全部数值
--   · 出拳自瞄接入「预判」：按杀手移动速度提前量转向
-- v0.2.4-FD 改动（针对复刻服检测箱不出现）：
--   · 触发不再只认 ID 库：非循环动画（Looped=false）也算攻击信号
--     （复刻服动画/音效 AssetId 与原版不同，ID 库匹配不上，所以框一直不出来）
--   · 新增「任意动画都触发」「任意音效都触发」两个备用开关
--   · 判定框只在杀手距自己 BoxShowRange 格内才创建，避免追人时满屏框
--   · Killers 文件夹、RemoteEvent 改为多路径查找兜底，开启自动格挡时打印诊断信息
--   · 新增 Block 载荷格式切换（默认 Type+Len；可切引号 / 纯文本）
--   · 「记录未匹配动画 ID」默认打开：控制台会打出复刻服真实动画 ID
-- 说明：功能其余部分与 XZC v0.2.3 完全一致（预判格挡、检测箱、体力调节、出拳自瞄）
-- v0.2.3 改动：
--   · 新增「预判格挡」：杀手靠近且朝向自己时提前举盾，不等攻击信号
--     按接近速度估算贴身时间，在「提前量」内触发，间隔带随机抖动，看起来像预判
--     需要同时开着自动格挡；预判没挡住时仍由检测箱判定兜底
-- v0.2.1 改动：
--   · 格挡延迟默认改为 0.10 秒（这个值是补偿挥击前摇，不是反应速度，越大约晚）
--   · 新增「检测箱滞留 (秒)」滑块：统一覆盖各杀手表里的 dura
--   · 新增「判定箱宽度倍率」滑块：只拉左右宽度，长度和高度不变
--   · 新增「战斗」页签：出拳自瞄（出拳瞬间转向范围内最近的杀手）
-- v0.2 改动（相对 v0.1）：
--   · 自动格挡判定从「玩家脚下圆圈」改回 QE 原版「杀手检测箱」
--     跟随杀手 QueryHitbox 拼出这次攻击的判定盒，盒子压到自己身上才算命中
--     只有动画 / 音效命中 ID 库时才开一次判定窗口，不做常驻扫描
--   · 外部浮动按钮删掉防误触阈值：点本体立刻开关，拖右上角小方块才移动
--   · 判定参数可调：前移量、倍率、前延长度、朝向判定、隔墙判定
--   · ID 库仍是 QE + Luoye Pro 合并后的条目（动画 +46、音效 +31）
-- =====================================================================

-- 服务器校验：只允许在原版 Forsaken 中运行
local FD_PLACE_ID = 18687417158
local FD_GAME_ID  = 6331902150
if game.PlaceId ~= FD_PLACE_ID and game.GameId ~= FD_GAME_ID then
    warn("[atheism] 此脚本只适用于原版 Forsaken，当前游戏不匹配")
    return
end

if getgenv and getgenv().XZC_LOADED then
    warn("[NS] 已加载，请先 Unload 再重新注入")
    return
end
if getgenv then getgenv().XZC_LOADED = true end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- =====================================================================
-- 卡密验证：刚加载时只显示输入面板，卡密暂未设定，输入任意内容即可进入
-- =====================================================================
;(function()
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g.Name == "atheism_KeyGate" then pcall(function() g:Destroy() end) end
    end
    local TS = game:GetService("TweenService")

    local gui = Instance.new("ScreenGui")
    gui.Name = "atheism_KeyGate"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 500
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = PlayerGui

    local shade = Instance.new("Frame")
    shade.Size = UDim2.fromScale(1, 1)
    shade.BackgroundColor3 = Color3.fromRGB(4, 4, 7)
    shade.BackgroundTransparency = 0.1
    shade.BorderSizePixel = 0
    shade.Parent = gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(370, 232)
    card.BackgroundColor3 = Color3.fromRGB(17, 17, 23)
    card.BorderSizePixel = 0
    card.Parent = gui
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 14)
    cc.Parent = card
    local cs = Instance.new("UIStroke")
    cs.Color = Color3.fromRGB(52, 52, 68)
    cs.Thickness = 1
    cs.Transparency = 0.1
    cs.Parent = card

    local star = Instance.new("TextLabel")
    star.Position = UDim2.fromOffset(0, 16)
    star.Size = UDim2.fromOffset(370, 30)
    star.BackgroundTransparency = 1
    star.Text = "★"
    star.TextColor3 = Color3.fromRGB(255, 211, 105)
    star.TextSize = 24
    star.Font = Enum.Font.GothamBold
    star.Parent = card

    local title = Instance.new("TextLabel")
    title.Position = UDim2.fromOffset(0, 48)
    title.Size = UDim2.fromOffset(370, 34)
    title.BackgroundTransparency = 1
    title.Text = "atheism"
    title.TextColor3 = Color3.fromRGB(238, 238, 246)
    title.TextSize = 24
    title.Font = Enum.Font.GothamBold
    title.Parent = card

    local sub = Instance.new("TextLabel")
    sub.Position = UDim2.fromOffset(0, 84)
    sub.Size = UDim2.fromOffset(370, 18)
    sub.BackgroundTransparency = 1
    sub.Text = "卡 密 验 证"
    sub.TextColor3 = Color3.fromRGB(140, 140, 160)
    sub.TextSize = 12
    sub.Font = Enum.Font.Gotham
    sub.Parent = card

    local box = Instance.new("TextBox")
    box.Position = UDim2.fromOffset(45, 114)
    box.Size = UDim2.fromOffset(280, 34)
    box.BackgroundColor3 = Color3.fromRGB(30, 30, 41)
    box.BorderSizePixel = 0
    box.Text = ""
    box.PlaceholderText = "请输入卡密"
    box.PlaceholderColor3 = Color3.fromRGB(96, 96, 116)
    box.TextColor3 = Color3.fromRGB(238, 238, 246)
    box.Font = Enum.Font.Gotham
    box.TextSize = 13
    box.ClearTextOnFocus = false
    box.Parent = card
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 8)
    bc.Parent = box
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(56, 56, 72)
    bs.Thickness = 1
    bs.Transparency = 0.2
    bs.Parent = box

    local btn = Instance.new("TextButton")
    btn.Position = UDim2.fromOffset(45, 158)
    btn.Size = UDim2.fromOffset(280, 34)
    btn.BackgroundColor3 = Color3.fromRGB(160, 120, 255)
    btn.BorderSizePixel = 0
    btn.Text = "进 入"
    btn.TextColor3 = Color3.fromRGB(16, 12, 26)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.AutoButtonColor = false
    btn.Parent = card
    local bb = Instance.new("UICorner")
    bb.CornerRadius = UDim.new(0, 8)
    bb.Parent = btn

    local tip = Instance.new("TextLabel")
    tip.Position = UDim2.fromOffset(0, 198)
    tip.Size = UDim2.fromOffset(370, 18)
    tip.BackgroundTransparency = 1
    tip.Text = "卡密暂未设置，输入任意内容即可"
    tip.TextColor3 = Color3.fromRGB(104, 104, 124)
    tip.TextSize = 11
    tip.Font = Enum.Font.Gotham
    tip.Parent = card

    local done = false
    local function submit()
        if done then return end
        if box.Text == nil or box.Text == "" or not string.find(box.Text, "%S") then
            tip.Text = "请输入卡密"
            tip.TextColor3 = Color3.fromRGB(255, 110, 120)
            bs.Color = Color3.fromRGB(255, 110, 120)
            return
        end
        done = true
        if getgenv then getgenv()._atheismKey = box.Text end
        local tw1 = TS:Create(shade, TweenInfo.new(0.18), { BackgroundTransparency = 1 })
        local tw2 = TS:Create(card, TweenInfo.new(0.18), { BackgroundTransparency = 1 })
        tw1:Play()
        tw2:Play()
        task.delay(0.2, function() pcall(function() gui:Destroy() end) end)
    end
    btn.MouseButton1Click:Connect(submit)
    btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(182, 148, 255) end)
    btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(160, 120, 255) end)
    box.FocusLost:Connect(function(enter)
        if enter then submit() end
    end)

    task.wait(0.05)
    pcall(function() box:CaptureFocus() end)

    repeat task.wait(0.05) until done
    task.wait(0.2)
end)()


-- 原版结构：workspace.Players.Killers / Survivors；
-- 复刻服若换了目录层级，再按名字在 workspace 顶层 / 二级 Folder 里找
local KF_CACHE = { killers = nil, survivors = nil }
local function findFolderNamed(name)
    local pf = workspace:FindFirstChild("Players")
    if pf then
        local f = pf:FindFirstChild(name)
        if f then return f end
    end
    local f = workspace:FindFirstChild(name)
    if f then return f end
    for _, d in ipairs(workspace:GetChildren()) do
        if d:IsA("Folder") and d.Name ~= "Players" then
            local sub = d:FindFirstChild(name)
            if sub then return sub end
        end
    end
    return nil
end

local function waitForKillers(timeout)
    local t0 = os.clock()
    while os.clock() - t0 < timeout do
        local kf = findFolderNamed("Killers")
        if kf then return kf end
        task.wait(0.2)
    end
    return nil
end

-- 开局缓存的 folder 引用在换局后会失效（workspace.Players 被重建），
-- 因此所有需要 folder 的地方都改成每次现取（带缓存，失效重找）。
local function getKillersFolder()
    if KF_CACHE.killers and KF_CACHE.killers.Parent then return KF_CACHE.killers end
    KF_CACHE.killers = findFolderNamed("Killers")
    return KF_CACHE.killers
end
local function getSurvivorsFolder()
    if KF_CACHE.survivors and KF_CACHE.survivors.Parent then return KF_CACHE.survivors end
    KF_CACHE.survivors = findFolderNamed("Survivors")
    return KF_CACHE.survivors
end

if not waitForKillers(15) then
    warn("[atheism] 未找到 Killers 文件夹，脚本中止（服务器结构不匹配？）")
    if getgenv then getgenv().XZC_LOADED = nil end
    return
end

local MISC = { Fullbright = false, InfStamina = false, StaminaMax = 999, FOV = 120 }
local staminaThread = nil
local MIN_FOV, MAX_FOV = 30, 120
local FOV_DEFAULT = 70          -- 游戏默认 FOV，Reset 时用它恢复
local FOVValue = FOV_DEFAULT
local FOV_Active = false        -- 默认不接管相机，用户动过滑块后才生效
local Halted = false            -- 卸载后所有常驻循环的停止标志

local LG = { enabled = false, saved = {}, destroyed = {}, lightSaved = {}, terrainSaved = {}, conn = nil }

local InvisState = {
    Enabled = false,
    OffsetY = -200000,
    Char = nil,
    Hum = nil,
    Root = nil,
    Parts = {},
}

local VeerState = { atRunning = false, atMonitors = {}, atConn = nil, atRetry = nil }

local CONFIG = {
    AutoBlock = false, HitboxTransparency = 0.8,
    HitboxColor = Color3.fromRGB(255,255,255), HitboxHitColor = Color3.fromRGB(0,255,0),
    ShowHitboxVisual = true,   -- 判定箱显示
    HitboxDistance = 16, ShowOutline = true,   -- 判定箱向前延伸的 studs 数（0 = 只覆盖游戏原始框）
    OutlineThickness = 0.05,
    OutlineTransparencyValue = 0.6,
    HitboxWidth = 6, HitboxLength = 9, HitboxHeight = 6, HitboxMultiplier = 1,
    AutoPunch = false, AutoPunchAccuracy = 80,
    PunchAimbot = false, Prediction = 0.3, AimbotRange = 100, DepthOffset = 0,
    VoidRushControl = false, NoliTurnMult = 1000, NoliTurnSpeed = 10000,
    DEBUG = true, AutoCoinFlip = false,
    Shoot_Aim_helper = false,
    Shoot_Aim_helper_method = "锁定人形根",
    Shoot_Aim_helper_look_loock = 1.6,
    Shoot_360_Spin = false, SilentAimDusekkar = false,
    SilentAimTarget = "杀手", -- "杀手" 或 "幸存者"
}

-- =====================================================================
-- QE 融合层配置（来自 DCX.lua）
-- 只放"判定参数 + DCX 独有功能"的状态，原 NIGHTSAKEN 的 CONFIG 保持不动
-- =====================================================================
local QE = {
    -- 格挡判定
    Cooldown     = 0.10,   -- 两次格挡最小间隔
    Delay        = 0.10,   -- 判定框压人后等多久再发格挡（补偿挥击前摇，不是越小越好）
    WallCheck    = false,  -- 隔墙不格挡
    FacingCheck  = true,   -- 只格挡杀手正面（视野锥）
    VisionAngle  = 160,    -- 视野锥角度
    VisionRange  = 20,     -- 该距离内无视角度（贴合贴身/近身战，避免背后方向被角度判掉）
    BoxOffset    = 3.5,    -- 判定盒相对杀手的前移量（studs）
    BoxMul       = 2.2,    -- 判定盒倍率（在游戏原始框尺寸上放大）
    BoxWidthMul  = 1.0,    -- 判定盒宽度倍率（只缩放左右，不改长度和高度）
    BoxDura      = 0.30,   -- 检测箱滞留时间（秒）；>0 时统一覆盖各杀手表里的 dura
    -- 预判格挡：不等攻击信号，杀手靠近就提前举盾
    PreBlock         = false,  -- 预判格挡开关（需同时开自动格挡）
    PreBlockRange    = 12,     -- 触发距离（格）：杀手进入该范围且朝向自己才预判
    PreBlockLead     = 0.30,   -- 提前量（秒）：预计贴身前的这段时间就开始举盾
    PreBlockInterval = 1.0,    -- 两次预判格挡的最小间隔（秒）
    -- HDT（贴近拖拽）
    HDT          = false,
    HDTRange     = 18,
    HDTSpeed     = 60,
    HDTPredict   = 0.12,
    HDTDuration  = 0.6,
    HDTOnBlock   = false,  -- 格挡命中时顺带贴近
    -- 工具
    Noclip       = false,
    AntiSlow     = false,
    NoFog        = false,
    -- ID 库
    UseUnverifiedIDs = false,  -- 启用 QE 的 83 条未验证 ID（默认关）
    LogUnknownIDs    = true,   -- 把没匹配上的动画 ID 打到控制台（复刻服默认开，方便收集 ID）
    SilentAimDusekkarEnabled = false,
    -- 复刻服兼容（v0.2.4-FD）
    AnyAttackAnim   = true,   -- 非循环动画（Looped=false）也当攻击信号
    AllAnimTrigger  = false,  -- 任意动画都触发（极灵敏，备用）
    AnyAttackSound  = false,  -- 任意音效都触发（备用）
    BoxShowRange    = 35,     -- 判定框仅在杀手距自己这么近时显示（0 = 不限）
    PayloadQuoted   = false,  -- Block 载荷用带引号的 "Block"
    PayloadPlain    = false,  -- Block 载荷用纯文本 Block
    BlockNameMode   = "轮换", -- 格挡技能名策略：轮换 / 全部 / 固定
    CustomBlockNames = "",    -- 自定义技能名（逗号分隔），非空时只用自定义
    _remotePath     = nil,    -- 找到的 RemoteEvent 完整路径（诊断用）
}

local _remote = nil
local _remoteFailedAt = nil
local ShadAutoSlash = { Enabled = false, Delay = 0.1, Distance = 10, Thread = nil }

local ESP_CFG = {
    EspGen = false, EspKiller = false, EspSurv = false,
    EspItem = false, EspGear = false, EspCd = false,
    OutlineOnly = false, NoOutline = false,
    killerColor = Color3.fromRGB(255, 0, 0),
    survivorColor = Color3.fromRGB(0, 0, 255),
    generatorColor = Color3.fromRGB(221, 51, 255),
    itemColor = Color3.fromRGB(0, 255, 255),
    gearColor = Color3.fromRGB(255, 165, 0),
}
local ESP_LP = LocalPlayer
local ESP_Cache = {}
local ESP_GearCache = {}
local ESP_GenRounds = {}

local KILLER_HITBOX = {
    ["c00lkidd"] = { dura = 0.27, life = 0.27, width = 5, length = 8, height = 5 },
    ["Slasher"] = { dura = 0.35, life = 0.35 },
    ["1x1x1x1"] = { dura = 0.45, life = 0.45 },
    ["JohnDoe"] = { dura = 0.45, life = 0.45 },
    ["John Doe"] = { dura = 0.45, life = 0.45 },
    ["Nosferatu"] = { dura = 0.42, life = 0.42 },
    ["Sixer"] = { dura = 0.42, life = 0.42, distance = 6.0 },
    ["Noli"] = { dura = 0.38, life = 0.38 },
    ["Azure"] = { dura = 0.37, life = 0.37 },
}
local DEFAULT_HITBOX = { dura = 0.26, life = 0.26 }

local LocalCharacter, LocalHumanoid, LocalRoot, SpeedMultipliers, FOVMultipliers
local isPunching = false
local _punchAnimIds = {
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
    ["100725497418533"]=true,["105614318732282"]=true,["106086955212611"]=true,["106131211773069"]=true,
    ["106776364623742"]=true,["107032335460679"]=true,["107640065977686"]=true,["109230267448394"]=true,
    ["111384272984267"]=true,["111918351126361"]=true,["112135252467978"]=true,["112902284724598"]=true,
    ["115194624791339"]=true,["119434518007321"]=true,["120307951"]=true,["121086746534252"]=true,
    ["121255898612475"]=true,["122709416391"]=true,["126355327951215"]=true,["126681776859538"]=true,
    ["126727756047566"]=true,["126830014841198"]=true,["126896426760253"]=true,["129976080405072"]=true,
    ["132243194360714"]=true,["133066252175737"]=true,["133363345661032"]=true,["137314737492715"]=true,
    ["139309647473555"]=true,["139835501033932"]=true,["70483423693126"]=true,["73921036900313"]=true,
    ["77119710693654"]=true,["81639435858902"]=true,["81803417290685"]=true,["82113744478546"]=true,
    ["82691533602949"]=true,["879895330952"]=true,["89448354637442"]=true,["90499469533503"]=true,
    ["91341171001824"]=true,["92173139187970"]=true,["97167027849946"]=true,["98031287364865"]=true,
    ["98456918873918"]=true,["99135633258223"]=true,
}

local isBlocking = false
local _ab_soundIDs = {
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
    ["rbxassetid://10627013904874"]=true,
    ["rbxassetid://102228729296384"]=true,["rbxassetid://104625283622511"]=true,["rbxassetid://104632327472742"]=true,
    ["rbxassetid://105200830849301"]=true,["rbxassetid://106300477136129"]=true,["rbxassetid://109431876587852"]=true,
    ["rbxassetid://110279274881589"]=true,["rbxassetid://112395455254818"]=true,["rbxassetid://113037804008732"]=true,
    ["rbxassetid://114486446625838"]=true,["rbxassetid://118234760889759"]=true,["rbxassetid://119089145505438"]=true,
    ["rbxassetid://119675090901934"]=true,["rbxassetid://120059928759346"]=true,["rbxassetid://12222208"]=true,
    ["rbxassetid://12222225"]=true,["rbxassetid://126131675979001"]=true,["rbxassetid://127324570265084"]=true,
    ["rbxassetid://127793641088496"]=true,["rbxassetid://129249459631748"]=true,["rbxassetid://132596270805754"]=true,
    ["rbxassetid://140258770018994"]=true,["rbxassetid://5569523548"]=true,["rbxassetid://71834552297085"]=true,
    ["rbxassetid://805165833096"]=true,["rbxassetid://81702359653578"]=true,["rbxassetid://81714228693719"]=true,
    ["rbxassetid://823363523051"]=true,["rbxassetid://82336352305186"]=true,["rbxassetid://84116622032112"]=true,
    ["rbxassetid://92445809840331"]=true,
    -- 追加音效（2026-12-18）
    ["rbxassetid://107896395014480"]=true,["rbxassetid://124756851516573"]=true,["rbxassetid://72895340952954"]=true,
    ["rbxassetid://121749379597863"]=true,["rbxassetid://115048167392003"]=true,["rbxassetid://116260865473063"]=true,
    ["rbxassetid://75411347295811"]=true,["rbxassetid://76535454698178"]=true,["rbxassetid://87356807831616"]=true,
    ["rbxassetid://83291352312214"]=true,["rbxassetid://129036021213444"]=true,["rbxassetid://92246890745769"]=true,
    ["rbxassetid://115289171251171"]=true,
}

local SLASHER_ANIM_IDS = {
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

-- 必须放在 ID_DB 之前：ID_DB 里引用了 DUSEKKAR_ANIM_NUMS，
-- 而 local 变量在声明前是 nil，会导致 ID_DB.dusekkar = nil，界面统计时 pairs(nil) 报错
local _DusekkarHookInstalled = false
local DUSEKKAR_ANIM_IDS = { ["rbxassetid://121353303159875"]=true,["rbxassetid://107120030929069"]=true,["rbxassetid://118933622288262"]=true,["rbxassetid://77894750279891"]=true }
-- 其它地方都先把 AnimationId 去掉非数字再比，这里却整串比，执行器返回不带前缀时会直接失配
local DUSEKKAR_ANIM_NUMS = {}
for k in pairs(DUSEKKAR_ANIM_IDS) do DUSEKKAR_ANIM_NUMS[tostring(k):gsub("%D", "")] = true end
-- =====================================================================
-- 统一 ID 库
-- 说明：NIGHTSAKEN 的四张表是实测过的，作为唯一真源，不复制、不改写。
--       DCX 的 131 个 ID 里，48 个与上表重复（已验证），83 个为独有。
--       这 83 个的相邻差值是等差的、且同时出现在动画表和音效表里，
--       高度疑似批量生成，因此单独隔离，默认不参与匹配。
-- =====================================================================
local ID_DB = {
    punch    = _punchAnimIds,
    slash    = SLASHER_ANIM_IDS,
    sound    = _ab_soundIDs,
    dusekkar = DUSEKKAR_ANIM_NUMS,
    unverified = {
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
    },
}

-- 统一成纯数字索引：原表有的带 rbxassetid:// 前缀，有的不带
local ID_SOUND_NUMS = {}
for k in pairs(_ab_soundIDs) do ID_SOUND_NUMS[tostring(k):gsub("%D", "")] = true end
local ID_ANY_ATTACK = {}
for k in pairs(_punchAnimIds) do ID_ANY_ATTACK[k] = true end
for k in pairs(SLASHER_ANIM_IDS) do ID_ANY_ATTACK[k] = true end

local function idNorm(v) return tostring(v or ""):gsub("%D", "") end
local function idIsAttackSound(id)
    local n = idNorm(id)
    if ID_SOUND_NUMS[n] or ID_ANY_ATTACK[n] then return true end
    return QE.UseUnverifiedIDs and ID_DB.unverified[n] == true
end
local function idIsAttackAnim(id)
    local n = idNorm(id)
    if ID_ANY_ATTACK[n] then return true end
    return QE.UseUnverifiedIDs and ID_DB.unverified[n] == true
end

local M1_KEYWORDS = { "swing","slash","m1","swipe","stab","lunge","claw","punch","basicattack","lightattack" }
local _ab_seen, _ab_hooked, _ab_animHooked = {}, {}, {}
local _ab_active = false


local TARGET_ANIMATION_ID = "100725497418533"
local DASHSTAB_ANIM_ID = "89448354637442"
-- 拆成两份文件后，local 变量无法跨文件共享，所以背刺状态统一放进 BS 表。
-- 第一部分（逻辑）和第二部分（界面）拿到的是同一个表，开关才能真正生效。
local BS = {
    Enabled = false, AutoStuds = false, DetectPing = false, MoreDirect = false,
    MoreDirectRN = false, MoreDirectEnd = false, DistCheck = false,
    DistCheckStuds = 7, StartDelay = 0.05, Duration = 0.2,
    BehindStuds = 4, AutoStandStuds = 5.5, AutoRunStuds = 3.4,
    DashstabEnabled = false, DsStartDelay = 0.1,
    Running = false, Doitmate = false, Speed = nil,
}

local autoCoinFlipThread = nil
local shootConn1, shootConn2, shootConn3 = nil, nil, nil

local Library, Options = (function()
    local TweenService = game:GetService("TweenService")
    local Players = game:GetService("Players")
    local UIS = game:GetService("UserInputService")
    local LP = Players.LocalPlayer
    local PG = LP:WaitForChild("PlayerGui")

    local C = {
        bg     = Color3.fromRGB(13, 13, 17),
        side   = Color3.fromRGB(18, 18, 24),
        card   = Color3.fromRGB(24, 24, 32),
        field  = Color3.fromRGB(33, 33, 44),
        field2 = Color3.fromRGB(46, 46, 62),
        line   = Color3.fromRGB(48, 48, 62),
        text   = Color3.fromRGB(234, 234, 242),
        dim    = Color3.fromRGB(140, 140, 160),
        accent = Color3.fromRGB(160, 120, 255),
        gold   = Color3.fromRGB(255, 211, 105),
        off    = Color3.fromRGB(58, 58, 74),
    }
    local FONT  = Enum.Font.Gotham
    local FONTB = Enum.Font.GothamBold

    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props or {}) do o[k] = v end
        if parent then o.Parent = parent end
        return o
    end
    local function round(o, r)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, r or 8)
        c.Parent = o
        return c
    end
    local function outline(o, col, th, tr)
        local s = Instance.new("UIStroke")
        s.Color = col or C.line
        s.Thickness = th or 1
        s.Transparency = tr or 0.3
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = o
        return s
    end
    local function pad(o, t, b, l, r)
        local p = Instance.new("UIPadding")
        p.PaddingTop = UDim.new(0, t or 0)
        p.PaddingBottom = UDim.new(0, b or 0)
        p.PaddingLeft = UDim.new(0, l or 0)
        p.PaddingRight = UDim.new(0, r or 0)
        p.Parent = o
        return p
    end
    local function list(o, gap)
        local l = Instance.new("UIListLayout")
        l.SortOrder = Enum.SortOrder.LayoutOrder
        l.Padding = UDim.new(0, gap or 6)
        l.HorizontalAlignment = Enum.HorizontalAlignment.Left
        l.Parent = o
        return l
    end

    local ORDER = 0
    local function ord()
        ORDER = ORDER + 1
        return ORDER
    end

    -- ==================== 根 GUI ====================
    for _, g in ipairs(PG:GetChildren()) do
        if g.Name == "atheism_UI" then pcall(function() g:Destroy() end) end
    end
    local GUI = mk("ScreenGui", {
        Name = "atheism_UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 150,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, PG)
    if getgenv then getgenv()._atheismGui = GUI end

    local conns = {}
    local function conn(sig, fn)
        local c = sig:Connect(fn)
        table.insert(conns, c)
        return c
    end

    local Options = {}
    local keyPickers = {}
    local listeningPicker = nil
    local menuPicker = nil
    local sliderDrag = nil

    -- ==================== 颜色选择弹窗 ====================
    local function openColorPopup(btn, initCol, cb)
        if getgenv and getgenv()._athColorPopup then
            pcall(function() getgenv()._athColorPopup:Destroy() end)
            getgenv()._athColorPopup = nil
        end
        local holder = mk("Frame", { Name = "ColorPopup", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 80 }, GUI)
        if getgenv then getgenv()._athColorPopup = holder end
        local shade = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 80 }, holder)
        shade.MouseButton1Click:Connect(function()
            pcall(function() holder:Destroy() end)
            if getgenv and getgenv()._athColorPopup == holder then getgenv()._athColorPopup = nil end
        end)

        local cam = workspace.CurrentCamera
        local vs = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        local px = math.clamp(btn.AbsolutePosition.X - 170, 8, math.max(8, vs.X - 228))
        local py = math.clamp(btn.AbsolutePosition.Y + btn.AbsoluteSize.Y + 6, 8, math.max(8, vs.Y - 174))
        local p = mk("Frame", { Position = UDim2.fromOffset(px, py), Size = UDim2.fromOffset(220, 164), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 81 }, holder)
        round(p, 10)
        outline(p, C.line, 1, 0.1)
        local preview = mk("Frame", { Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(196, 26), BackgroundColor3 = initCol, BorderSizePixel = 0, ZIndex = 82 }, p)
        round(preview, 6)
        outline(preview, C.line, 1, 0.4)

        local col = initCol
        local dragFn = nil
        local c1 = UIS.InputChanged:Connect(function(inp)
            if not dragFn then return end
            local t = inp.UserInputType
            if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then dragFn(inp.Position.X) end
        end)
        local c2 = UIS.InputEnded:Connect(function(inp)
            local t = inp.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then dragFn = nil end
        end)
        table.insert(conns, c1)
        table.insert(conns, c2)

        local function commit()
            preview.BackgroundColor3 = col
            if cb then task.spawn(function() pcall(cb, col) end) end
        end
        local tags = { "R", "G", "B" }
        for i = 1, 3 do
            local y = 44 + (i - 1) * 36
            mk("TextLabel", { Position = UDim2.fromOffset(12, y), Size = UDim2.fromOffset(16, 24), BackgroundTransparency = 1, Text = tags[i], TextColor3 = C.dim, Font = FONTB, TextSize = 12, ZIndex = 82 }, p)
            local track = mk("Frame", { Position = UDim2.fromOffset(32, y + 10), Size = UDim2.fromOffset(164, 6), BackgroundColor3 = C.off, BorderSizePixel = 0, ZIndex = 82 }, p)
            round(track, 3)
            local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 83 }, track)
            round(fill, 3)
            local knob = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.fromRGB(245, 245, 250), BorderSizePixel = 0, ZIndex = 84 }, track)
            round(knob, 6)
            local hit = mk("TextButton", { Position = UDim2.fromOffset(32, y), Size = UDim2.fromOffset(164, 26), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 85 }, p)

            local function chan()
                if i == 1 then return col.R elseif i == 2 then return col.G else return col.B end
            end
            local function paintBar()
                local a = chan()
                fill.Size = UDim2.new(a, 0, 1, 0)
                knob.Position = UDim2.new(a, 0, 0.5, 0)
            end
            local function setX(x)
                local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
                local r, g, b = col.R, col.G, col.B
                if i == 1 then r = rel elseif i == 2 then g = rel else b = rel end
                col = Color3.new(r, g, b)
                paintBar()
                commit()
            end
            hit.InputBegan:Connect(function(inp)
                local t = inp.UserInputType
                if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
                    dragFn = setX
                    setX(inp.Position.X)
                end
            end)
            paintBar()
        end
    end

    local function addColorSwatch(parent, anchorX, offsetX, key, opts)
        opts = opts or {}
        local col = opts.Default or Color3.new(1, 1, 1)
        local b = mk("TextButton", {
            AnchorPoint = Vector2.new(anchorX, 0.5),
            Position = UDim2.new(anchorX, offsetX, 0.5, 0),
            Size = UDim2.fromOffset(20, 20),
            BackgroundColor3 = col,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 2,
        }, parent)
        round(b, 6)
        outline(b, C.line, 1, 0.2)
        b.MouseButton1Click:Connect(function()
            openColorPopup(b, col, function(c)
                col = c
                b.BackgroundColor3 = c
                if opts.Callback then pcall(opts.Callback, c) end
            end)
        end)
        return b
    end

    local function addKeyPicker(parent, offsetX, key, opts, ctl)
        opts = opts or {}
        local btn = mk("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, offsetX, 0.5, 0),
            Size = UDim2.fromOffset(36, 20),
            BackgroundColor3 = C.field,
            BorderSizePixel = 0,
            Text = tostring(opts.Default or "G"),
            TextColor3 = C.dim,
            TextSize = 11,
            Font = FONTB,
            AutoButtonColor = false,
            ZIndex = 3,
        }, parent)
        round(btn, 6)
        outline(btn, C.line, 1, 0.5)
        local obj = { Key = tostring(opts.Default or "G"), Button = btn, Ctl = ctl, Sync = opts.SyncToggleState and opts.Mode == "Toggle" }
        table.insert(keyPickers, obj)
        if key == "MenuKeybind" then
            menuPicker = obj
            Options.MenuKeybind = obj
        end
        btn.MouseButton1Click:Connect(function()
            listeningPicker = obj
            btn.Text = "..."
            btn.TextColor3 = C.accent
        end)
        return obj
    end

    -- ==================== 控件 ====================
    local function makeToggle(parent, key, opts)
        opts = opts or {}
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = ord() }, parent)
        local lbl = mk("TextLabel", {
            Size = UDim2.new(1, -50, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(opts.Text or key),
            TextColor3 = C.text,
            Font = FONT,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local right = mk("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(44, 30), BackgroundTransparency = 1 }, row)
        local sw = mk("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(36, 20),
            BackgroundColor3 = C.off,
            BorderSizePixel = 0,
        }, right)
        round(sw, 10)
        local knob = mk("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = Color3.fromRGB(238, 238, 246), BorderSizePixel = 0 }, sw)
        round(knob, 7)
        local hit = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5 }, sw)

        local state = { v = opts.Default == true }
        local function apply(v, fire)
            state.v = v and true or false
            TweenService:Create(sw, TweenInfo.new(0.12), { BackgroundColor3 = state.v and C.accent or C.off }):Play()
            TweenService:Create(knob, TweenInfo.new(0.12), { Position = state.v and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7) }):Play()
            if fire and opts.Callback then task.spawn(function() pcall(opts.Callback, state.v) end) end
        end
        hit.MouseButton1Click:Connect(function() apply(not state.v, true) end)
        sw.BackgroundColor3 = state.v and C.accent or C.off
        knob.Position = state.v and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)

        local ctl = {}
        function ctl:Set(v) apply(v, true) end
        function ctl:SetValue(v) apply(v, true) end
        function ctl:Get() return state.v end
        function ctl:AddColorPicker(k, o)
            right.Size = UDim2.fromOffset(72, 30)
            lbl.Size = UDim2.new(1, -78, 1, 0)
            return addColorSwatch(right, 0, 2, k, o)
        end
        function ctl:AddKeyPicker(k, o)
            right.Size = UDim2.fromOffset(86, 30)
            lbl.Size = UDim2.new(1, -92, 1, 0)
            return addKeyPicker(right, -42, k, o, ctl)
        end
        return ctl
    end

    local function makeSlider(parent, key, opts)
        opts = opts or {}
        local minV = tonumber(opts.Min) or 0
        local maxV = tonumber(opts.Max) or 100
        if maxV == minV then maxV = minV + 1 end
        local dec = math.max(0, math.min(6, tonumber(opts.Rounding) or 0))
        local mult = 10 ^ dec
        local cur = tonumber(opts.Default) or minV

        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, LayoutOrder = ord() }, parent)
        mk("TextLabel", {
            Size = UDim2.new(1, -46, 0, 18),
            BackgroundTransparency = 1,
            Text = tostring(opts.Text or key),
            TextColor3 = C.text,
            Font = FONT,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local valLbl = mk("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.fromOffset(46, 18),
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = C.dim,
            Font = FONTB,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
        }, row)
        local track = mk("Frame", { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = C.off, BorderSizePixel = 0 }, row)
        round(track, 3)
        local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, track)
        round(fill, 3)
        local knob = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromRGB(240, 240, 248), BorderSizePixel = 0, ZIndex = 2 }, track)
        round(knob, 7)
        local hit = mk("TextButton", { Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 3 }, row)

        local function quant(v) return math.floor(v * mult + 0.5) / mult end
        local function paint()
            local a = math.clamp((cur - minV) / (maxV - minV), 0, 1)
            fill.Size = UDim2.new(a, 0, 1, 0)
            knob.Position = UDim2.new(a, 0, 0.5, 0)
            valLbl.Text = string.format("%." .. dec .. "f", cur)
        end
        local function setV(v, fire)
            cur = quant(math.clamp(v, minV, maxV))
            paint()
            if fire and opts.Callback then task.spawn(function() pcall(opts.Callback, cur) end) end
        end
        local function fromX(x)
            local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
            setV(minV + (maxV - minV) * rel, true)
        end
        hit.InputBegan:Connect(function(inp)
            local t = inp.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
                sliderDrag = fromX
                fromX(inp.Position.X)
            end
        end)
        paint()
        local ctl = {}
        function ctl:Set(v) setV(tonumber(v) or minV, true) end
        function ctl:SetValue(v) setV(tonumber(v) or minV, true) end
        function ctl:Get() return cur end
        return ctl
    end

    local function makeDropdown(parent, key, opts)
        opts = opts or {}
        local vals = {}
        if type(opts.Values) == "table" then
            if #opts.Values > 0 then
                for _, v in ipairs(opts.Values) do vals[#vals + 1] = tostring(v) end
            else
                for k in pairs(opts.Values) do vals[#vals + 1] = tostring(k) end
            end
        end
        local cur = opts.Default ~= nil and tostring(opts.Default) or (vals[1] or "")
        local baseH = 44
        local itemH = 26
        local bodyH = #vals * itemH

        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, baseH), BackgroundTransparency = 1, LayoutOrder = ord() }, parent)
        mk("TextLabel", {
            Size = UDim2.new(1, 0, 0, 14),
            BackgroundTransparency = 1,
            Text = tostring(opts.Text or key),
            TextColor3 = C.dim,
            Font = FONT,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local head = mk("TextButton", { Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.field, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, row)
        round(head, 7)
        outline(head, C.line, 1, 0.55)
        local txt = mk("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -34, 1, 0),
            BackgroundTransparency = 1,
            Text = cur,
            TextColor3 = C.text,
            Font = FONT,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, head)
        local arrow = mk("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(16, 28),
            BackgroundTransparency = 1,
            Text = "▼",
            TextColor3 = C.dim,
            Font = FONTB,
            TextSize = 9,
        }, head)
        local body = mk("Frame", { Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, bodyH), BackgroundColor3 = C.field, BorderSizePixel = 0, Visible = false }, row)
        round(body, 7)
        pad(body, 2, 2, 8, 8)
        list(body, 0)

        local function closeBody()
            body.Visible = false
            row.Size = UDim2.new(1, 0, 0, baseH)
            arrow.Text = "▼"
        end
        local function openBody()
            body.Visible = true
            row.Size = UDim2.new(1, 0, 0, baseH + bodyH + 2)
            arrow.Text = "▲"
        end
        head.MouseButton1Click:Connect(function()
            if body.Visible then closeBody() else openBody() end
        end)
        local function setVal(v, fire)
            cur = tostring(v)
            txt.Text = cur
            if fire and opts.Callback then task.spawn(function() pcall(opts.Callback, cur) end) end
        end
        for i, v in ipairs(vals) do
            local b = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, itemH),
                BackgroundTransparency = 1,
                Text = tostring(v),
                TextColor3 = C.text,
                Font = FONT,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false,
                LayoutOrder = i,
            }, body)
            b.MouseButton1Click:Connect(function()
                setVal(v, true)
                closeBody()
            end)
        end
        local ctl = {}
        function ctl:Set(v) setVal(v, false) end
        function ctl:SetValue(v) setVal(v, true) end
        function ctl:Get() return cur end
        return ctl
    end
    local function makeInput(parent, key, opts)
        opts = opts or {}
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, LayoutOrder = ord() }, parent)
        mk("TextLabel", {
            Size = UDim2.new(1, 0, 0, 14),
            BackgroundTransparency = 1,
            Text = tostring(opts.Text or key),
            TextColor3 = C.dim,
            Font = FONT,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local box = mk("TextBox", {
            Position = UDim2.fromOffset(0, 16),
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = C.field,
            BorderSizePixel = 0,
            Text = tostring(opts.Default or ""),
            PlaceholderText = tostring(opts.Placeholder or ""),
            PlaceholderColor3 = Color3.fromRGB(96, 96, 116),
            TextColor3 = C.text,
            Font = FONT,
            TextSize = 12,
            ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        round(box, 7)
        outline(box, C.line, 1, 0.6)
        local p = Instance.new("UIPadding")
        p.PaddingLeft = UDim.new(0, 8)
        p.PaddingRight = UDim.new(0, 8)
        p.Parent = box
        local function fire()
            local v = tostring(box.Text or "")
            if opts.Numeric then
                v = (v:gsub("[^%d%.%-]", ""))
                box.Text = v
            end
            if opts.Callback then task.spawn(function() pcall(opts.Callback, v) end) end
        end
        box.FocusLost:Connect(function() fire() end)
        return box
    end

    local function makeButton(parent, opts)
        opts = opts or {}
        local btn = mk("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = C.field,
            BorderSizePixel = 0,
            Text = tostring(opts.Text or "按钮"),
            TextColor3 = C.text,
            Font = FONTB,
            TextSize = 12,
            AutoButtonColor = false,
            LayoutOrder = ord(),
        }, parent)
        round(btn, 7)
        outline(btn, C.line, 1, 0.5)
        btn.MouseEnter:Connect(function() btn.BackgroundColor3 = C.field2 end)
        btn.MouseLeave:Connect(function() btn.BackgroundColor3 = C.field end)
        btn.MouseButton1Click:Connect(function()
            if opts.Func then task.spawn(function() pcall(opts.Func) end) end
        end)
        return btn
    end

    local function makeLabel(parent, text, para)
        if para then
            local lbl = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = tostring(text or ""),
                TextColor3 = C.dim,
                Font = FONT,
                TextSize = 12,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                LayoutOrder = ord(),
            }, parent)
            return { AddColorPicker = function() return nil end, AddKeyPicker = function() return nil end }
        end
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = ord() }, parent)
        mk("TextLabel", {
            Size = UDim2.new(1, -44, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(text or ""),
            TextColor3 = C.text,
            Font = FONT,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local ctl = {}
        function ctl:AddColorPicker(k, o) return addColorSwatch(row, 1, 0, k, o) end
        function ctl:AddKeyPicker(k, o) return addKeyPicker(row, 0, k, o, nil) end
        return ctl
    end

    local makeGroup
    function makeGroup(col, title)
        local g = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = C.card,
            BorderSizePixel = 0,
            LayoutOrder = ord(),
        }, col)
        round(g, 10)
        outline(g, C.line, 1, 0.6)
        pad(g, 8, 10, 12, 12)
        list(g, 6)

        local th = mk("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = ord() }, g)
        mk("Frame", { Size = UDim2.fromOffset(3, 12), Position = UDim2.new(0, 0, 0.5, -6), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, th)
        mk("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -10, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(title or ""),
            TextColor3 = C.dim,
            Font = FONTB,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, th)

        local ctl = {}
        function ctl:AddToggle(k, o) return makeToggle(g, k, o) end
        function ctl:AddSlider(k, o) return makeSlider(g, k, o) end
        function ctl:AddDropdown(k, o) return makeDropdown(g, k, o) end
        function ctl:AddInput(k, o) return makeInput(g, k, o) end
        function ctl:AddButton(o) return makeButton(g, o) end
        function ctl:AddLabel(t, p) return makeLabel(g, t, p) end
        return ctl
    end

    -- ==================== 主面板 ====================
    local W, H = 760, 520
    local ROOT = mk("Frame", {
        Name = "Panel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(W, 0),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
    }, GUI)
    round(ROOT, 14)
    local rootStroke = outline(ROOT, C.line, 1.5, 0.1)

    local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1 }, ROOT)
    mk("TextLabel", { Position = UDim2.fromOffset(16, 0), Size = UDim2.fromOffset(24, 50), BackgroundTransparency = 1, Text = "★", TextColor3 = C.gold, TextSize = 22, Font = FONTB }, header)
    mk("TextLabel", { Position = UDim2.fromOffset(42, 0), Size = UDim2.fromOffset(96, 50), BackgroundTransparency = 1, Text = "atheism", TextColor3 = C.text, TextSize = 20, Font = FONTB, TextXAlignment = Enum.TextXAlignment.Left }, header)
    mk("TextLabel", { Position = UDim2.fromOffset(140, 0), Size = UDim2.fromOffset(180, 50), BackgroundTransparency = 1, Text = "Forsaken · v0.4.0", TextColor3 = C.dim, TextSize = 11, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left }, header)
    mk("Frame", { Position = UDim2.new(0, 0, 0, 50), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.line, BackgroundTransparency = 0.45, BorderSizePixel = 0 }, ROOT)

    local closeBtn = mk("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0, 25),
        Size = UDim2.fromOffset(32, 26),
        BackgroundColor3 = C.field,
        BorderSizePixel = 0,
        Text = "—",
        TextColor3 = C.dim,
        TextSize = 14,
        Font = FONTB,
        AutoButtonColor = false,
    }, header)
    round(closeBtn, 8)

    local side = mk("Frame", { Position = UDim2.fromOffset(0, 51), Size = UDim2.fromOffset(150, H - 51), BackgroundColor3 = C.side, BorderSizePixel = 0 }, ROOT)
    local sideList = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, side)
    pad(sideList, 8, 8, 8, 8)
    list(sideList, 4)
    mk("TextLabel", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 8, 1, -6),
        Size = UDim2.fromOffset(120, 16),
        BackgroundTransparency = 1,
        Text = "v0.4.0",
        TextColor3 = Color3.fromRGB(84, 84, 102),
        Font = FONT,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
    }, side)

    local content = mk("Frame", { Position = UDim2.fromOffset(151, 51), Size = UDim2.fromOffset(W - 151, H - 51), BackgroundTransparency = 1 }, ROOT)

    local tabFrames = {}
    local function makeColumn(parent, x)
        local sf = mk("ScrollingFrame", {
            Position = UDim2.fromOffset(x, 8),
            Size = UDim2.fromOffset(290, H - 51 - 16),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = C.accent,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ClipsDescendants = true,
        }, parent)
        list(sf, 10)
        return sf
    end

    local window = {}
    function window:AddTab(name, icon)
        local btn = mk("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = C.side,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = ord(),
        }, sideList)
        round(btn, 8)
        local bar = mk("Frame", { Size = UDim2.fromOffset(3, 16), Position = UDim2.new(0, 0, 0.5, -8), BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false }, btn)
        round(bar, 1)
        local lbl = mk("TextLabel", {
            Position = UDim2.fromOffset(15, 0),
            Size = UDim2.new(1, -19, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(name),
            TextColor3 = C.dim,
            TextSize = 13,
            Font = FONT,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, btn)

        local frame = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, content)
        local colL = makeColumn(frame, 10)
        local colR = makeColumn(frame, 308)

        local tab = { Frame = frame, Left = colL, Right = colR, Button = btn, Bar = bar, Label = lbl }
        local function select()
            for _, t in ipairs(tabFrames) do
                t.Frame.Visible = false
                t.Button.BackgroundColor3 = C.side
                t.Bar.Visible = false
                t.Label.TextColor3 = C.dim
                t.Label.Font = FONT
            end
            frame.Visible = true
            btn.BackgroundColor3 = C.field
            bar.Visible = true
            lbl.TextColor3 = C.text
            lbl.Font = FONTB
        end
        btn.MouseButton1Click:Connect(select)
        table.insert(tabFrames, tab)
        if #tabFrames == 1 then select() end

        function tab:AddLeftGroupbox(title, ic) return makeGroup(colL, title) end
        function tab:AddRightGroupbox(title, ic) return makeGroup(colR, title) end
        return tab
    end

    -- ==================== 展开 / 收起 ====================
    local panelOpen = false
    local starBtn, starLbl
    local function setPanel(v)
        v = v and true or false
        if panelOpen == v then return end
        panelOpen = v
        if v then
            ROOT.Size = UDim2.fromOffset(W, 0)
            rootStroke.Transparency = 1
            ROOT.Visible = true
            TweenService:Create(rootStroke, TweenInfo.new(0.2), { Transparency = 0.1 }):Play()
            TweenService:Create(ROOT, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(W, H) }):Play()
        else
            -- 高度收到 0 时描边仍会画出 1px 横线，这里先把描边隐掉
            rootStroke.Transparency = 1
            TweenService:Create(ROOT, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.fromOffset(W, 0) }):Play()
            task.delay(0.17, function()
                if not panelOpen then
                    ROOT.Visible = false
                    ROOT.Size = UDim2.fromOffset(W, 0)
                end
            end)
        end
        if starBtn then
            TweenService:Create(starBtn, TweenInfo.new(0.15), { BackgroundColor3 = v and Color3.fromRGB(104, 104, 122) or Color3.fromRGB(74, 74, 84) }):Play()
            starLbl.TextColor3 = v and C.gold or Color3.fromRGB(222, 222, 230)
        end
    end
    closeBtn.MouseButton1Click:Connect(function() setPanel(false) end)

    -- ==================== 灰色圆形星标悬浮按钮 ====================
    ;(function()
        local SIZE = 54
        local cam = workspace.CurrentCamera
        local vs = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        local pos
        local function clamp(p)
            local vs2 = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or vs
            return Vector2.new(
                math.clamp(p.X, 4, math.max(4, vs2.X - SIZE - 4)),
                math.clamp(p.Y, 4, math.max(4, vs2.Y - SIZE - 4)))
        end
        local saved = getgenv and getgenv()._atheismBtnPos
        if type(saved) == "table" and type(saved.x) == "number" and type(saved.y) == "number" then
            pos = clamp(Vector2.new(saved.x, saved.y))
        else
            pos = clamp(Vector2.new(16, vs.Y * 0.5 - SIZE * 0.5))
        end
        starBtn = mk("TextButton", {
            Name = "StarButton",
            Size = UDim2.fromOffset(SIZE, SIZE),
            Position = UDim2.fromOffset(math.floor(pos.X), math.floor(pos.Y)),
            BackgroundColor3 = Color3.fromRGB(74, 74, 84),
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Active = true,
            ZIndex = 20,
        }, GUI)
        round(starBtn, 27)
        outline(starBtn, Color3.fromRGB(126, 126, 146), 2, 0.35)
        starLbl = mk("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "★",
            TextColor3 = Color3.fromRGB(222, 222, 230),
            TextSize = 26,
            Font = FONTB,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
        }, starBtn)

        local dragging, moved = false, false
        local lastPos, pressPos
        starBtn.InputBegan:Connect(function(inp)
            local t = inp.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
                dragging = true
                moved = false
                lastPos = inp.Position
                pressPos = inp.Position
                pos = Vector2.new(starBtn.AbsolutePosition.X, starBtn.AbsolutePosition.Y)
            end
        end)
        conn(UIS.InputChanged, function(inp)
            if not dragging then return end
            local t = inp.UserInputType
            if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then return end
            local d = inp.Position - (lastPos or inp.Position)
            lastPos = inp.Position
            if (inp.Position - pressPos).Magnitude > 6 then moved = true end
            if moved then
                pos = clamp(pos + Vector2.new(d.X, d.Y))
                starBtn.Position = UDim2.fromOffset(math.floor(pos.X), math.floor(pos.Y))
            end
        end)
        conn(UIS.InputEnded, function(inp)
            local t = inp.UserInputType
            if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
            if dragging and moved and getgenv then
                getgenv()._atheismBtnPos = { x = math.floor(pos.X), y = math.floor(pos.Y) }
            end
            dragging = false
        end)
        starBtn.MouseButton1Click:Connect(function()
            if moved then
                moved = false
                return
            end
            setPanel(not panelOpen)
        end)
    end)()

    -- ==================== 拖动滑块 / 快捷键监听 ====================
    conn(UIS.InputChanged, function(inp)
        if not sliderDrag then return end
        local t = inp.UserInputType
        if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
            sliderDrag(inp.Position.X)
        end
    end)
    conn(UIS.InputEnded, function(inp)
        local t = inp.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            sliderDrag = nil
        end
    end)
    conn(UIS.InputBegan, function(inp)
        if listeningPicker then
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                local obj = listeningPicker
                listeningPicker = nil
                obj.Key = inp.KeyCode.Name
                obj.Button.Text = obj.Key
                obj.Button.TextColor3 = C.dim
            end
            return
        end
        if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if UIS:GetFocusedTextBox() then return end
        local k = inp.KeyCode.Name
        for _, obj in ipairs(keyPickers) do
            if obj.Key == k and obj.Button and obj.Button.Parent then
                if obj == menuPicker then
                    setPanel(not panelOpen)
                elseif obj.Sync and obj.Ctl then
                    obj.Ctl:Set(not obj.Ctl:Get())
                end
            end
        end
    end)

    -- ==================== Library 接口 ====================
    local Library = {}
    Library.Options = Options
    Library.ToggleKeybind = nil

    function Library:CreateWindow(cfg)
        return window
    end

    local unloadFns = {}
    function Library:OnUnload(fn)
        table.insert(unloadFns, fn)
    end

    function Library:Unload()
        for _, fn in ipairs(unloadFns) do pcall(fn) end
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        table.clear(conns)
        if getgenv and getgenv()._athColorPopup then
            pcall(function() getgenv()._athColorPopup:Destroy() end)
            getgenv()._athColorPopup = nil
        end
        pcall(function() GUI:Destroy() end)
        if getgenv and getgenv()._atheismGui == GUI then getgenv()._atheismGui = nil end
    end

    Library.SetPanel = setPanel
    return Library, Options
end)()


local Window = Library:CreateWindow({
    Title = "atheism",
    Footer = "atheism v0.4.0 · Forsaken",
})
local Tabs = {
    Block = Window:AddTab("自动格挡", "shield"),
    Combat = Window:AddTab("战斗", "swords"),
    Survival = Window:AddTab("生存", "user"),
    Killer = Window:AddTab("杀手", "skull"),
    ESP = Window:AddTab("透视", "eye"),
    Misc = Window:AddTab("杂项", "box"),
    Backstab = Window:AddTab("自动背刺", "zap"),
    Stamina = Window:AddTab("体力调节", "heart-pulse"),
    ["UI Settings"] = Window:AddTab("界面设置", "settings"),
}

-- FEATURES & LOGIC
local function log(msg) if CONFIG.DEBUG then warn("[NS] " .. tostring(msg)) end end

local function getRemote()
    if _remote and _remote.Parent then return _remote end
    -- 失败缓存：避免每帧/每次循环都走 WaitForChild 链，把线程卡住最多 25 秒
    if _remoteFailedAt and (os.clock() - _remoteFailedAt) < 3 then return nil end
    local ok, re = pcall(function()
        local mods = ReplicatedStorage:FindFirstChild("Modules")
        local net = mods and mods:FindFirstChild("Network")
        if net then
            -- 原版 Forsaken 是 Network/Network/RemoteEvent，部分版本是 Network/RemoteEvent，两种都试
            local deep = net:FindFirstChild("Network")
            local fromDeep = deep and deep:FindFirstChild("RemoteEvent")
            if fromDeep then return fromDeep end
            local direct = net:FindFirstChild("RemoteEvent")
            if direct then return direct end
        end
        -- 复刻服兜底：ReplicatedStorage 里任意名为 RemoteEvent 的 RemoteEvent
        for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
            if d:IsA("RemoteEvent") and d.Name == "RemoteEvent" then return d end
        end
        return nil
    end)
    if ok and re then
        _remote = re
        QE._remotePath = re:GetFullName()
        return re
    end
    _remoteFailedAt = os.clock()
    return nil
end

local FB_SAVED = nil
local FB_INVOKED = false

local function applyFullbright()
    if not MISC.Fullbright then return end
    pcall(function()
        if not FB_SAVED then
            FB_SAVED = {
                Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
                Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
                EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
                EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
                FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
                GlobalShadows = Lighting.GlobalShadows,
            }
        end
        Lighting.Brightness = 1.5
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(128, 128, 128)
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        Lighting.EnvironmentDiffuseScale = 0.5
        Lighting.EnvironmentSpecularScale = 0.5
        Lighting.FogEnd = 1e100
        Lighting.FogStart = 0
        Lighting.GlobalShadows = false
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("Atmosphere") or e:IsA("BloomEffect")
            or e:IsA("ColorCorrectionEffect") or e:IsA("BlurEffect")
            or e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect") then
                e:Destroy()
            end
        end
        if not FB_INVOKED then
            FB_INVOKED = true
            local mods = ReplicatedStorage:FindFirstChild("Modules")
            local net = mods and mods:FindFirstChild("Network")
            local net2 = net and net:FindFirstChild("Network")   -- 原来少了这一层，rf 永远为 nil
            local rf = net2 and net2:FindFirstChild("RemoteFunction")
            if rf then pcall(function() rf:InvokeServer("GetCurrentLighting") end) end
        end
    end)
end

local function setFullbright(on)
    MISC.Fullbright = on and true or false
    if MISC.Fullbright then
        applyFullbright()
    else
        pcall(function()
            if FB_SAVED then
                for k, v in pairs(FB_SAVED) do pcall(function() Lighting[k] = v end) end
                FB_SAVED = nil
            end
            FB_INVOKED = false
        end)
    end
end

local _fbReapply = false
Lighting.ChildAdded:Connect(function()
    if Halted or not MISC.Fullbright or _fbReapply then return end
    _fbReapply = true   -- 防止每加一个特效就排队一次重刷，形成刷屏/死循环
    task.delay(1, function()
        _fbReapply = false
        if MISC.Fullbright and not Halted then applyFullbright() end
    end)
end)

local staminaBackup = nil

local function staminaModule()
    local sys = ReplicatedStorage:FindFirstChild("Systems")
    local chr = sys and sys:FindFirstChild("Character")
    local gm = chr and chr:FindFirstChild("Game")
    local sp = gm and gm:FindFirstChild("Sprinting")
    if not sp then return nil end
    local ok, m = pcall(require, sp)
    if not ok or type(m) ~= "table" then return nil end
    if not m.DefaultsSet and type(m.Init) == "function" then pcall(function() m.Init() end) end
    return m
end

local function stamFire(m)
    if m.__staminaChangedEvent then pcall(function() m.__staminaChangedEvent:Fire() end) end
end

local function applyInfStamina()
    pcall(function()
        local m = staminaModule()
        if not m then return end
        -- 只在第一次记录，之后一直用这份原值来还原
        if not staminaBackup then
            staminaBackup = {
                StaminaLoss = m.StaminaLoss,
                StaminaGain = m.StaminaGain,
                MaxStamina = m.MaxStamina,
                StaminaLossDisabled = m.StaminaLossDisabled,
                StaminaCap = m.StaminaCap,
            }
        end
        local cap = tonumber(MISC.StaminaMax) or 999
        m.StaminaLoss = 0
        m.StaminaGain = cap
        m.MaxStamina = cap
        m.StaminaLossDisabled = true
        if type(m.Stamina) == "number" and m.Stamina < cap then m.Stamina = cap end
        if type(m.StaminaCap) == "number" then m.StaminaCap = cap end
        stamFire(m)
    end)
end

local function restoreStamina()
    local m = staminaModule()
    if m and staminaBackup then
        m.StaminaLoss = staminaBackup.StaminaLoss
        m.StaminaGain = staminaBackup.StaminaGain
        m.MaxStamina = staminaBackup.MaxStamina
        m.StaminaLossDisabled = staminaBackup.StaminaLossDisabled
        m.StaminaCap = staminaBackup.StaminaCap
        -- 开了无限体力后体力被拉到上限，这里压回原上限，否则关了仍然满条
        local mx = tonumber(m.MaxStamina) or 100
        if type(m.Stamina) == "number" and m.Stamina > mx then m.Stamina = mx end
        stamFire(m)
    end
    staminaBackup = nil
end

local function startInfStamina()
    if staminaThread then return end
    staminaThread = task.spawn(function()
        while MISC.InfStamina do
            applyInfStamina()
            task.wait(0.3)
        end
        staminaThread = nil
    end)
end

local function stopInfStamina()
    if staminaThread then pcall(task.cancel, staminaThread); staminaThread = nil end
    pcall(restoreStamina)
end

local function setInfStamina(on)
    MISC.InfStamina = on
    if on then applyInfStamina(); startInfStamina() else stopInfStamina() end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.delay(1.5, function()
        if MISC.InfStamina then
            staminaBackup = nil   -- 新角色是新模块，重新记录原值
            applyInfStamina()
            if not staminaThread then startInfStamina() end
        end
    end)
end)

local function applyFOV()
    if Halted or not FOV_Active then return end
    local cam = workspace.CurrentCamera
    if cam and math.abs(cam.FieldOfView - FOVValue) > 0.01 then
        pcall(function() cam.FieldOfView = FOVValue end)
    end
end

pcall(function() RunService:UnbindFromRenderStep("NS_FOV_BIND") end)
pcall(function()
    RunService:BindToRenderStep("NS_FOV_BIND", Enum.RenderPriority.Camera.Value + 1000, applyFOV)
end)

local fovCamConn = nil
local function hookCameraFOV(cam)
    if fovCamConn then pcall(function() fovCamConn:Disconnect() end); fovCamConn = nil end
    if not cam then return end
    pcall(function()
        fovCamConn = cam:GetPropertyChangedSignal("FieldOfView"):Connect(function()
            if FOV_Active and math.abs(cam.FieldOfView - FOVValue) > 0.01 then
                pcall(function() cam.FieldOfView = FOVValue end)
            end
        end)
    end)
end

hookCameraFOV(workspace.CurrentCamera)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    hookCameraFOV(workspace.CurrentCamera)
    applyFOV()
end)

local function setFOV(v)
    FOVValue = math.clamp(tonumber(v) or FOV_DEFAULT, MIN_FOV, MAX_FOV)
    MISC.FOV = FOVValue
    FOV_Active = true
    applyFOV()
end

local function resetFOV()
    FOV_Active = false          -- 关键：真正“还原”，而不是把 FOV 设成最大值
    local cam = workspace.CurrentCamera
    if cam then pcall(function() cam.FieldOfView = FOV_DEFAULT end) end
end
task.defer(applyFOV)

local function lgSaveProp(o, p)
    if not LG.saved[o] then LG.saved[o] = {} end
    if LG.saved[o][p] == nil then
        local ok, v = pcall(function() return o[p] end)
        if ok then LG.saved[o][p] = v end
    end
end

local function lgSaveDestroy(o)
    if LG.destroyed[o] then return end
    local parent = o.Parent; if not parent then return end
    local ok, c = pcall(function() return o:Clone() end)
    if ok and c then LG.destroyed[o] = {Clone = c, Parent = parent} end
end

local function lgOpt(v)
    if not LG.enabled then return end
    if v:IsA("BasePart") then
        for _, p in ipairs({"CastShadow","Material","Reflectance","BackSurface","BottomSurface","FrontSurface","LeftSurface","RightSurface","TopSurface"}) do lgSaveProp(v, p) end
        v.CastShadow = false; v.Material = Enum.Material.Plastic; v.Reflectance = 0
        v.BackSurface = Enum.SurfaceType.SmoothNoOutlines; v.BottomSurface = Enum.SurfaceType.SmoothNoOutlines
        v.FrontSurface = Enum.SurfaceType.SmoothNoOutlines; v.LeftSurface = Enum.SurfaceType.SmoothNoOutlines
        v.RightSurface = Enum.SurfaceType.SmoothNoOutlines; v.TopSurface = Enum.SurfaceType.SmoothNoOutlines
    elseif v:IsA("Decal") then
        lgSaveProp(v, "Transparency"); lgSaveProp(v, "Texture")
        v.Transparency = 1; v.Texture = ""
    elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
        lgSaveProp(v, "Lifetime"); v.Lifetime = NumberRange.new(0)
    elseif v:IsA("ForceField") or v:IsA("Sparkles") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Beam") then
        lgSaveDestroy(v); v:Destroy()
    end
end
local function EnableLG()
    if LG.enabled then return end
    LG.enabled = true
    local T = workspace:FindFirstChildWhichIsA("Terrain")
    if T then
        LG.terrainSaved = {WaterWaveSize = T.WaterWaveSize, WaterWaveSpeed = T.WaterWaveSpeed, WaterReflectance = T.WaterReflectance, WaterTransparency = T.WaterTransparency}
        T.WaterWaveSize = 0; T.WaterWaveSpeed = 0; T.WaterReflectance = 0; T.WaterTransparency = 1
    end
    LG.lightSaved = {GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart}
    Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9; Lighting.FogStart = 9e9
    pcall(function() settings().Rendering.QualityLevel = 1 end)
    for _, v in pairs(workspace:GetDescendants()) do pcall(lgOpt, v) end
    for _, v in pairs(Lighting:GetDescendants()) do if v:IsA("PostEffect") then lgSaveProp(v, "Enabled"); v.Enabled = false end end
    LG.conn = workspace.DescendantAdded:Connect(function(v)
        if not LG.enabled then return end
        task.defer(function() pcall(lgOpt, v) end)
    end)
end

local function DisableLG()
    if not LG.enabled then return end
    LG.enabled = false
    if LG.conn then LG.conn:Disconnect(); LG.conn = nil end
    for o, props in pairs(LG.saved) do
        if o and o.Parent then for p, v in pairs(props) do pcall(function() o[p] = v end) end end
    end
    for _, d in pairs(LG.destroyed) do
        if d.Clone and d.Parent and d.Parent.Parent then pcall(function() d.Clone.Parent = d.Parent end) end
    end
    local T = workspace:FindFirstChildWhichIsA("Terrain")
    if T then for k, v in pairs(LG.terrainSaved) do pcall(function() T[k] = v end) end end
    for k, v in pairs(LG.lightSaved) do pcall(function() Lighting[k] = v end) end
    table.clear(LG.saved); table.clear(LG.destroyed); table.clear(LG.terrainSaved); table.clear(LG.lightSaved)
end

local function updateInvisVisual()
    for _, part in pairs(InvisState.Parts) do
        if part and part.Parent then
            part.Transparency = InvisState.Enabled and 0.5 or 0
        end
    end
end

local function refreshInvisChar(char)
    InvisState.Char = char or LocalPlayer.Character
    InvisState.Parts = {}
    if not InvisState.Char then return end
    InvisState.Hum = InvisState.Char:WaitForChild("Humanoid", 5)
    InvisState.Root = InvisState.Char:WaitForChild("HumanoidRootPart", 5)
    for _, descendant in pairs(InvisState.Char:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant ~= InvisState.Root and descendant.Transparency == 0 then
            table.insert(InvisState.Parts, descendant)
        end
    end
    updateInvisVisual()
end

local function setInvisible(on)
    InvisState.Enabled = on and true or false
    updateInvisVisual()
end

if LocalPlayer.Character then
    refreshInvisChar(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(char)
    InvisState.Enabled = false
    refreshInvisChar(char)
end)

RunService.Heartbeat:Connect(function()
    if Halted or not InvisState.Enabled then return end
    local root = InvisState.Root
    local hum = InvisState.Hum
    if not root or not hum or not root.Parent or not hum.Parent then return end

    local origCF = root.CFrame
    local origCamOffset = hum.CameraOffset
    local targetCF = origCF * CFrame.new(0, tonumber(InvisState.OffsetY) or -200000, 0)
    local camPos = targetCF:ToObjectSpace(CFrame.new(origCF.Position)).Position

    root.CFrame = targetCF
    hum.CameraOffset = camPos
    RunService.RenderStepped:Wait()

    if root and root.Parent then
        root.CFrame = origCF
    end
    if hum and hum.Parent then
        hum.CameraOffset = origCamOffset
    end
end)
local function VeerGetSprintBtn()
    local ui = LocalPlayer:FindFirstChild("PlayerGui"); if not ui then return nil end
    local m = ui:FindFirstChild("MainUI"); if not m then return nil end
    return m:FindFirstChild("SprintingButton", true)
end

local function VeerTriggerSprint()
    pcall(function()
        local btn = VeerGetSprintBtn(); if not btn then return end
        if getconnections and btn.MouseButton1Down then
            for _, c in pairs(getconnections(btn.MouseButton1Down)) do pcall(function() c.Function() end); return end
        end
        pcall(function() btn:Activate() end)
    end)
end

local function VeerATGetFolder()
    local a = ReplicatedStorage:FindFirstChild("Assets"); if not a then return nil end
    local s = a:FindFirstChild("Survivors"); if not s then return nil end
    local v = s:FindFirstChild("Veeronica"); if not v then return nil end
    return v:FindFirstChild("Behavior")
end

local function VeerATMonitor(h)
    if not h or VeerState.atMonitors[h] then return end
    local conns, prev = {}, false
    local function check()
        if not VeerState.atRunning then return end
        if not h.Parent then
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            VeerState.atMonitors[h] = nil
            return
        end
        local ad = h.Adornee; local ch = LocalPlayer.Character
        local cur = (ad and ch and (ad == ch or ad:IsDescendantOf(ch))) and true or false
        if cur and not prev then pcall(VeerTriggerSprint) end
        prev = cur
    end
    pcall(function() table.insert(conns, h:GetPropertyChangedSignal("Adornee"):Connect(check)) end)
    pcall(function() table.insert(conns, h.AncestryChanged:Connect(check)) end)
    VeerState.atMonitors[h] = conns   -- 存 conns，停用时才能断开；原来只存 true，连接永久泄漏
    task.spawn(check)
end

local function VeerATAttach(f)
    if not f then return false end
    for _, o in ipairs(f:GetDescendants()) do if o:IsA("Highlight") then pcall(VeerATMonitor, o) end end
    if VeerState.atConn then pcall(function() VeerState.atConn:Disconnect() end) end
    VeerState.atConn = f.DescendantAdded:Connect(function(c) if c:IsA("Highlight") then pcall(VeerATMonitor, c) end end)
    return true
end

local function VeerATStart()
    if VeerState.atRunning then return end
    VeerState.atRunning = true
    if VeerATAttach(VeerATGetFolder()) then return end
    VeerState.atRetry = task.spawn(function()
        while VeerState.atRunning do
            task.wait(3)
            if VeerATAttach(VeerATGetFolder()) then break end
        end
    end)
end

local function VeerATStop()
    if not VeerState.atRunning then return end
    VeerState.atRunning = false
    if VeerState.atConn then VeerState.atConn:Disconnect(); VeerState.atConn = nil end
    if VeerState.atRetry then pcall(task.cancel, VeerState.atRetry); VeerState.atRetry = nil end
    for h, conns in pairs(VeerState.atMonitors) do
        if type(conns) == "table" then
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        end
    end
    VeerState.atMonitors = {}
end

local function ShadAutoSlash_FUNC()
    if ShadAutoSlash.Thread then task.cancel(ShadAutoSlash.Thread); ShadAutoSlash.Thread = nil end
    if not ShadAutoSlash.Enabled then return end
    ShadAutoSlash.Thread = task.spawn(function()
        while ShadAutoSlash.Enabled do
            task.wait(ShadAutoSlash.Delay)
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if char and hum and hum.Health > 0 and root and char.Name == "Shedletsky" then
                local closest, minDist = nil, ShadAutoSlash.Distance
                local kf = getKillersFolder()
                for _, k in ipairs(kf and kf:GetChildren() or {}) do
                    local kr = k:FindFirstChild("HumanoidRootPart")
                    local kh = k:FindFirstChildOfClass("Humanoid")
                    if kr and kh and kh.Health > 0 then
                        local d = (kr.Position - root.Position).Magnitude
                        if d < minDist then minDist = d; closest = k end
                    end
                end
                if closest then
                    local remote = getRemote()
                    if remote then
                        pcall(function() remote:FireServer("UseActorAbility", {"Slash"}) end)
                    end
                end
            end
        end
    end)
end

local function ESP_Drop(m)
    local d = ESP_Cache[m]
    if d then
        pcall(function() if d.hl then d.hl:Destroy() end end)
        pcall(function() if d.bb then d.bb:Destroy() end end)
        ESP_Cache[m] = nil
    end
end

local function ESP_Make(m, c, tf, root)
    if not m or not m.Parent then return nil end
    local cached = ESP_Cache[m]
    if cached then
        if cached.hl then cached.hl.FillColor = c; cached.hl.OutlineColor = c end
        return cached
    end
    local ok, d = pcall(function()
        local hl = Instance.new("Highlight")
        hl.Name = "Sys_ESP_HL"; hl.Adornee = m
        hl.FillColor = c; hl.OutlineColor = c
        hl.FillTransparency = ESP_CFG.OutlineOnly and 1 or 0.7
        hl.OutlineTransparency = ESP_CFG.NoOutline and 1 or 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = m
        local r = root or m:FindFirstChild("HumanoidRootPart")
            or m:FindFirstChild("ItemRoot")
            or m:FindFirstChild("Main")
            or m.PrimaryPart
            or (m:IsA("BasePart") and m)
            or m:FindFirstChildWhichIsA("BasePart", true)
        local bb, lbl = nil, nil
        if r then
            bb = Instance.new("BillboardGui")
            bb.Name = "Sys_ESP_BB"; bb.Adornee = r
            bb.Size = UDim2.new(0, 220, 0, 30); bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.AlwaysOnTop = true; bb.Parent = r
            lbl = Instance.new("TextLabel", bb)
            lbl.Size = UDim2.new(1,0,1,0); lbl.BackgroundTransparency = 1
            lbl.TextColor3 = c; lbl.TextStrokeTransparency = 0
            lbl.TextStrokeColor3 = Color3.fromRGB(0,0,0); lbl.TextSize = 12
            lbl.Font = Enum.Font.GothamBold
        end
        return {hl = hl, bb = bb, lbl = lbl, textFunc = tf, color = c, root = r}
    end)
    if ok and d then ESP_Cache[m] = d; return d end
    return nil
end

local function ESP_GetMap()
    local _m = workspace:FindFirstChild("Map")
    local _ig = _m and _m:FindFirstChild("Ingame")
    return _ig and _ig:FindFirstChild("Map")
end

local function ESP_UpdateGens()
    local _gm = ESP_GetMap()
    if not _gm then ESP_GenRounds = {}; return end
    local _g = {}
    for _, _o in ipairs(_gm:GetChildren()) do
        if _o.Name == "Generator" then table.insert(_g, _o) end
    end
    ESP_GenRounds = _g
end

-- 透视模块已移除入口，这轮巡检不再需要（保留函数以免其他地方引用报错）
-- task.spawn(function() while not Halted do task.wait(0.5); pcall(ESP_UpdateGens) end end)

local function ESP_CheckGear(prompt)
    if not prompt:IsA("ProximityPrompt") then return false end
    local action = (prompt.ActionText or ""):lower()
    local obj = (prompt.ObjectText or ""):lower()
    return action:find("gear") or obj:find("gear") or action:find("齿轮") or obj:find("齿轮")
end

local function ESP_RegisterGear(prompt)
    if not ESP_CheckGear(prompt) then return end
    local part = prompt.Parent
    if part and part:IsA("Attachment") then part = part.Parent end
    local model, rootPart
    if part and part:IsA("BasePart") then
        model = part:FindFirstAncestorOfClass("Model") or part
        rootPart = part
    elseif part and part:IsA("Model") then          -- 原实现直接跳过挂在 Model 下的 prompt，齿轮 ESP 对这类结构完全失效
        model = part
        rootPart = part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart")
    end
    if model and rootPart and rootPart.Parent then
        ESP_GearCache[model] = {part = rootPart, prompt = prompt}
    end
end

workspace.DescendantAdded:Connect(function(inst)
    if inst:IsA("ProximityPrompt") then task.defer(ESP_RegisterGear, inst) end
end)

task.spawn(function()
    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("ProximityPrompt") then pcall(ESP_RegisterGear, inst) end
    end
end)

task.spawn(function()
    while not Halted do
        task.wait(0.8)
        pcall(function()
            for m, _ in pairs(ESP_Cache) do if not m or not m.Parent then ESP_Drop(m) end end
        end)
        local am = {}
        if ESP_CFG.EspGen then
            pcall(function()
                for _, g in ipairs(ESP_GenRounds) do
                    if g and g.Parent and g:FindFirstChild("Main") then
                        am[g] = {color = ESP_CFG.generatorColor, text = function()
                            local p = g:FindFirstChild("Progress") and g.Progress.Value or 0
                            return string.format("Generator %d%%", p)
                        end}
                    end
                end
            end)
        end
        local kf = getKillersFolder()
        local sf = getSurvivorsFolder()
        if kf or sf then
            if kf and ESP_CFG.EspKiller then
                pcall(function()
                    for _, m in ipairs(kf:GetChildren()) do
                        if m:IsA("Model") and m ~= ESP_LP.Character then
                            am[m] = {color = ESP_CFG.killerColor, text = function()
                                local h = m:FindFirstChildOfClass("Humanoid")
                                return m.Name .. (h and string.format(" HP:%d", math.floor(h.Health)) or "")
                            end}
                        end
                    end
                end)
            end
            if sf and ESP_CFG.EspSurv then
                pcall(function()
                    for _, m in ipairs(sf:GetChildren()) do
                        if m:IsA("Model") and m ~= ESP_LP.Character then
                            am[m] = {color = ESP_CFG.survivorColor, text = function()
                                local h = m:FindFirstChildOfClass("Humanoid")
                                return m.Name .. (h and string.format(" HP:%d", math.floor(h.Health)) or "")
                            end}
                        end
                    end
                end)
            end
        end
        if ESP_CFG.EspItem then
            pcall(function()
                local map = workspace:FindFirstChild("Map")
                local seen = {}
                local function check(o)
                    if seen[o] then return end
                    if not (o:IsA("Model") or o:IsA("Tool")) then return end
                    local n = o.Name:lower()
                    if n:find("medkit") or n:find("bloxy") or n:find("cola") then
                        seen[o] = true
                        am[o] = {color = ESP_CFG.itemColor, text = function()
                            local nn = o.Name:lower()
                            if nn:find("medkit") then return "Medkit"
                            elseif nn:find("bloxy") or nn:find("cola") then return "Cola"
                            else return o.Name end
                        end}
                    end
                end
                if map then for _, o in ipairs(map:GetDescendants()) do check(o) end end
                for _, o in ipairs(workspace:GetChildren()) do check(o) end
            end)
        end
        if ESP_CFG.EspGear then
            pcall(function()
                for model, data in pairs(ESP_GearCache) do
                    if not model.Parent or not data.part.Parent then
                        ESP_GearCache[model] = nil
                        ESP_Drop(model)
                    else
                        am[model] = {color = ESP_CFG.gearColor, text = function() return "Gear" end, customRoot = data.part}
                    end
                end
            end)
        end
        pcall(function()
            for m, i in pairs(am) do
                local d = ESP_Make(m, i.color, i.text, i.customRoot)
                if d then
                    if d.hl then
                        d.hl.FillColor = i.color; d.hl.OutlineColor = i.color
                        d.hl.FillTransparency = ESP_CFG.OutlineOnly and 1 or 0.7
                        d.hl.OutlineTransparency = ESP_CFG.NoOutline and 1 or 0
                    end
                    if d.lbl then d.lbl.TextColor3 = i.color; pcall(function() d.lbl.Text = i.text() end) end
                end
            end
            for m, _ in pairs(ESP_Cache) do if not am[m] then ESP_Drop(m) end end
        end)
    end
end)

local _hitboxKeys = nil
local function getKillerHitbox(killerName)
    if not killerName then return DEFAULT_HITBOX end
    -- pairs 顺序不确定 + 前缀匹配，会让 "JohnDoe"/"John Doe" 这类重名随机取到不同的表
    if not _hitboxKeys then
        _hitboxKeys = {}
        for name in pairs(KILLER_HITBOX) do table.insert(_hitboxKeys, name) end
        table.sort(_hitboxKeys, function(a, b) return #a > #b end)  -- 最长匹配优先
    end
    for _, name in ipairs(_hitboxKeys) do
        if string.find(killerName, name, 1, true) then return KILLER_HITBOX[name] end
    end
    return DEFAULT_HITBOX
end

local _lastBlockAt = 0

-- 格挡技能名：复刻服里 "Block" 未必就叫 Block，含义相近的一起列上
local BLOCK_NAME_LIST = {
    "Block", "Blocking", "Guard", "Defend", "Defense", "Parry", "Shield",
    "Protect", "Brace", "Barrier", "Counter", "BlockAbility", "RaiseShield",
}
local _blockNameIdx = 0
local _blockNameLogged = {}

-- 默认格式 type=3 + 4 字节小端长度 + 名称；长度必须跟着名称变
local function _blockPayload(name)
    if QE.PayloadPlain then return name end
    if QE.PayloadQuoted then return "\"" .. name .. "\"" end
    local n = #name
    return "\003" .. string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216) % 256) .. name
end

local function _blockNamesForShot()
    local list = {}
    local custom = tostring(QE.CustomBlockNames or "")
    for part in string.gmatch(custom, "[^,%s，]+") do list[#list + 1] = part end
    if #list == 0 then list = BLOCK_NAME_LIST end
    local mode = QE.BlockNameMode or "轮换"
    if mode == "全部" then return list end
    if mode == "固定" then return { list[1] } end
    _blockNameIdx = _blockNameIdx % #list + 1
    return { list[_blockNameIdx] }
end

local function fireBlock()
    if isBlocking then return false end
    -- 同一次攻击可能同时命中音效链和动画链，冷却避免重复发包
    local now = os.clock()
    if now - _lastBlockAt < (QE.Cooldown or 0) then return false end
    local remote = getRemote(); if not remote then return false end
    _lastBlockAt = now
    isBlocking = true
    local names = _blockNamesForShot()
    pcall(function()
        for _, nm in ipairs(names) do
            if CONFIG.DEBUG and not _blockNameLogged[nm] then
                _blockNameLogged[nm] = true
                log("block name -> " .. nm)
            end
            remote:FireServer(unpack({"UseActorAbility", {buffer.fromstring(_blockPayload(nm))}}))
        end
    end)
    task.delay(0.10, function() isBlocking = false end)
    return true
end

-- 前向声明：实现在文件后段的 QE 运行时模块
local QEStartHDT, QEStopHDT

local function abHasLOS(killerModel, kRoot)
    if not QE.WallCheck then return true end
    local ch = LocalPlayer.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    params.FilterDescendantsInstances = {ch}
    local res = workspace:Raycast(root.Position, kRoot.Position - root.Position, params)
    return (not res) or res.Instance:IsDescendantOf(killerModel)
end

-- =====================================================================
-- XZC 检测箱格挡（v0.2）
-- 判定回到 QE 原版：跟着杀手的 QueryHitbox 拼出这次攻击的判定盒，
-- 再看盒子有没有压到自己身上；没有 QueryHitbox 的杀手按根部位 + 前移量
-- 现拼一个数学盒。只有动画 / 音效命中 ID 库时才开一次判定窗口。
-- 窗口内每帧按杀手当前姿态重算 —— 攻击有前摇，位置一直在动，
-- 只按触发那一帧算一次会漏掉真正压到人的那一下。
-- 可视化 Part 只在「显示判定箱」开着时创建，窗口结束自动回收。
-- =====================================================================
local function abGetQueryFrame(killerModel, ckr)
    local cf, size
    local qh = killerModel:FindFirstChild("QueryHitbox", true)
    if qh and qh:IsA("BasePart") then
        -- 游戏自己的攻击框最准，直接拿来用，只做前移和放大
        cf, size = qh.CFrame * CFrame.new(0, 0, -QE.BoxOffset), qh.Size * QE.BoxMul
    else
        local hbCfg = getKillerHitbox(killerModel.Name)
        local m = (CONFIG.HitboxMultiplier or 1) * QE.BoxMul
        size = Vector3.new(
            (hbCfg.width or CONFIG.HitboxWidth) * m,
            (hbCfg.height or CONFIG.HitboxHeight) * m,
            (hbCfg.length or CONFIG.HitboxLength) * m)
        local offset = hbCfg.distance or QE.BoxOffset or 3
        cf = ckr.CFrame * CFrame.new(0, 0, -offset)
    end
    -- 往前延长：中心挪一半、长度加满，后端不动，免得身后也能挡
    local extend = math.max(0, CONFIG.HitboxDistance or 0)
    if extend > 0 then
        cf = cf * CFrame.new(0, 0, -extend * 0.5)
        size = size + Vector3.new(0, 0, extend)
    end
    -- 宽度倍率：只拉左右（X 轴），长度、高度、前移量都不变
    local wm = QE.BoxWidthMul or 1
    if wm ~= 1 then
        size = Vector3.new(size.X * wm, size.Y, size.Z)
    end
    return cf, size
end

local function abOverlapSelf(cf, size)
    local ch = LocalPlayer.Character
    if not ch then return false end
    local hrp = ch:FindFirstChild("HumanoidRootPart")
    if hrp and not hrp.CanQuery then
        -- 角色部件被设成不可查询时，重叠查询永远返回空
        -- 退回纯数学的「根部位是否落在盒内」，多留 1 stud 容差
        local v = cf:VectorToObjectSpace(hrp.Position)
        return math.abs(v.X) <= size.X / 2 + 1
           and math.abs(v.Y) <= size.Y / 2 + 1
           and math.abs(v.Z) <= size.Z / 2 + 1
    end
    local op = OverlapParams.new()
    op.MaxParts = 1
    op.FilterType = Enum.RaycastFilterType.Include
    op.FilterDescendantsInstances = { ch }
    return #workspace:GetPartBoundsInBox(cf, size, op) > 0
end

local function abFacingOK(killerModel, kRoot)
    if not QE.FacingCheck then return true end
    local ch = LocalPlayer.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not root then return true end
    local dist = (root.Position - kRoot.Position).Magnitude
    if dist <= QE.VisionRange then return true end
    local dot = kRoot.CFrame.LookVector:Dot((root.Position - kRoot.Position).Unit)
    local ang = math.deg(math.acos(math.clamp(dot, -1, 1)))
    return ang <= QE.VisionAngle / 2
end

-- 判定箱的临时可视化：一个 Part + 可选描边，挂 workspace，靠 Debris 回收
local function newJudgeBox(cf, size, col, tp)
    local hb = Instance.new("Part")
    hb.Name = "XZC_JudgeBox"
    hb.Anchored = true
    hb.CanCollide = false
    hb.CanTouch = false
    hb.CanQuery = false
    hb.CastShadow = false
    hb.Material = Enum.Material.ForceField
    hb.Color = col
    hb.Transparency = tp
    hb.Size = size
    hb.CFrame = cf
    hb.Parent = workspace
    local sb
    if CONFIG.ShowOutline then
        sb = Instance.new("SelectionBox")
        sb.Adornee = hb
        sb.Color3 = col
        sb.LineThickness = CONFIG.OutlineThickness
        sb.Transparency = CONFIG.OutlineTransparencyValue or 0.6
        sb.Parent = hb
    end
    return hb, sb
end

-- 触发：动画 / 音效命中 ID 库后调用，开一次判定窗口
function QE.JudgeBoxCheck(killerModel)
    if not killerModel or not killerModel.Parent then return end
    if not _ab_active or not CONFIG.AutoBlock then return end
    local myChar = LocalPlayer.Character
    if not myChar then return end
    local hbCfg = getKillerHitbox(killerModel.Name)
    -- 滞留时间：滑块 > 0 时统一覆盖，否则退回各杀手表里的原值
    local dura = (QE.BoxDura and QE.BoxDura > 0) and QE.BoxDura or (hbCfg.dura or 0.26)
    local life = (QE.BoxDura and QE.BoxDura > 0) and (QE.BoxDura + 0.05) or (hbCfg.life or 0.26)
    local _kroot = killerModel:FindFirstChild("HumanoidRootPart") or killerModel:FindFirstChild("RootPart")
    if not _kroot then return end

    local hb, sb
    local showNear = true
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    if QE.BoxShowRange and QE.BoxShowRange > 0 and myRoot then
        showNear = (_kroot.Position - myRoot.Position).Magnitude <= QE.BoxShowRange
    end
    if CONFIG.ShowHitboxVisual and showNear then
        local cf0, size0 = abGetQueryFrame(killerModel, _kroot)
        hb, sb = newJudgeBox(cf0, size0, CONFIG.HitboxColor, CONFIG.HitboxTransparency or 0.8)
        Debris:AddItem(hb, life + 0.15)
    end

    task.spawn(function()
        local deadline = os.clock() + dura
        while os.clock() < deadline do
            if not _ab_active or not CONFIG.AutoBlock then return end
            if LocalPlayer.Character ~= myChar then return end
            local kroot = killerModel:FindFirstChild("HumanoidRootPart") or killerModel:FindFirstChild("RootPart")
            if not kroot or not kroot.Parent then break end
            local cf, size = abGetQueryFrame(killerModel, kroot)
            if hb then hb.CFrame = cf; hb.Size = size end
            if abOverlapSelf(cf, size) and abFacingOK(killerModel, kroot) and abHasLOS(killerModel, kroot) then
                if hb then
                    pcall(function()
                        hb.Color = CONFIG.HitboxHitColor or Color3.fromRGB(0, 255, 0)
                        hb.Transparency = math.min(hb.Transparency, 0.35)
                        if sb then sb.Color3 = hb.Color end
                    end)
                end
                local function go()
                    if LocalPlayer.Character ~= myChar then return end
                    fireBlock()
                    if QE.HDT and QE.HDTOnBlock and QEStartHDT then pcall(QEStartHDT, killerModel) end
                end
                if (QE.Delay or 0) > 0 then task.delay(QE.Delay, go) else go() end
                break
            end
            RunService.Heartbeat:Wait()
        end
        if sb then pcall(function() sb:Destroy() end) end
    end)
end

-- 卸载 / 重载时清掉残留的判定框（Debris 只管时间到，管不了脚本已卸载）
function QE.JudgeBoxStop()
    for _, d in ipairs(workspace:GetChildren()) do
        if d.Name == "XZC_JudgeBox" then pcall(function() d:Destroy() end) end
    end
end

local function isM1Sound(snd)
    if not snd or not snd:IsA("Sound") then return false end
    -- 走统一 ID 库，这样 QE 的未验证 ID 开关能同时影响音效和动画两条链路
    if idIsAttackSound(snd.SoundId) then return true end
    local name = snd.Name:lower()
    for _, kw in ipairs(M1_KEYWORDS) do if name:find(kw) then return true end end
    return false
end

local function _ab_isMe(m) return m and (Players:GetPlayerFromCharacter(m)==LocalPlayer or m.Name==LocalPlayer.Name) end

-- 预判格挡：不等动画/音效信号，杀手贴近且看着自己时提前 fireBlock。
-- 挂在 QE 表上而不是顶层 local，避免顶层局部变量超过 200 上限。
function QE.preBlockTick()
    if not QE.PreBlock or not _ab_active or not CONFIG.AutoBlock then return end
    local now = os.clock()
    if now < (QE._preNext or 0) then return end
    local ch = LocalPlayer.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local kf = getKillersFolder()
    if not kf then return end
    local range = QE.PreBlockRange or 12
    local lead = QE.PreBlockLead or 0.30
    for _, m in ipairs(kf:GetChildren()) do
        if m:IsA("Model") and not _ab_isMe(m) then
            local hum = m:FindFirstChildOfClass("Humanoid")
            local kr = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("RootPart")
            if hum and hum.Health > 0 and kr then
                local delta = root.Position - kr.Position
                local dist = delta.Magnitude
                if dist <= range and dist > 0.1 then
                    local unit = delta / dist
                    -- 只看正面：杀手背对自己时不乱挡
                    if kr.CFrame.LookVector:Dot(unit) > 0.25 then
                        local v = kr.AssemblyLinearVelocity or Vector3.zero
                        local closing = v:Dot(unit)   -- 正数 = 正在朝自己靠近
                        local eta
                        if closing > 2 then
                            eta = math.max(0, dist - 3.5) / closing
                        else
                            -- 站着不动但已经贴脸，也算要出手了
                            eta = (dist <= range * 0.55) and 0 or math.huge
                        end
                        if eta <= lead then
                            -- 间隔带随机抖动，避免每次都卡在同一拍，看起来更自然
                            QE._preNext = now + (QE.PreBlockInterval or 1.0) * (0.85 + math.random() * 0.3)
                            fireBlock()
                            return
                        end
                    end
                end
            end
        end
    end
end

local function _ab_trigger(model)
    if not _ab_active or not CONFIG.AutoBlock then return end
    if not model or not model.Parent or _ab_isMe(model) then return end
    if _ab_seen[model] and os.clock() < _ab_seen[model] then return end
    _ab_seen[model] = os.clock() + 0.15
    -- 检测箱模式：信号触发后开判定窗口，JudgeBoxCheck 里算框 + fireBlock
    QE.JudgeBoxCheck(model)
end

local function _ab_hookSound(snd, model)
    if not snd or not snd:IsA("Sound") or _ab_hooked[snd] then return end
    _ab_hooked[snd] = true
    snd.Played:Connect(function()
        if not _ab_active or not CONFIG.AutoBlock then return end
        if not isM1Sound(snd) and not QE.AnyAttackSound then return end
        _ab_trigger(model or snd:FindFirstAncestorOfClass("Model"))
    end)
end

local _unknownLogged = {}
local function _ab_hookAnimator(model)
    if not model or not model:IsA("Model") or _ab_isMe(model) then return end
    local hum = model:FindFirstChildOfClass("Humanoid"); if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator or _ab_animHooked[animator] then return end
    _ab_animHooked[animator] = true
    animator.AnimationPlayed:Connect(function(track)
        if not track or not track.Animation then return end
        local raw = track.Animation.AnimationId
        local matched = idIsAttackAnim(raw)
        local looped = true
        pcall(function() looped = track.Looped end)
        -- 没匹配上的动画不再静默丢弃：开着日志开关时每条只打一次，
        -- 打一局就能把该杀手真实用的 ID 收集齐（复刻服默认开启）
        if not matched and QE.LogUnknownIDs then
            local n = idNorm(raw)
            if n ~= "" and not _unknownLogged[n] then
                _unknownLogged[n] = true
                print(string.format("[NS-QE] unknown anim id=%s looped=%s model=%s anim=%s",
                    n, tostring(looped), tostring(model.Name), tostring(track.Animation.Name)))
            end
        end
        if matched then _ab_trigger(model); return end
        -- 复刻服动画 ID 与原版不同，匹配不上 ID 库：
        -- 攻击动画通常是一次性的（Looped=false），走路/待机是循环的，用这个区分
        if (QE.AnyAttackAnim and not looped) or QE.AllAnimTrigger then
            _ab_trigger(model)
            return
        end
    end)
end
local function _ab_hookModel(m)
    if not m or not m:IsA("Model") or _ab_isMe(m) then return end
    for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("Sound") then pcall(_ab_hookSound, d, m) end
    end
    pcall(_ab_hookAnimator, m)
    m.DescendantAdded:Connect(function(d)
        if d:IsA("Sound") and not _ab_isMe(m) then
            pcall(_ab_hookSound, d, m)
            if isM1Sound(d) then _ab_trigger(m) end
        elseif d:IsA("Animator") and not _ab_isMe(m) then
            pcall(_ab_hookAnimator, m)
        end
    end)
end
local _ab_killerConn = nil
local _ab_modelHooked = {}

local function _ab_start()
    if _ab_active then return end
    local kf = getKillersFolder()
    if not kf then return end          -- 原实现先置 _ab_active=true 再 return，导致之后再开也永远开不起来
    _ab_active = true
    for _, c in ipairs(kf:GetChildren()) do
        if c:IsA("Model") and not _ab_modelHooked[c] then _ab_modelHooked[c] = true; pcall(_ab_hookModel, c) end
    end
    if _ab_killerConn then pcall(function() _ab_killerConn:Disconnect() end) end
    _ab_killerConn = kf.ChildAdded:Connect(function(c)
        if c:IsA("Model") and not _ab_modelHooked[c] then _ab_modelHooked[c] = true; pcall(_ab_hookModel, c) end
    end)
    -- 预判格挡循环：跟自动格挡同生共死，只起一次
    QE._preNext = 0
    if not QE._preRunning then
        QE._preRunning = true
        task.spawn(function()
            while _ab_active do
                pcall(QE.preBlockTick)
                RunService.Heartbeat:Wait()
            end
            QE._preRunning = false
        end)
    end
    log("AutoBlock ON")
    -- 打开自动格挡时打一行诊断，方便确认挂钩是否生效
    local nModel, nAnim = 0, 0
    for _, c in ipairs(kf:GetChildren()) do
        if c:IsA("Model") and not _ab_isMe(c) then
            nModel = nModel + 1
            local h = c:FindFirstChildOfClass("Humanoid")
            if h and h:FindFirstChildOfClass("Animator") then nAnim = nAnim + 1 end
        end
    end
    local rem = getRemote()
    print(string.format("[XZC] AutoBlock ON | %s | 杀手=%d | Animator=%d | 远程=%s | 宽松触发=%s",
        kf:GetFullName(), nModel, nAnim, tostring(QE._remotePath or "未找到"), tostring(QE.AnyAttackAnim)))
end

local function _ab_stop()
    _ab_active = false
    if _ab_killerConn then pcall(function() _ab_killerConn:Disconnect() end); _ab_killerConn = nil end
    table.clear(_ab_seen)
    for m in pairs(_ab_modelHooked) do if not m.Parent then _ab_modelHooked[m] = nil end end
    pcall(QE.JudgeBoxStop)
    log("AutoBlock OFF")
end
-- 内部开关控件与外部浮动按钮互相引用。状态挂 getgenv 而不是 local：
-- 顶层局部变量已经 193 个，Lua 上限 200，再加就会在编译期直接失败
getgenv()._qeAbToggle = nil
getgenv()._qeBlockSyncing = false
getgenv()._qeRefreshBtn = getgenv()._qeRefreshBtn or function() end

-- 唯一的开关入口：内部 Toggle、外部按钮、快捷键解绑都走这里，保证两边永远同状态
local function setAutoBlock(on)
    on = on and true or false
    CONFIG.AutoBlock = on
    if on then _ab_start() else _ab_stop() end
    local toggle = getgenv()._qeAbToggle
    if toggle and not getgenv()._qeBlockSyncing then
        getgenv()._qeBlockSyncing = true
        pcall(function() toggle:SetValue(on) end)
        getgenv()._qeBlockSyncing = false
    end
    pcall(getgenv()._qeRefreshBtn)
end

local function GetClosestKiller(Distance)
    Distance = Distance or 55
    local SK, SD
    local kf = getKillersFolder()
    if not kf then return nil end
    for _, v in ipairs(kf:GetChildren()) do
        if Players:GetPlayerFromCharacter(v) and LocalRoot and v:FindFirstChild("HumanoidRootPart")
        and v:FindFirstChildOfClass("Humanoid") and v:FindFirstChildOfClass("Humanoid").Health > 0 then
            local d = (v.HumanoidRootPart.Position - LocalRoot.Position).Magnitude
            if d < Distance then Distance = d; SK = v; SD = d end
        end
    end
    return SK, SD
end

local function FirePunch()
    local re = getRemote()
    if re then
        pcall(function()
            re:FireServer("UseActorAbility", "Punch")
            re:FireServer("UseActorAbility", {"Punch"})
        end)
    end
end

local function setupPunchAimbot(character)
    if not character then return end
    local hum = character:WaitForChild("Humanoid", 5); if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator"); if not animator then return end
    animator.AnimationPlayed:Connect(function(track)
        if not CONFIG.PunchAimbot then return end
        local animId = track.Animation and track.Animation.AnimationId:match("%d+")
        if animId and _punchAnimIds[animId] then
            local killer = GetClosestKiller(CONFIG.AimbotRange or 50)
            if killer and killer:FindFirstChild("HumanoidRootPart") and LocalRoot then
                local krpPart = killer.HumanoidRootPart
                -- 预判：按杀手当前速度提前量偏移目标点
                local predict = CONFIG.Prediction or 0
                local krp = predict > 0 and (krpPart.Position + krpPart.AssemblyLinearVelocity * predict) or krpPart.Position
                local myPos = LocalRoot.Position
                LocalRoot.CFrame = CFrame.new(myPos, Vector3.new(krp.X, myPos.Y, krp.Z))
                if LocalHumanoid then LocalHumanoid.AutoRotate = true end
            end
        end
    end)
end

-- [removed] 原来这里有个每 5 秒清扫 _aimbotVelocityData 的循环，
-- 但该表在全文件中从未被写入过，属于空转的死代码。

local function SetupGodsakenPunch(character)
    LocalCharacter = character
    LocalHumanoid = character:WaitForChild("Humanoid", 5)
    LocalRoot = character:WaitForChild("HumanoidRootPart", 5)
    SpeedMultipliers = character:WaitForChild("SpeedMultipliers", 5)
    FOVMultipliers = character:WaitForChild("FOVMultipliers", 5)
    if not LocalHumanoid then return end
    setupPunchAimbot(character)
    LocalCharacter:GetAttributeChangedSignal("TimesHit"):Connect(function()
        if not CONFIG.AutoPunch or isPunching then return end
        if SpeedMultipliers and SpeedMultipliers:FindFirstChild("GuestBlocking")
        and LocalHumanoid:GetAttribute("Overheal") ~= nil and LocalHumanoid:GetAttribute("Overheal") >= 10 then
            local TK = GetClosestKiller()
            if not TK or not TK:FindFirstChild("HumanoidRootPart") then return end
            isPunching = true
            task.spawn(function()
                task.wait(0.08)
                LocalCharacter:SetAttribute("DisableShiftLockMovement", true)
                FirePunch()
                local Timeout = workspace.DistributedGameTime + 1.25
                local CT, SV
                CT = RunService.RenderStepped:Connect(function()
                    local CK = GetClosestKiller()
                    if not CK or not CK:FindFirstChild("HumanoidRootPart") then return end
                    local KRP = CK.HumanoidRootPart.Position
                    local SP = Vector3.new(KRP.X, LocalRoot.Position.Y, KRP.Z)
                    local TCF = CFrame.new(LocalRoot.Position, SP)
                    LocalRoot.CFrame = LocalRoot.CFrame:Lerp(TCF, 0.5)
                    if not SV then
                        LocalRoot.Velocity = TCF.LookVector * 32
                        SV = LocalRoot.Velocity
                    else
                        SV = LocalRoot.Velocity:Lerp(SV or LocalRoot.Velocity, CONFIG.AutoPunchAccuracy/100)
                        LocalRoot.Velocity = SV
                    end
                end)
                repeat task.wait(0.1)
                until (FOVMultipliers and FOVMultipliers:FindFirstChild("HitRegistered"))
                   or (SpeedMultipliers and not SpeedMultipliers:FindFirstChild("PunchAbility"))
                   or workspace.DistributedGameTime > Timeout
                CT:Disconnect()
                task.wait(0.2)
                LocalCharacter:SetAttribute("DisableShiftLockMovement", false)
                isPunching = false
            end)
        end
    end)
end

if LocalPlayer.Character then SetupGodsakenPunch(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(SetupGodsakenPunch)

local function ApplyVoidRushControl()
    if not CONFIG.VoidRushControl then return end
    pcall(function()
        local Assets = ReplicatedStorage:FindFirstChild("Assets"); if not Assets then return end
        local K = Assets:FindFirstChild("Killers"); if not K then return end
        local N = K:FindFirstChild("Noli"); if not N then return end
        local NC = require(N.Config)
        if NC then
            for k in pairs(NC) do
                if type(k) == "string" then
                    if k:find("InitialTurnMult") then NC[k] = CONFIG.NoliTurnMult end
                    if k:find("TurnSpeed") then NC[k] = CONFIG.NoliTurnSpeed end
                end
            end
            log("VoidRush Noli applied")
        end
    end)
end

local function setVoidRushControl(on) CONFIG.VoidRushControl = on; if on then ApplyVoidRushControl() end end
LocalPlayer.CharacterAdded:Connect(function()
    task.delay(1.5, function() if CONFIG.VoidRushControl then ApplyVoidRushControl() end end)
end)
task.spawn(function() while not Halted do task.wait(2); if CONFIG.VoidRushControl then ApplyVoidRushControl() end end end)

local function IsDusekkarAnimPlaying()
    local char = LocalPlayer.Character; if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return false end
    local an = hum:FindFirstChildOfClass("Animator"); if not an then return false end
    for _, track in ipairs(an:GetPlayingAnimationTracks()) do
        if track and track.Animation then
            local id = tostring(track.Animation.AnimationId or ""):gsub("%D", "")
            if DUSEKKAR_ANIM_NUMS[id] and track.TimePosition <= 1.7 then return true end
        end
    end
    return false
end

local function EnsureDusekkarHook()
    if _DusekkarHookInstalled then return end
    local M = ReplicatedStorage:FindFirstChild("Modules"); if not M then return end
    local N = M:FindFirstChild("Network"); if not N then return end
    local N2 = N:FindFirstChild("Network"); if not N2 then return end
    local RF = N2:FindFirstChild("RemoteFunction"); if not RF then return end
    if not getcallbackvalue or not hookfunction then return end
    _DusekkarHookInstalled = true
    local ok = pcall(function()
        local orig
        orig = hookfunction(getcallbackvalue(RF, "OnClientInvoke"), function(...)
            local args = table.pack(...)
            if args[1] == "GetMousePosition" and QE.SilentAimDusekkarEnabled and IsDusekkarAnimPlaying() then
                local char = LocalPlayer.Character; local myRoot = char and char:FindFirstChild("HumanoidRootPart")
                local targetFolder = nil
                if CONFIG.SilentAimTarget == "幸存者" then
                    targetFolder = getSurvivorsFolder()
                else
                    targetFolder = getKillersFolder()
                end

                if myRoot and targetFolder then
                    local nearest, nd = nil, math.huge
                    for _, k in ipairs(targetFolder:GetChildren()) do
                        if k:IsA("Model") and k ~= char then
                            local kr = k:FindFirstChild("HumanoidRootPart"); local kh = k:FindFirstChildOfClass("Humanoid")
                            if kr and kh and kh.Health > 0 then
                                local d = (kr.Position - myRoot.Position).Magnitude
                                if d < nd then nd = d; nearest = k end
                            end
                        end
                    end
                    if nearest then
                        local kh = nearest:FindFirstChildOfClass("Humanoid")
                        local kr = nearest:FindFirstChild("HumanoidRootPart")
                        if kr then
                            local pos = kr.Position
                            if kh and kh.MoveDirection.Magnitude > 0.05 then pos = pos + kh.MoveDirection * 0.5 end
                            return pos
                        end
                    end
                end
            end
            return orig(table.unpack(args, 1, args.n))
        end)
    end)
    if not ok then _DusekkarHookInstalled = false end
end

local function refreshBsSpeed()
    if LocalPlayer.Character then
        local sm = LocalPlayer.Character:FindFirstChild("SpeedMultipliers")
        if sm then BS.Speed = sm:FindFirstChild("Sprinting") end
    end
end

refreshBsSpeed()
LocalPlayer.CharacterAdded:Connect(function() task.wait(0.5); refreshBsSpeed() end)

local _killerCache, _killerCacheAt = nil, 0
local function getFirstValidKillerAB()
    -- 每帧 GetDescendants 整棵子树太贵，这里做 0.2s 缓存（并复查血量）
    if _killerCache and _killerCache.Parent and (os.clock() - _killerCacheAt) < 0.2 then
        local h = _killerCache:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 then return _killerCache end
    end
    local kf = getKillersFolder(); if not kf then return nil end
    for _, inst in ipairs(kf:GetChildren()) do
        if inst:IsA("Model") then
            local hum = inst:FindFirstChildOfClass("Humanoid")
            local hrp = inst:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 then
                _killerCache, _killerCacheAt = inst, os.clock()
                return inst
            end
        end
    end
    return nil
end

local function getPingAB()
    local ok, val = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if ok and val then return val end
    local ok2, val2 = pcall(function() return LocalPlayer:GetNetworkPing() * 1000 end)
    if ok2 and val2 then return val2 end
    return 20
end

local function runPlaceSequence()
    if not BS.Enabled or BS.Running then return end
    BS.Running = true
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    task.wait(BS.StartDelay)
    if not char.Parent then BS.Running = false; return end
    local place = Instance.new("Part")
    place.Name = "place"; place.Size = Vector3.new(2,2,2); place.Transparency = 0
    place.CanCollide = false; place.Anchored = true; place.Parent = char
    local oldPP = char.PrimaryPart
    local oldSpeed = BS.Speed and BS.Speed.Value or 16
    if BS.MoreDirect then BS.MoreDirectRN = true; task.wait(0.01); BS.MoreDirectRN = false end
    local st = os.clock()
    while os.clock() - st < BS.Duration do
        if not char.Parent or not place.Parent or not BS.Enabled then break end
        if BS.Speed then BS.Speed.Value = 0 end
        BS.Doitmate = true
        RunService.PreRender:Wait()
    end
    if place and place.Parent then place:Destroy() end
    if char and char.Parent then char.PrimaryPart = oldPP end
    if BS.Speed then BS.Speed.Value = oldSpeed end
    BS.Doitmate = false
    if BS.MoreDirect then
        BS.MoreDirectRN = true; task.wait(0.01); BS.MoreDirectEnd = true; BS.MoreDirectRN = false; task.wait(0.01); BS.MoreDirectEnd = false
    end
    BS.Running = false
end

local function runDashstabSequence()
    if not BS.DashstabEnabled or BS.Running then return end
    BS.Running = true
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    task.wait(BS.DsStartDelay)
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not char.Parent or not hrp then BS.Running = false; return end
    local place = Instance.new("Part")
    place.Name = "place"; place.Size = Vector3.new(2,2,2); place.Transparency = 0
    place.CanCollide = false; place.Anchored = true; place.Parent = char
    local oldPP = char.PrimaryPart
    local oldSpeed = BS.Speed and BS.Speed.Value or 16
    if BS.MoreDirect then BS.MoreDirectRN = true; task.wait(0.01); BS.MoreDirectRN = false end
    local st = os.clock()
    while os.clock() - st < BS.Duration do
        if not char.Parent or not place.Parent or not BS.DashstabEnabled then break end
        if BS.Speed then BS.Speed.Value = 0 end
        BS.Doitmate = true
        RunService.PreRender:Wait()
    end
    if BS.Speed then BS.Speed.Value = oldSpeed end
    BS.Doitmate = false
    if BS.MoreDirect then
        BS.MoreDirectRN = true; task.wait(0.001); BS.MoreDirectEnd = true; BS.MoreDirectRN = false; task.wait(0.001); BS.MoreDirectEnd = false
    end
    if place and place.Parent then place:Destroy() end
    if char and char.Parent then char.PrimaryPart = oldPP end
    BS.Running = false
end

pcall(function()
    local NetworkModuleAB = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Network"):WaitForChild("Network"))
    local CharReplicationAB = require(ReplicatedStorage:WaitForChild("Systems"):WaitForChild("Player"):WaitForChild("Game"):WaitForChild("CharacterReplication"))
    if hookfunction then
        local oldFire
        oldFire = hookfunction(NetworkModuleAB.FireServerConnection, function(self, connectionName, eventType, ...)
            local args = table.pack(eventType, ...)   -- args[1] == eventType，原实现却把它当成"第一个变参"
            if connectionName == "UpdateCharacterPosition" then
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local killer = getFirstValidKillerAB()
                if killer and hrp then
                    local kHrp = killer:FindFirstChild("HumanoidRootPart")
                    if kHrp then
                        local tCF = kHrp.CFrame * CFrame.new(0, 0, BS.BehindStuds)
                        local tDir = hrp.CFrame * CFrame.new(0, -90000, 0)
                        local tEnd = hrp.CFrame * CFrame.new(0, 0, 0)
                        if BS.MoreDirectRN then
                            args[1] = CharReplicationAB.Serialize(tDir, hrp.AssemblyLinearVelocity)
                        elseif BS.MoreDirectEnd then
                            args[1] = CharReplicationAB.Serialize(tEnd, hrp.AssemblyLinearVelocity)
                        elseif BS.Doitmate then
                            args[1] = CharReplicationAB.Serialize(tCF, hrp.AssemblyLinearVelocity)
                        end
                    end
                end
            end
            -- 原来写成 oldFire(self, connectionName, eventType, unpack(args))：eventType 会被传两遍，
            -- 服务端收到的参数整体错位一格，是这套 backstab 最容易"看起来生效其实被丢弃"的原因
            return oldFire(self, connectionName, table.unpack(args, 1, args.n))
        end)
    end
end)

local function checkDistAB(h1, h2, range)
    if not h1 or not h2 then return false end
    return (h1.Position - h2.Position).Magnitude <= range
end

local function hookCharAB(character)
    local hum = character:WaitForChild("Humanoid")
    local animator = hum:FindFirstChild("Animator"); if not animator then return end
    animator.AnimationPlayed:Connect(function(track)
        if not track or not track.Animation then return end
        local killer = getFirstValidKillerAB(); if not killer then return end
        local id = tostring(track.Animation.AnimationId or ""):gsub("%D", "")
        if (id == TARGET_ANIMATION_ID or id == "106086955212611") and BS.Enabled then
            if BS.DistCheck and not checkDistAB(character.HumanoidRootPart, killer.HumanoidRootPart, BS.DistCheckStuds) then return end
            task.spawn(runPlaceSequence)
        elseif (id == DASHSTAB_ANIM_ID or id == "107640065977686") and BS.DashstabEnabled then
            if BS.DistCheck and not checkDistAB(character.HumanoidRootPart, killer.HumanoidRootPart, BS.DistCheckStuds) then return end
            task.spawn(runDashstabSequence)
        end
    end)
end

if LocalPlayer.Character then hookCharAB(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(hookCharAB)

local lastK, lastKPos, smoothSpd = nil, nil, 0
RunService.Heartbeat:Connect(function(dt)
    if Halted or not BS.AutoStuds then lastK = nil; smoothSpd = 0; return end
    local killer = getFirstValidKillerAB()
    if killer then
        local kHrp = killer:FindFirstChild("HumanoidRootPart")
        if kHrp then
            local curPos = kHrp.Position
            local rawSpd = 0
            if lastK == killer and lastKPos then
                local hd = Vector3.new(curPos.X,0,curPos.Z) - Vector3.new(lastKPos.X,0,lastKPos.Z)
                rawSpd = hd.Magnitude / dt
            end
            lastK = killer; lastKPos = curPos
            smoothSpd = smoothSpd + (rawSpd - smoothSpd) * math.min(dt*15, 1)
            local fs = math.clamp(smoothSpd, 0, 30)
            local sRun = BS.AutoRunStuds
            if BS.DetectPing then
                local ping = math.max(getPingAB(), 20)
                sRun = math.max(BS.AutoRunStuds - ((ping - 20) / 100) * 1.5, 1.0)
            end
            local slope = (BS.AutoStandStuds - sRun) / 26.0
            BS.BehindStuds = BS.AutoStandStuds - (fs * slope)
        else lastK = nil end
    else lastK = nil; smoothSpd = 0 end
end)

local function getChargesLabel()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local ui = pg and pg:FindFirstChild("MainUI")
    local ac = ui and ui:FindFirstChild("AbilityContainer")
    local sh = ac and ac:FindFirstChild("Shoot")
    return sh and sh:FindFirstChild("Charges")
end

local function SetupAutoCoinFlip()
    if autoCoinFlipThread then pcall(task.cancel, autoCoinFlipThread); autoCoinFlipThread = nil end
    if not CONFIG.AutoCoinFlip then return end
    -- 原实现每次调用都会再挂一个 CharacterAdded，反复开关会叠出多条常驻循环；
    -- 这里改成单线程 + 每轮重新判断角色，彻底不需要 CharacterAdded 连接。
    autoCoinFlipThread = task.spawn(function()
        while not Halted and CONFIG.AutoCoinFlip do
            task.wait(1.85)
            local char = LocalPlayer.Character
            if char and char.Name == "Chance" then
                local charges = getChargesLabel()
                if charges and charges.Text ~= "3" then
                    local re = getRemote()
                    if re then
                        pcall(function()
                            re:FireServer("UseActorAbility", { buffer.fromstring(string.pack("<Bi4", 3, #"CoinFlip") .. "CoinFlip") })
                        end)
                    end
                end
            end
        end
    end)
end

local function SetupShootAimHelper()
    local animIds = {}
    pcall(function()
        local assets = ReplicatedStorage:FindFirstChild("Assets")
        if assets then
            local config = require(assets.Survivors.Chance.Config)
            if config and config.Animations then table.insert(animIds, config.Animations.AimGun) end
            local chanceSkins = assets.Skins.Survivors:FindFirstChild("Chance")
            if chanceSkins then
                for _, child in pairs(chanceSkins:GetChildren()) do
                    if child:FindFirstChild("Config") then
                        local skinConfig = require(child.Config)
                        if skinConfig and skinConfig.Animations then table.insert(animIds, skinConfig.Animations.AimGun) end
                    end
                end
            end
        end
    end)
    if shootConn1 then shootConn1:Disconnect(); shootConn1 = nil end
    if shootConn2 then shootConn2:Disconnect(); shootConn2 = nil end
    if shootConn3 then shootConn3:Disconnect(); shootConn3 = nil end
    if not CONFIG.Shoot_Aim_helper then return end
    local function hookCharacter()
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            if shootConn1 then pcall(function() shootConn1:Disconnect() end); shootConn1 = nil end
            shootConn1 = humanoid.AnimationPlayed:Connect(function(track)
                if track.Animation and table.find(animIds, track.Animation.AnimationId) then
                    task.spawn(function()
                        local char = LocalPlayer.Character
                        local hrp = char and char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
                        local target, closest = nil, math.huge
                        local kf = getKillersFolder()
                        for _, model in ipairs(kf and kf:GetChildren() or {}) do
                            if model ~= char and model:IsA("Model") and model:FindFirstChild("HumanoidRootPart") then
                                local hum = model:FindFirstChildOfClass("Humanoid")
                                if hum and hum.Health > 0 then
                                    local d = (model.HumanoidRootPart.Position - hrp.Position).Magnitude
                                    if d < closest then closest = d; target = model end
                                end
                            end
                        end
                        if target then
                            local startTime = tick()
                            local dur = CONFIG.Shoot_Aim_helper_look_loock
                            local originalAutoRotate = humanoid.AutoRotate
                            humanoid.AutoRotate = false
                            -- 原来先 task.wait(dur) 转圈、再 task.wait(dur) 瞄準：
                            -- 实际锁定窗口变成 2×dur，而且真正瞄準时技能窗口早就过了。
                            local spinThread
                            if CONFIG.Shoot_360_Spin then
                                spinThread = task.spawn(function()
                                    while tick() - startTime < dur do
                                        hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(45), 0)
                                        RunService.RenderStepped:Wait()
                                    end
                                end)
                            end
                            local aimThread = task.spawn(function()
                                while tick() - startTime < dur do
                                    if target and target.Parent and target:FindFirstChild("HumanoidRootPart") then
                                        local tHrp = target.HumanoidRootPart
                                        local dir = (tHrp.Position - hrp.Position).Unit
                                        hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + Vector3.new(dir.X, 0, dir.Z))
                                        if CONFIG.Shoot_Aim_helper_method == "锁定人形根 + 相机" then
                                            local cam = workspace.CurrentCamera   -- 不要用开局缓存的 Camera
                                            if cam then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, tHrp.Position) end
                                        end
                                    end
                                    RunService.RenderStepped:Wait()
                                end
                            end)
                            task.wait(dur)
                            if spinThread then pcall(task.cancel, spinThread) end
                            if aimThread then pcall(task.cancel, aimThread) end
                            humanoid.AutoRotate = originalAutoRotate
                        end
                    end)
                end
            end)
        end
    end
    hookCharacter()
    shootConn2 = LocalPlayer.CharacterAdded:Connect(function() task.wait(1); hookCharacter() end)
    shootConn3 = LocalPlayer.CharacterRemoving:Connect(function() if shootConn1 then shootConn1:Disconnect(); shootConn1 = nil end end)
end
-- 统一的卸载清理：原来的 Unload 只销毁 GUI，FOV 锁定、ESP 循环、自动格挡
-- 的连接、自动抛硬币线程都会继续跑，等于"关了界面但在后台开着挂"。
-- =====================================================================
-- QE 运行时模块：HDT / Noclip / AntiSlow / NoFog
-- 均来自 DCX.lua，接到 NIGHTSAKEN 的主循环上
-- =====================================================================

-- --- HDT：贴近目标并跟随（DCX 里的"高级判定"） ---
local hdtActive, hdtTarget, hdtEndTime, hdtSaved = false, nil, 0, nil
local _hdtLast = 0

function QEStartHDT(killer)
    if not QE.HDT or hdtActive then return end
    local ch = LocalPlayer.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local kRoot = killer and killer:FindFirstChild("HumanoidRootPart")
    if not root or not kRoot or not hum then return end
    if (root.Position - kRoot.Position).Magnitude > QE.HDTRange then return end
    -- 同一目标 0.6 秒内不重复触发，否则速度会被反复清零
    if os.clock() - _hdtLast < 0.6 then return end
    _hdtLast = os.clock()
    hdtActive, hdtTarget, hdtEndTime = true, killer, os.clock() + QE.HDTDuration
    hdtSaved = { char = ch, WalkSpeed = hum.WalkSpeed, AutoRotate = hum.AutoRotate }
    hum.WalkSpeed = 0
    hum.AutoRotate = false
end

function QEStopHDT()
    if not hdtActive then return end
    hdtActive, hdtTarget = false, nil
    local ch = LocalPlayer.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if hum and hdtSaved and hdtSaved.char == ch then
        hum.WalkSpeed = hdtSaved.WalkSpeed
        hum.AutoRotate = hdtSaved.AutoRotate
    elseif hum then
        hum.AutoRotate = true
    end
    hdtSaved = nil
end

-- --- Noclip：记录原始 CanCollide，关闭时还原（原 DCX 只改不还） ---
local noclipSaved, noclipActive = {}, false
local function QEApplyNoclip(ch)
    if QE.Noclip then
        for _, v in ipairs(ch:GetChildren()) do
            if v:IsA("BasePart") then
                if noclipSaved[v] == nil then noclipSaved[v] = v.CanCollide end
                v.CanCollide = false
            end
        end
        noclipActive = true
    elseif noclipActive then
        for part, col in pairs(noclipSaved) do
            if part.Parent then pcall(function() part.CanCollide = col end) end
        end
        table.clear(noclipSaved)
        noclipActive = false
    end
end

-- --- AntiSlow：把小于 1 的减速系数拉回 1 ---
local function QEApplyAntiSlow(ch)
    if not QE.AntiSlow then return end
    local sm = ch:FindFirstChild("SpeedMultipliers")
    if not sm then return end
    for _, v in ipairs(sm:GetChildren()) do
        if v:IsA("NumberValue") and v.Value < 1 then v.Value = 1 end
    end
end

-- --- NoFog：状态切换时写一次，关闭时还原 ---
local qeFogState = nil
local qeFogSaved = {}
local function QEApplyNoFog()
    if QE.NoFog == qeFogState then return end
    if QE.NoFog then
        qeFogSaved.FogEnd = Lighting.FogEnd
        qeFogSaved.FogStart = Lighting.FogStart
        Lighting.FogEnd = math.huge
        Lighting.FogStart = 0
    else
        pcall(function()
            Lighting.FogEnd = qeFogSaved.FogEnd
            Lighting.FogStart = qeFogSaved.FogStart
        end)
    end
    qeFogState = QE.NoFog
end

-- --- 主循环挂钩 ---
RunService.Heartbeat:Connect(function()
    if Halted then return end
    local ch = LocalPlayer.Character
    if not ch then return end

    if hdtActive then
        local kRoot = hdtTarget and hdtTarget:FindFirstChild("HumanoidRootPart")
        local root = ch:FindFirstChild("HumanoidRootPart")
        if kRoot and root and os.clock() < hdtEndTime then
            local targetPos = kRoot.Position + (kRoot.AssemblyLinearVelocity * QE.HDTPredict)
            local delta = targetPos - root.Position
            if delta.Magnitude > 0.1 then
                root.AssemblyLinearVelocity = delta.Unit * math.min(QE.HDTSpeed, delta.Magnitude * 12)
                root.CFrame = CFrame.lookAt(root.Position, Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
            end
        else
            QEStopHDT()
        end
    end

    QEApplyNoclip(ch)
    QEApplyAntiSlow(ch)
    QEApplyNoFog()
end)

local function teardown()
    if Halted then return end
    Halted = true
    pcall(function() RunService:UnbindFromRenderStep("NS_FOV_BIND") end)
    if fovCamConn then pcall(function() fovCamConn:Disconnect() end); fovCamConn = nil end
    pcall(function() setAutoBlock(false) end)
    pcall(stopInfStamina)
    pcall(function() setInvisible(false); InvisState.Parts = {} end)
    pcall(function() setFullbright(false) end)
    pcall(DisableLG)
    pcall(VeerATStop)
    pcall(QEStopHDT)
    pcall(function()
        if QE.NoFog then
            QE.NoFog = false; QEApplyNoFog()
        end
        for part, col in pairs(noclipSaved) do
            if part.Parent then pcall(function() part.CanCollide = col end) end
        end
        table.clear(noclipSaved)
        noclipActive = false
    end)
    pcall(function()
        ShadAutoSlash.Enabled = false
        if ShadAutoSlash.Thread then pcall(task.cancel, ShadAutoSlash.Thread); ShadAutoSlash.Thread = nil end
    end)
    pcall(function() BS.Enabled = false; BS.DashstabEnabled = false end)
    if autoCoinFlipThread then pcall(task.cancel, autoCoinFlipThread); autoCoinFlipThread = nil end
    if shootConn1 then pcall(function() shootConn1:Disconnect() end); shootConn1 = nil end
    if shootConn2 then pcall(function() shootConn2:Disconnect() end); shootConn2 = nil end
    if shootConn3 then pcall(function() shootConn3:Disconnect() end); shootConn3 = nil end
    for m in pairs(ESP_Cache) do pcall(ESP_Drop, m) end
    local fg = getgenv()._xzcFloatGui
    if fg then pcall(function() fg:Destroy() end); getgenv()._xzcFloatGui = nil end
    local ag = getgenv()._atheismGui
    if ag then pcall(function() ag:Destroy() end); getgenv()._atheismGui = nil end
    pcall(QE.JudgeBoxStop)
    local conns = getgenv()._xzcFloatConns
    if type(conns) == "table" then
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        getgenv()._xzcFloatConns = nil
    end
    if getgenv then getgenv().XZC_LOADED = nil end
end

-- 同步加载器（XZC_Sync.lua）在重新注入前会先调这个，把旧实例彻底收掉再加载新源码
if getgenv then
    getgenv().XZC_Unload = function()
        pcall(teardown)
        pcall(function() Library:Unload() end)
    end
end

-- BLOCK TAB
local BlockLeft = Tabs.Block:AddLeftGroupbox("自动格挡", "shield")
getgenv()._qeAbToggle = BlockLeft:AddToggle("AutoBlock", {
    Text = "自动格挡 (检测箱判定)",
    Default = false,
    Callback = function(v)
        -- 外部按钮调 SetValue 时会回灌到这里，直接丢掉，避免两边互相改写
        if getgenv()._qeBlockSyncing then return end
        setAutoBlock(v)
    end,
})
BlockLeft:AddToggle("QE_PreBlock", {
    Text = "预判格挡 (攻击前提前举盾)",
    Default = false,
    Callback = function(v) QE.PreBlock = v end,
})
BlockLeft:AddSlider("QE_PreBlockRange", {
    Text = "预判距离 (格)",
    Min = 4,
    Max = 30,
    Default = 12,
    Rounding = 0,
    Callback = function(v) QE.PreBlockRange = v end,
})
BlockLeft:AddSlider("QE_PreBlockLead", {
    Text = "提前量 (秒)",
    Min = 0,
    Max = 1,
    Default = 0.30,
    Rounding = 2,
    Callback = function(v) QE.PreBlockLead = v end,
})
BlockLeft:AddSlider("QE_PreBlockInterval", {
    Text = "预判间隔 (秒)",
    Min = 0.2,
    Max = 3,
    Default = 1.0,
    Rounding = 2,
    Callback = function(v) QE.PreBlockInterval = v end,
})

local BlockJudge = Tabs.Block:AddRightGroupbox("判定参数", "sliders")
BlockJudge:AddSlider("QE_BoxOffset", {
    Text = "判定箱前移",
    Min = 0,
    Max = 10,
    Default = 3.5,
    Rounding = 1,
    Callback = function(v) QE.BoxOffset = v end,
})
BlockJudge:AddSlider("QE_BoxMul", {
    Text = "判定箱倍率",
    Min = 1,
    Max = 4,
    Default = 2.2,
    Rounding = 1,
    Callback = function(v) QE.BoxMul = v end,
})
BlockJudge:AddSlider("QE_BoxWidthMul", {
    Text = "判定箱宽度倍率",
    Min = 0.5,
    Max = 3,
    Default = 1.0,
    Rounding = 2,
    Callback = function(v) QE.BoxWidthMul = v end,
})
BlockJudge:AddSlider("QE_HitboxDistance", {
    Text = "向前延伸 (格)",
    Min = 0,
    Max = 40,
    Default = 16,
    Rounding = 0,
    Callback = function(v) CONFIG.HitboxDistance = v end,
})
BlockJudge:AddSlider("QE_BoxDura", {
    Text = "检测箱滞留 (秒)",
    Min = 0.1,
    Max = 0.8,
    Default = 0.3,
    Rounding = 2,
    Callback = function(v) QE.BoxDura = v end,
})
BlockJudge:AddSlider("QE_Cooldown", {
    Text = "格挡冷却",
    Min = 0,
    Max = 1,
    Default = 0.10,
    Rounding = 2,
    Callback = function(v) QE.Cooldown = v end,
})
BlockJudge:AddSlider("QE_Delay", {
    Text = "格挡延迟 (秒)",
    Min = 0,
    Max = 0.3,
    Default = 0.10,
    Rounding = 2,
    Callback = function(v) QE.Delay = v end,
})
BlockJudge:AddToggle("QE_FacingCheck", {
    Text = "只挡正面",
    Default = true,
    Callback = function(v) QE.FacingCheck = v end,
})
BlockJudge:AddToggle("QE_WallCheck", {
    Text = "隔墙不格挡",
    Default = false,
    Callback = function(v) QE.WallCheck = v end,
})

local BlockRight = Tabs.Block:AddRightGroupbox("判定箱视觉", "eye")
BlockRight:AddToggle("ShowHitboxVisual", {
    Text = "显示判定箱",
    Default = true,
    Callback = function(v) CONFIG.ShowHitboxVisual = v end,
})
BlockRight:AddToggle("QE_ShowOutline", {
    Text = "描边",
    Default = true,
    Callback = function(v) CONFIG.ShowOutline = v end,
})
BlockRight:AddSlider("HitboxTransparency", {
    Text = "填充透明度",
    Min = 0,
    Max = 1,
    Default = 0.8,
    Rounding = 2,
    Callback = function(v) CONFIG.HitboxTransparency = v end,
})
BlockRight:AddSlider("QE_BoxShowRange", {
    Text = "判定框显示距离 (格)",
    Min = 5,
    Max = 100,
    Default = 35,
    Rounding = 0,
    Callback = function(v) QE.BoxShowRange = v end,
})
BlockRight:AddLabel("判定箱颜色"):AddColorPicker("HitboxColor", {
    Default = CONFIG.HitboxColor,
    Title = "判定箱颜色",
    Callback = function(v) CONFIG.HitboxColor = v end,
})

local BlockCompat = Tabs.Block:AddRightGroupbox("触发兼容", "wrench")
BlockCompat:AddLabel("攻击动画 / 音效没命中 ID 库时用下面几项兜底；一般保持「非循环动画也算攻击」开启即可。", true)
BlockCompat:AddToggle("QE_AnyAttackAnim", {
    Text = "非循环动画也算攻击",
    Default = true,
    Callback = function(v) QE.AnyAttackAnim = v end,
})
BlockCompat:AddToggle("QE_AllAnimTrigger", {
    Text = "任意动画都触发 (极灵敏)",
    Default = false,
    Callback = function(v) QE.AllAnimTrigger = v end,
})
BlockCompat:AddToggle("QE_AnyAttackSound", {
    Text = "任意音效都触发 (备用)",
    Default = false,
    Callback = function(v) QE.AnyAttackSound = v end,
})
BlockCompat:AddDropdown("QE_BlockNameMode", {
    Values = { "轮换", "全部", "固定" },
    Default = "轮换",
    Multi = false,
    Text = "格挡技能名策略",
    Tooltip = "轮换=每次攻击换一个同义词；全部=一次把整张同义词表全发出去（最灵敏也最吵，容易刷屏）；固定=只用第一个",
    Callback = function(v) QE.BlockNameMode = v end,
})
BlockCompat:AddInput("QE_CustomBlockNames", {
    Default = "",
    Numeric = false,
    Finished = false,
    Text = "自定义技能名 (逗号分隔)",
    Tooltip = "留空=用内置同义词表；填了只试自定义的名字，例：Block,Guard,Parry",
    Placeholder = "Block,Guard,Parry",
    Callback = function(v) QE.CustomBlockNames = tostring(v or "") end,
})
BlockCompat:AddToggle("QE_PayloadQuoted", {
    Text = "载荷用引号 \"Block\"",
    Default = false,
    Callback = function(v) QE.PayloadQuoted = v; if v then QE.PayloadPlain = false end end,
})
BlockCompat:AddToggle("QE_PayloadPlain", {
    Text = "载荷用纯文本 Block",
    Default = false,
    Callback = function(v) QE.PayloadPlain = v; if v then QE.PayloadQuoted = false end end,
})

-- COMBAT TAB
local CombatLeft = Tabs.Combat:AddLeftGroupbox("出拳自瞄", "crosshair")
CombatLeft:AddToggle("PunchAimbot", {
    Text = "开启出拳自瞄",
    Default = false,
    Callback = function(v) CONFIG.PunchAimbot = v end,
})
CombatLeft:AddSlider("PunchPrediction", {
    Text = "预判 (秒)",
    Min = 0,
    Max = 1,
    Default = 0.3,
    Rounding = 2,
    Callback = function(v) CONFIG.Prediction = v end,
})
CombatLeft:AddSlider("PunchAimbotRange", {
    Text = "自瞄范围 (格)",
    Min = 10,
    Max = 300,
    Default = 100,
    Rounding = 0,
    Callback = function(v) CONFIG.AimbotRange = v end,
})
CombatLeft:AddLabel("出拳动画播放的瞬间，把角色转向范围内最近的杀手；不改镜头。预判按杀手速度提前量瞄准，0 = 不预判。", true)

-- 旧版 QE 战斗页的「自动出拳」与调试日志
do
    local punchGroup = Tabs.Combat:AddLeftGroupbox("自动出拳 (Godsaken)", "swords")
    punchGroup:AddToggle("AutoPunch", {
        Text = "自动出拳",
        Default = false,
        Callback = function(v) CONFIG.AutoPunch = v end,
    })
    punchGroup:AddSlider("PunchSmoothness", {
        Text = "出拳跟踪平滑度",
        Min = 1,
        Max = 100,
        Default = 80,
        Rounding = 0,
        Callback = function(v) CONFIG.AutoPunchAccuracy = v end,
    })
    punchGroup:AddToggle("DebugLog", {
        Text = "调试日志",
        Default = true,
        Callback = function(v) CONFIG.DEBUG = v end,
    })
    punchGroup:AddLabel("受到攻击后自动朝最近杀手出拳并跟踪；调试日志关闭后不再输出 [NS] 日志。", true)
end

-- STAMINA TAB
local StamLeft = Tabs.Stamina:AddLeftGroupbox("体力调节", "zap")
StamLeft:AddToggle("InfStamina", {
    Text = "无限体力",
    Default = false,
    Callback = setInfStamina,
})
StamLeft:AddSlider("StaminaMax", {
    Text = "体力上限",
    Min = 100,
    Max = 999,
    Default = 999,
    Rounding = 0,
    Callback = function(v)
        MISC.StaminaMax = v
        if MISC.InfStamina then applyInfStamina() end
    end,
})
StamLeft:AddLabel("开启时把体力固定在上限；关闭后还原成游戏原值。", true)

-- 旧版 QE 功能页：生存 / 杀手 / 透视 / 杂项 / 自动背刺
do
    -- ===== 生存 =====
    local survL = Tabs.Survival:AddLeftGroupbox("Dusekkar 与 Chance", "target")
    survL:AddToggle("SilentAimDusekkar", {
        Text = "静默自瞄 Dusekkar",
        Default = false,
        Callback = function(v)
            CONFIG.SilentAimDusekkar = v
            QE.SilentAimDusekkarEnabled = v
            if v then pcall(EnsureDusekkarHook) end
        end,
    })
    survL:AddDropdown("SilentAimTarget", {
        Values = { "杀手", "幸存者" },
        Default = "杀手",
        Multi = false,
        Text = "静默自瞄目标",
        Callback = function(val) CONFIG.SilentAimTarget = val end,
    })
    survL:AddToggle("ShootAimHelper", {
        Text = "射击辅助瞄准",
        Default = false,
        Callback = function(val)
            CONFIG.Shoot_Aim_helper = val
            pcall(SetupShootAimHelper)
        end,
    })
    survL:AddDropdown("ShootAimMethod", {
        Values = { "锁定人形根", "锁定人形根 + 相机" },
        Default = "锁定人形根",
        Multi = false,
        Text = "自瞄方式",
        Callback = function(val) CONFIG.Shoot_Aim_helper_method = val end,
    })
    survL:AddSlider("ShootLockAim", {
        Text = "锁定时长 (秒)",
        Min = 1,
        Max = 2,
        Default = 1.6,
        Rounding = 1,
        Callback = function(val) CONFIG.Shoot_Aim_helper_look_loock = val end,
    })
    survL:AddToggle("Shoot360Spin", {
        Text = "射击 360 旋转",
        Default = false,
        Callback = function(val) CONFIG.Shoot_360_Spin = val end,
    })
    survL:AddToggle("AutoCoinFlip", {
        Text = "自动抛硬币 (Chance)",
        Default = false,
        Callback = function(val)
            CONFIG.AutoCoinFlip = val
            pcall(SetupAutoCoinFlip)
        end,
    })

    local survR = Tabs.Survival:AddRightGroupbox("Veeronica 与 Shedletsky", "user")
    survR:AddToggle("VeerAutoTrick", {
        Text = "自动特技 (Veeronica)",
        Default = false,
        Callback = function(v)
            if v then pcall(VeerATStart) else pcall(VeerATStop) end
        end,
    })
    survR:AddToggle("ShadAutoSlash", {
        Text = "自动挥砍 (Shedletsky)",
        Default = false,
        Callback = function(v)
            ShadAutoSlash.Enabled = v
            pcall(ShadAutoSlash_FUNC)
        end,
    })
    survR:AddSlider("SlashDelay", {
        Text = "挥砍延迟 (秒)",
        Min = 0.05,
        Max = 1,
        Default = 0.1,
        Rounding = 2,
        Callback = function(v)
            ShadAutoSlash.Delay = v
            if ShadAutoSlash.Enabled then pcall(ShadAutoSlash_FUNC) end
        end,
    })
    survR:AddSlider("SlashDistance", {
        Text = "挥砍距离 (格)",
        Min = 3,
        Max = 30,
        Default = 10,
        Rounding = 0,
        Callback = function(v) ShadAutoSlash.Distance = v end,
    })

    -- ===== 杀手 =====
    local kilL = Tabs.Killer:AddLeftGroupbox("虚空冲刺 (Noli)", "skull")
    kilL:AddToggle("VoidRushControl", {
        Text = "虚空冲刺控制 (Noli)",
        Default = false,
        Callback = function(v) pcall(setVoidRushControl, v) end,
    })
    kilL:AddSlider("NoliInitialTurnMult", {
        Text = "Noli 初始转向倍率",
        Min = 100,
        Max = 5000,
        Default = 1000,
        Rounding = 0,
        Callback = function(v)
            CONFIG.NoliTurnMult = v
            if CONFIG.VoidRushControl then pcall(ApplyVoidRushControl) end
        end,
    })
    kilL:AddSlider("NoliTurnSpeed", {
        Text = "Noli 转向速度",
        Min = 1000,
        Max = 50000,
        Default = 10000,
        Rounding = 0,
        Callback = function(v)
            CONFIG.NoliTurnSpeed = v
            if CONFIG.VoidRushControl then pcall(ApplyVoidRushControl) end
        end,
    })
    kilL:AddButton({
        Text = "强制应用虚空冲刺",
        Func = function() pcall(ApplyVoidRushControl) end,
    })

    local kilR = Tabs.Killer:AddRightGroupbox("HDT 贴身 (QE)", "zap")
    kilR:AddToggle("QE_HDT", {
        Text = "开启 HDT (冲向杀手)",
        Default = false,
        Callback = function(v)
            QE.HDT = v
            if not v then pcall(QEStopHDT) end
        end,
    })
    kilR:AddSlider("QE_HDTRange", {
        Text = "触发距离 (格)",
        Min = 5,
        Max = 60,
        Default = 18,
        Rounding = 0,
        Callback = function(v) QE.HDTRange = v end,
    })
    kilR:AddSlider("QE_HDTSpeed", {
        Text = "跟随速度",
        Min = 10,
        Max = 200,
        Default = 60,
        Rounding = 0,
        Callback = function(v) QE.HDTSpeed = v end,
    })
    kilR:AddSlider("QE_HDTDuration", {
        Text = "持续时间 (秒)",
        Min = 0.1,
        Max = 3,
        Default = 0.6,
        Rounding = 1,
        Callback = function(v) QE.HDTDuration = v end,
    })
    kilR:AddToggle("QE_HDTBindToBlock", {
        Text = "格挡时自动触发",
        Default = false,
        Callback = function(v) QE.HDTOnBlock = v end,
    })

    -- ===== 透视 =====
    local espL = Tabs.ESP:AddLeftGroupbox("玩家透视", "eye")
    espL:AddToggle("EspKiller", {
        Text = "杀手透视",
        Default = false,
        Callback = function(v) ESP_CFG.EspKiller = v end,
    }):AddColorPicker("KillerColor", {
        Default = ESP_CFG.killerColor,
        Title = "杀手颜色",
        Callback = function(c) ESP_CFG.killerColor = c end,
    })
    espL:AddToggle("EspSurv", {
        Text = "幸存者透视",
        Default = false,
        Callback = function(v) ESP_CFG.EspSurv = v end,
    }):AddColorPicker("SurvivorColor", {
        Default = ESP_CFG.survivorColor,
        Title = "幸存者颜色",
        Callback = function(c) ESP_CFG.survivorColor = c end,
    })

    local espR = Tabs.ESP:AddRightGroupbox("物件与样式", "package")
    espR:AddToggle("EspGen", {
        Text = "发电机透视",
        Default = false,
        Callback = function(v) ESP_CFG.EspGen = v end,
    }):AddColorPicker("GeneratorColor", {
        Default = ESP_CFG.generatorColor,
        Title = "发电机颜色",
        Callback = function(c) ESP_CFG.generatorColor = c end,
    })
    espR:AddToggle("EspItem", {
        Text = "物品透视",
        Default = false,
        Callback = function(v) ESP_CFG.EspItem = v end,
    }):AddColorPicker("ItemColor", {
        Default = ESP_CFG.itemColor,
        Title = "道具颜色",
        Callback = function(c) ESP_CFG.itemColor = c end,
    })
    espR:AddToggle("EspGear", {
        Text = "装备透视",
        Default = false,
        Callback = function(v) ESP_CFG.EspGear = v end,
    }):AddColorPicker("GearColor", {
        Default = ESP_CFG.gearColor,
        Title = "装备颜色",
        Callback = function(c) ESP_CFG.gearColor = c end,
    })
    espR:AddToggle("OutlineOnly", {
        Text = "仅描边",
        Default = false,
        Callback = function(v) ESP_CFG.OutlineOnly = v end,
    })
    espR:AddToggle("NoOutline", {
        Text = "仅填充 (无描边)",
        Default = false,
        Callback = function(v) ESP_CFG.NoOutline = v end,
    })
    espR:AddButton({
        Text = "清除所有透视",
        Func = function()
            for m in pairs(ESP_Cache) do pcall(ESP_Drop, m) end
            table.clear(ESP_Cache)
            table.clear(ESP_GearCache)
        end,
    })

    -- ===== 杂项 =====
    local miscL = Tabs.Misc:AddLeftGroupbox("通用与降负载", "box")
    miscL:AddToggle("Fullbright", {
        Text = "全亮",
        Default = false,
        Callback = setFullbright,
    })
    miscL:AddToggle("LowGraphics", {
        Text = "低画质 (降负载)",
        Default = false,
        Callback = function(v)
            if v then pcall(EnableLG) else pcall(DisableLG) end
        end,
    })

    local invisG = Tabs.Misc:AddLeftGroupbox("隐身", "ghost")
    invisG:AddToggle("InvisibleToggle", {
        Text = "隐身",
        Default = false,
        Callback = setInvisible,
    }):AddKeyPicker("InvisibleKey", {
        Default = "G",
        SyncToggleState = true,
        Mode = "Toggle",
        Text = "隐身按键",
    })
    invisG:AddInput("InvisibleOffset", {
        Default = "-200000",
        Numeric = true,
        Finished = false,
        Text = "Y 轴偏移",
        Tooltip = "角色 CFrame 的 Y 轴偏移，默认 -200000",
        Placeholder = "-200000",
        Callback = function(val)
            local n = tonumber(val)
            if n then InvisState.OffsetY = n end
        end,
    })

    local miscR = Tabs.Misc:AddRightGroupbox("视野", "video")
    miscR:AddSlider("FOVValue", {
        Text = "视野值",
        Min = MIN_FOV,
        Max = MAX_FOV,
        Default = FOV_DEFAULT,
        Rounding = 0,
        Callback = setFOV,
    })
    miscR:AddButton({
        Text = "重置视野",
        Func = function() pcall(resetFOV) end,
    })

    local utilG = Tabs.Misc:AddRightGroupbox("实用工具 (QE)", "wrench")
    utilG:AddToggle("QE_Noclip", {
        Text = "穿墙",
        Default = false,
        Callback = function(v) QE.Noclip = v end,
    })
    utilG:AddToggle("QE_AntiSlow", {
        Text = "免疫减速",
        Default = false,
        Callback = function(v) QE.AntiSlow = v end,
    })
    utilG:AddToggle("QE_NoFog", {
        Text = "去除雾效",
        Default = false,
        Callback = function(v) QE.NoFog = v end,
    })

    -- ===== 自动背刺 =====
    local bsL = Tabs.Backstab:AddLeftGroupbox("背刺", "zap")
    bsL:AddToggle("BsEnabled", {
        Text = "开启自动背刺",
        Default = false,
        Callback = function(v) BS.Enabled = v end,
    })
    bsL:AddToggle("BsDashstab", {
        Text = "开启冲刺背刺",
        Default = false,
        Callback = function(v) BS.DashstabEnabled = v end,
    })
    bsL:AddToggle("BsAutoStuds", {
        Text = "自动站位",
        Default = false,
        Callback = function(v) BS.AutoStuds = v end,
    })
    bsL:AddToggle("BsDetectPing", {
        Text = "检测延迟",
        Default = false,
        Callback = function(v) BS.DetectPing = v end,
    })
    bsL:AddToggle("BsMoreDirect", {
        Text = "更直接路径",
        Default = false,
        Callback = function(v) BS.MoreDirect = v end,
    })
    bsL:AddToggle("BsDistCheck", {
        Text = "距离检测",
        Default = false,
        Callback = function(v) BS.DistCheck = v end,
    })

    local bsR = Tabs.Backstab:AddRightGroupbox("设置", "sliders")
    bsR:AddSlider("BsDistCheckStuds", {
        Text = "距离检测阈值 (格)",
        Min = 1,
        Max = 20,
        Default = 7,
        Rounding = 1,
        Callback = function(v) BS.DistCheckStuds = v end,
    })
    bsR:AddSlider("BsStartDelay", {
        Text = "起始延迟 (秒)",
        Min = 0,
        Max = 1,
        Default = 0.05,
        Rounding = 2,
        Callback = function(v) BS.StartDelay = v end,
    })
    bsR:AddSlider("BsDuration", {
        Text = "持续时间 (秒)",
        Min = 0.05,
        Max = 1,
        Default = 0.2,
        Rounding = 2,
        Callback = function(v) BS.Duration = v end,
    })
    bsR:AddSlider("BsBehindStuds", {
        Text = "背后判定距离 (格)",
        Min = 1,
        Max = 10,
        Default = 4,
        Rounding = 1,
        Callback = function(v) BS.BehindStuds = v end,
    })
    bsR:AddSlider("BsAutoStandStuds", {
        Text = "自动起身距离 (格)",
        Min = 1,
        Max = 10,
        Default = 5.5,
        Rounding = 1,
        Callback = function(v) BS.AutoStandStuds = v end,
    })
    bsR:AddSlider("BsAutoRunStuds", {
        Text = "自动跑动距离 (格)",
        Min = 1,
        Max = 10,
        Default = 3.4,
        Rounding = 1,
        Callback = function(v) BS.AutoRunStuds = v end,
    })
end

-- UI SETTINGS TAB
local UiMenuGroup = Tabs["UI Settings"]:AddLeftGroupbox("菜单", "wrench")
-- ID 库面板：显示合并后的各类目条数，并给出未验证 ID 的开关
local IdCount = {}
for name, tbl in pairs({
    punch = ID_DB.punch, slash = ID_DB.slash, sound = ID_DB.sound,
    dusekkar = ID_DB.dusekkar, unverified = ID_DB.unverified,
}) do
    local n = 0
    for _ in pairs(tbl) do n = n + 1 end
    IdCount[name] = n
end

local IdGroup = Tabs["UI Settings"]:AddRightGroupbox("ID 库 (合并版)", "box")
IdGroup:AddLabel(string.format(
    "出拳 %d  |  挥砍 %d  |  音效 %d  |  Dusekkar %d",
    IdCount.punch, IdCount.slash, IdCount.sound, IdCount.dusekkar), true)
IdGroup:AddLabel(string.format(
    "QE 未验证 ID: %d  (已隔离，默认关闭)", IdCount.unverified), true)
IdGroup:AddToggle("QE_UseUnverifiedIDs", {
    Text = "使用未验证的 QE ID",
    Default = false,
    Callback = function(v) QE.UseUnverifiedIDs = v end,
})
IdGroup:AddToggle("QE_LogUnknownIDs", {
    Text = "记录未匹配动画 ID",
    Default = true,
    Callback = function(v) QE.LogUnknownIDs = v end,
})

UiMenuGroup:AddButton({
    Text = "卸载脚本",
    Func = function() teardown(); Library:Unload() end,
})
pcall(function() Library:OnUnload(teardown) end)   -- 兼容右上角关闭/热重载
UiMenuGroup:AddLabel("菜单按键"):AddKeyPicker("MenuKeybind", {
    Default = "RightShift",
    NoUI = true,
    Text = "菜单呼出键",
})
Library.ToggleKeybind = Options.MenuKeybind

log("atheism v0.4.0 loaded · 原版 Forsaken · 格挡名=" .. tostring(QE.BlockNameMode))
if Library and Library.SetPanel then pcall(Library.SetPanel, true) end
