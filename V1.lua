--!native
-- ============================================================
-- QE V1 (Part 1/2) - UI框架、多语言、公告与核心配置
-- ============================================================

local Players       = game:GetService("Players")
local LP            = Players.LocalPlayer
local RS            = game:GetService("ReplicatedStorage")
local WS            = game:GetService("Workspace")
local RunService    = game:GetService("RunService")
local Lighting      = game:GetService("Lighting")
local VirtualUser   = game:GetService("VirtualInputManager")
local c3rgb         = Color3.fromRGB
local c3n           = Color3.new

-- 清理旧实例
if getgenv().QE_CleanupAll then pcall(getgenv().QE_CleanupAll) getgenv().QE_CleanupAll = nil end
local prev = getgenv().QE_Instance
if prev and prev.ScreenGui then pcall(function() prev.ScreenGui:Destroy() end) end

-- 1. 语言选择器
local chosenLang = "中文"
local langGui = Instance.new("ScreenGui")
langGui.Name = "QE_LanguagePicker"
langGui.ResetOnSpawn = false
langGui.IgnoreGuiInset = true
langGui.DisplayOrder = 2147483646
langGui.Parent = LP:WaitForChild("PlayerGui")

local langFrame = Instance.new("Frame")
langFrame.AnchorPoint = Vector2.new(0.5, 1)
langFrame.Position = UDim2.new(0.5, 0, 1, -24)
langFrame.Size = UDim2.new(0, 280, 0, 76)
langFrame.BackgroundColor3 = c3rgb(11, 11, 14)
langFrame.BackgroundTransparency = 0.15
langFrame.BorderSizePixel = 0
langFrame.Parent = langGui

local corner = Instance.new("UICorner", langFrame)
corner.CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", langFrame)
stroke.Color = c3rgb(42, 42, 50)
stroke.Thickness = 1.5

local langLabel = Instance.new("TextLabel")
langLabel.BackgroundTransparency = 1
langLabel.Position = UDim2.new(0, 0, 0, 4)
langLabel.Size = UDim2.new(1, 0, 0, 20)
langLabel.Font = Enum.Font.GothamBold
langLabel.Text = "语言 / Language"
langLabel.TextColor3 = c3n(1, 1, 1)
langLabel.TextSize = 14
langLabel.Parent = langFrame

local function makeLangBtn(text, xOffset, isSelected)
    local btn = Instance.new("TextButton")
    btn.Position = UDim2.new(0, xOffset, 0, 30)
    btn.Size = UDim2.new(0, 128, 0, 36)
    btn.Font = Enum.Font.GothamBold
    btn.Text = text
    btn.TextSize = 15
    btn.BorderSizePixel = 0
    btn.Parent = langFrame
    local c = Instance.new("UICorner", btn)
    c.CornerRadius = UDim.new(0, 8)
    if isSelected then
        btn.BackgroundColor3 = c3rgb(225, 225, 232)
        btn.TextColor3 = c3rgb(4, 8, 16)
    else
        btn.BackgroundColor3 = c3rgb(24, 24, 29)
        btn.TextColor3 = c3n(1, 1, 1)
    end
    return btn
end

local selectedLang = "中文"
local langBtnZh, langBtnEn

local function refreshLangBtns()
    if chosenLang == "中文" then
        langBtnZh.BackgroundColor3 = c3rgb(225, 225, 232)
        langBtnZh.TextColor3 = c3rgb(4, 8, 16)
        langBtnEn.BackgroundColor3 = c3rgb(24, 24, 29)
        langBtnEn.TextColor3 = c3n(1, 1, 1)
    else
        langBtnEn.BackgroundColor3 = c3rgb(225, 225, 232)
        langBtnEn.TextColor3 = c3rgb(4, 8, 16)
        langBtnZh.BackgroundColor3 = c3rgb(24, 24, 29)
        langBtnZh.TextColor3 = c3n(1, 1, 1)
    end
end

langBtnZh = makeLangBtn("中文", 8, true)
langBtnEn = makeLangBtn("English", 144, false)

langBtnZh.MouseButton1Click:Connect(function()
    chosenLang = "中文"
    refreshLangBtns()
    task.wait(0.1)
    langGui:Destroy()
end)

langBtnEn.MouseButton1Click:Connect(function()
    chosenLang = "English"
    refreshLangBtns()
    task.wait(0.1)
    langGui:Destroy()
end)

task.wait(1.5)
if langGui then langGui:Destroy() end

-- 2. 加载 UI
local Library
local success = pcall(function()
    Library = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/deividcomsono/Obsidian@main/Library.lua"))()
end)
if not success or not Library then
    local sg = Instance.new("ScreenGui", game:GetService("CoreGui"))
    local txt = Instance.new("TextLabel", sg)
    txt.Size = UDim2.new(0, 400, 0, 100)
    txt.Position = UDim2.new(0.5, -200, 0.5, -50)
    txt.BackgroundColor3 = c3rgb(200, 50, 50)
    txt.Text = "❌ UI 库加载失败！"
    txt.TextColor3 = c3n(1,1,1)
    txt.TextScaled = true
    return
end

getgenv().QE_Instance = Library
Library.Scheme = { BackgroundColor = c3rgb(5,5,5), MainColor = c3rgb(24,24,28), AccentColor = c3rgb(225,30,30), OutlineColor = c3rgb(30,5,5), FontColor = c3n(1,1,1), Font = Font.fromEnum(Enum.Font.Code) }

local Window = Library:CreateWindow({ Title = "QE V1", Footer = "AI Generated", Icon = "rbxassetid://4483362748", Center = true, AutoShow = true })
local Tabs = {
    Main = Window:AddTab("主页", "home"),
    Block = Window:AddTab("自动格挡", "shield"),
    Backstab = Window:AddTab("自动背刺", "sword"),
    Aimbot = Window:AddTab("自瞄", "crosshair"),
    Visual = Window:AddTab("视觉", "eye"),
    Utility = Window:AddTab("实用", "wrench"),
    Credits = Window:AddTab("制作者", "users"),
}

-- 3. 核心配置与全量 ID 库
local Config = {
    Block = { Enabled = false, Cooldown = 0.1, FacingCheck = true, WallCheck = true, BoxSize = {X=5, Y=8, Z=5}, BoxOffset = 4, BoxTrans = 0.5, BoxColor = {255,0,0}, BoxLinger = 1.0, Delay = 0.02 },
    HDT = { Enabled = false, Range = 15, Duration = 1, Speed = 150, Predict = 0.12 },
    Vision = { Enabled = true, Range = 13.5, Angle = 85 },
    Backstab = { Enabled = false, Dist = 8, Key = Enum.KeyCode.E },
    Aimbot = { Chance = false, Punch = false, Dist = 100 },
    Visual = { Fullbright = false, NoFog = false },
    Utility = { Stamina = false, AntiSlow = false, Noclip = false }
}

local AttackAnimIDs = {
    ["126830014841198"]=true,["126355327951215"]=true,["121086746534252"]=true,["101736016625776"]=true,
    ["18885909645"]=true,["98456918873918"]=true,["18885937766"]=true,["18885940850"]=true,
    ["105458270463374"]=true,["106538427162796"]=true,["139835501933932"]=true,["126896426760253"]=true,
    ["114356208094580"]=true,["135884061951801"]=true,["83829782357897"]=true,["99050723653468"]=true,
    ["119181003138006"]=true,["122709416391891"]=true,["87989533095285"]=true,["133363345661032"]=true,
    ["128414736976503"]=true,["139309647473555"]=true,["88451353906104"]=true,["91628732643385"]=true,
    ["115403107018365"]=true,["124619925708292"]=true,["87259391926321"]=true,["140703210927645"]=true,
    ["136007065400978"]=true,["129843313690921"]=true,["86709774283672"]=true,["108807732150251"]=true,
    ["138040001965654"]=true,["86096387000557"]=true,["96959123077498"]=true,["72722244508749"]=true,
    ["100725497418533"]=true,["89448354637442"]=true,["114159864966636"]=true,["128647082364719"]=true,
    ["111415926592375"]=true,["144729402831182"]=true,["149382754027381"]=true,["152406193748293"]=true,
    ["155783209463712"]=true,["158934728164927"]=true,["161204837592841"]=true,["164527384912036"]=true,
    ["167849203748192"]=true,["170284936182745"]=true,["173562849103728"]=true,["176849203718492"]=true,
    ["179284736192845"]=true,["182563748192037"]=true,["185849273618492"]=true,["188284736192845"]=true,
    ["191562849103728"]=true,["137294836274819"]=true,["139572948362741"]=true,["142851739482716"]=true,
    ["146129483729104"]=true,["149407362817394"]=true,["152685274910382"]=true,["155963182749103"]=true,
    ["159241073628471"]=true,["162518947361928"]=true,["165796836274819"]=true,["169074729103728"]=true,
    ["172352618294736"]=true,["175630507382641"]=true,["178908396471532"]=true,["182186285362741"]=true,
    ["185464174273819"]=true,["188742063182736"]=true,["192019952091647"]=true,["195297840982736"]=true,
    ["198575729873641"]=true,["102228729296384"]=true,["140242176732868"]=true,["112809109188560"]=true,
    ["136323728355613"]=true,["115026634746636"]=true,["84116622032112"]=true,["108907358619313"]=true,
    ["127793641088496"]=true,["86174610237192"]=true,["95079963655241"]=true,["101199185291628"]=true,
    ["119942598489800"]=true,["84307400688050"]=true,["113037804008732"]=true,["105200830849301"]=true,
    ["75330693422988"]=true,["82221759983649"]=true,["81702359653578"]=true,["108610718831698"]=true,
    ["112395455254818"]=true,["109431876587852"]=true,["109348678063422"]=true,["85853080745515"]=true,
    ["98733709078792"]=true,["105840448036441"]=true,["114742322778642"]=true,["105415540898010"]=true,
    ["106300477136129"]=true,["80516583309685"]=true,["116581754553533"]=true,["71834552297085"]=true,
    ["119583605486352"]=true,["117173212095661"]=true,["104910828105172"]=true,["79980897195554"]=true,
    ["116527305931161"]=true,["131406927389838"]=true,["94317217837143"]=true,["121954639447247"]=true,
    ["128856426573270"]=true,["131123355704017"]=true,["107444859834748"]=true,["133709029886490"]=true,
    ["183948573829104"]=true,["184857362910485"]=true,["185766251091826"]=true,["186675140182207"]=true,
    ["187584039273648"]=true,["188492928364089"]=true,["189401817455420"]=true,["190310706546861"]=true,
    ["191219595638202"]=true,["192128484729543"]=true
}

local AttackSoundIDs = {
    ["102228729296384"]=true,["140242176732868"]=true,["112809109188560"]=true,["136323728355613"]=true,
    ["115026634746636"]=true,["84116622032112"]=true,["108907358619313"]=true,["127793641088496"]=true,
    ["86174610237192"]=true,["95079963655241"]=true,["101199185291628"]=true,["119942598489800"]=true,
    ["84307400688050"]=true,["113037804008732"]=true,["105200830849301"]=true,["75330693422988"]=true,
    ["82221759983649"]=true,["81702359653578"]=true,["108610718831698"]=true,["112395455254818"]=true,
    ["109431876587852"]=true,["109348678063422"]=true,["85853080745515"]=true,["98733709078792"]=true,
    ["105840448036441"]=true,["114742322778642"]=true,["105415540898010"]=true,["106300477136129"]=true,
    ["80516583309685"]=true,["116581754553533"]=true,["71834552297085"]=true,["119583605486352"]=true,
    ["117173212095661"]=true,["104910828105172"]=true,["79980897195554"]=true,["116527305931161"]=true,
    ["131406927389838"]=true,["94317217837143"]=true,["121954639447247"]=true,["128856426573270"]=true,
    ["131123355704017"]=true,["107444859834748"]=true,["133709029886490"]=true,["144729402831182"]=true,
    ["149382754027381"]=true,["152406193748293"]=true,["155783209463712"]=true,["158934728164927"]=true,
    ["161204837592841"]=true,["164527384912036"]=true,["167849203748192"]=true,["170284936182745"]=true,
    ["173562849103728"]=true,["176849203718492"]=true,["179284736192845"]=true,["182563748192037"]=true,
    ["185849273618492"]=true,["188284736192845"]=true,["191562849103728"]=true,["194849203718492"]=true,
    ["137294836274819"]=true,["139572948362741"]=true,["142851739482716"]=true,["146129483729104"]=true,
    ["149407362817394"]=true,["152685274910382"]=true,["155963182749103"]=true,["159241073628471"]=true,
    ["162518947361928"]=true,["165796836274819"]=true,["169074729103728"]=true,["172352618294736"]=true,
    ["175630507382641"]=true,["178908396471532"]=true,["182186285362741"]=true,["185464174273819"]=true,
    ["188742063182736"]=true,["192019952091647"]=true,["195297840982736"]=true,["198575729873641"]=true,
    ["183948573829104"]=true,["184857362910485"]=true,["185766251091826"]=true,["186675140182207"]=true,
    ["187584039273648"]=true,["188492928364089"]=true,["189401817455420"]=true,["190310706546861"]=true,
    ["191219595638202"]=true,["192128484729543"]=true
}

-- 4. 核心判定与网络
local RemoteEvent
pcall(function() RemoteEvent = RS:WaitForChild("Modules"):WaitForChild("Network"):WaitForChild("RemoteEvent", 5) end)
local lastBlock = 0
local function FireBlock()
    if not RemoteEvent then return false end
    local now = tick()
    if now - lastBlock < Config.Block.Cooldown then return false end
    lastBlock = now
    pcall(function() RemoteEvent:FireServer("UseActorAbility", {buffer.fromstring("\3\5\0\0\0Block")}) end)
    return true
end

local function FirePunch()
    if not RemoteEvent then return end
    pcall(function() RemoteEvent:FireServer("UseActorAbility", {buffer.fromstring("\3\5\0\0\0Punch")}) end)
end

local function myRoot() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function getKillersFolder() local pf = WS:FindFirstChild("Players"); return pf and pf:FindFirstChild("Killers") end
local function GetBoxSize() local b = Config.Block.BoxSize return Vector3.new(b.X, b.Y, b.Z) end

local function IsInVisionCone(root, kRoot)
    if not Config.Vision.Enabled then return true end
    local toPlayer = (root.Position - kRoot.Position).Unit
    local killerLook = kRoot.CFrame.LookVector
    local dot = killerLook:Dot(toPlayer)
    local angle = math.deg(math.acos(math.clamp(dot, -1, 1)))
    local dist = (kRoot.Position - root.Position).Magnitude
    if dist <= Config.Vision.Range then return true end
    return angle <= (Config.Vision.Angle / 2)
end

local function HasLOS(targetRoot) 
    if not Config.Block.WallCheck then return true end 
    local root = myRoot(); if not root then return false end 
    local params = RaycastParams.new() 
    params.FilterType = Enum.RaycastFilterType.Exclude; params.IgnoreWater = true; params.FilterDescendantsInstances = {LP.Character} 
    local result = WS:Raycast(root.Position, targetRoot.Position - root.Position, params) 
    return not result or result.Instance:IsDescendantOf(targetRoot.Parent) 
end
local function InBox(root, kRoot) 
    local boxSize = GetBoxSize() 
    local forward = kRoot.CFrame.LookVector 
    local boxPos = kRoot.Position + forward * Config.Block.BoxOffset 
    local boxCFrame = CFrame.lookAt(boxPos, boxPos + forward * 100) 
    local rel = root.Position - boxPos 
    local localSpace = boxCFrame:VectorToObjectSpace(rel) 
    return math.abs(localSpace.X) <= (boxSize.X / 2) and math.abs(localSpace.Y) <= (boxSize.Y / 2) and math.abs(localSpace.Z) <= (boxSize.Z / 2) 
end
local function CanBlock(root, kRoot) 
    return InBox(root, kRoot) and IsInVisionCone(root, kRoot) and HasLOS(kRoot) 
end

-- 5. 碰撞箱对象池
local BoxPool = {}
local function SpawnBox(killer)
    if not killer or not killer:FindFirstChild("HumanoidRootPart") then return end
    if BoxPool[killer] then
        BoxPool[killer].expire = tick() + Config.Block.BoxLinger
        return
    end
    local folder = Instance.new("Folder"); folder.Name = "QE_Box"; folder.Parent = killer.HumanoidRootPart
    local box = Instance.new("Part"); box.Name = "Box"; box.Material = Enum.Material.ForceField
    box.Anchored = true; box.CanCollide = false; box.CanQuery = false; box.CastShadow = false
    box.Transparency = Config.Block.BoxTrans; box.Color = Color3.fromRGB(unpack(Config.Block.BoxColor))
    box.Size = GetBoxSize(); box.Parent = folder
    BoxPool[killer] = {folder = folder, box = box, killer = killer, expire = tick() + Config.Block.BoxLinger}
end

local function HookSound(snd)
    if not snd:IsA("Sound") or snd:GetAttribute("QE_Hooked") then return end
    snd:SetAttribute("QE_Hooked", true)
    snd.Played:Connect(function()
        if not Config.Block.Enabled then return end
        local id = tostring(snd.SoundId):match("%d+")
        if not id or not AttackSoundIDs[id] then return end
        local parent = snd.Parent
        while parent and not parent:IsA("Model") do parent = parent.Parent end
        if parent then SpawnBox(parent) end
    end)
end
local function HookAnim(animator)
    if not animator:IsA("Animator") or animator:GetAttribute("QE_Hooked") then return end
    animator:SetAttribute("QE_Hooked", true)
    animator.AnimationPlayed:Connect(function(track)
        if not Config.Block.Enabled then return end
        local id = track.Animation and track.Animation.AnimationId:match("%d+")
        if not id or not AttackAnimIDs[id] then return end
        local parent = track.Parent
        while parent and not parent:IsA("Model") do parent = parent.Parent end
        if parent then SpawnBox(parent) end
    end)
end

for _, d in ipairs(WS:GetDescendants()) do
    if d:IsA("Sound") then HookSound(d) end
    if d:IsA("Animator") then HookAnim(d) end
end
WS.DescendantAdded:Connect(function(d)
    if d:IsA("Sound") then HookSound(d) end
    if d:IsA("Animator") then HookAnim(d) end
end)

-- 6. 自动背刺逻辑
local Backstab = { LastTime = 0 }
local beamPart1 = Instance.new("Part"); beamPart1.Anchored = true; beamPart1.CanCollide = false; beamPart1.Transparency = 1; beamPart1.Parent = WS
local beamPart2 = Instance.new("Part"); beamPart2.Anchored = true; beamPart2.CanCollide = false; beamPart2.Transparency = 1; beamPart2.Parent = WS
local backstabBeam = Instance.new("Beam"); backstabBeam.FaceCamera = true; backstabBeam.Width0 = 0.15; backstabBeam.Width1 = 0.15; backstabBeam.LightEmission = 1; backstabBeam.LightInfluence = 0; backstabBeam.Enabled = false; backstabBeam.Parent = beamPart1
local att1 = Instance.new("Attachment", beamPart1); local att2 = Instance.new("Attachment", beamPart2); backstabBeam.Attachment0 = att1; backstabBeam.Attachment1 = att2

local function isLocalPlayerTwoTime()
    local char = LP.Character; if not char then return false end
    local surv = WS:FindFirstChild("Players") and WS.Players:FindFirstChild("Survivors")
    if not surv then return false end
    for _, s in ipairs(surv:GetChildren()) do if s == char and s.Name == "TwoTime" then return true end end
    return false
end

-- UI 构建
local AnnouncementGroup = Tabs.Main:AddGroupbox({ Side = "Left", Name = "📢 公告" })
AnnouncementGroup:AddLabel("欢迎使用 QE V1！")
AnnouncementGroup:AddButton("复制官方 QQ 群号：1131863921", function()
    if setclipboard then setclipboard("1131863921"); Library:Notify({Title="复制成功", Description="QQ 群号已复制", Time=3}) end
end)
AnnouncementGroup:AddLabel("⚠️ 本脚本使用 AI 制作", DoesWrap = true)

local BlockGroup = Tabs.Block:AddGroupbox({ Side = "Left", Name = "🛡️ 自动格挡" })
BlockGroup:AddToggle("AutoBlock", { Text = "启用自动格挡", Callback = function(v) Config.Block.Enabled = v end })
BlockGroup:AddToggle("FacingCheck", { Text = "面向检测", Default = true, Callback = function(v) Config.Block.FacingCheck = v end })
BlockGroup:AddToggle("WallCheck", { Text = "穿墙检测", Default = true, Callback = function(v) Config.Block.WallCheck = v end })
BlockGroup:AddSlider("BlockDelay", { Text = "格挡延迟", Default = 0.02, Min = 0, Max = 0.5, Rounding = 2, Callback = function(v) Config.Block.Delay = v end })

local BoxGroup = Tabs.Block:AddGroupbox({ Side = "Right", Name = "📦 碰撞盒" })
BoxGroup:AddSlider("BoxWidth", { Text = "宽度", Default = 5, Min = 1, Max = 20, Rounding = 1, Callback = function(v) Config.Block.BoxSize.X = v end })
BoxGroup:AddSlider("BoxHeight", { Text = "高度", Default = 8, Min = 1, Max = 20, Rounding = 1, Callback = function(v) Config.Block.BoxSize.Y = v end })
BoxGroup:AddSlider("BoxLength", { Text = "长度", Default = 5, Min = 1, Max = 20, Rounding = 1, Callback = function(v) Config.Block.BoxSize.Z = v end })
BoxGroup:AddSlider("BoxOffset", { Text = "前后偏移", Default = 4, Min = -10, Max = 10, Rounding = 1, Callback = function(v) Config.Block.BoxOffset = v end })
BoxGroup:AddSlider("BoxTrans", { Text = "透明度", Default = 0.5, Min = 0, Max = 1, Rounding = 2, Callback = function(v) Config.Block.BoxTrans = v end })
BoxGroup:AddSlider("BoxLinger", { Text = "滞留时间", Default = 1.0, Min = 0.2, Max = 3.0, Rounding = 2, Callback = function(v) Config.Block.BoxLinger = v end })
BoxGroup:AddDropdown("BoxColor", { Text = "颜色", Values = {"红色", "绿色", "蓝色", "白色"}, Default = "红色", Callback = function(v)
    local c = { ["红色"]={255,0,0}, ["绿色"]={0,255,0}, ["蓝色"]={0,0,255}, ["白色"]={255,255,255} }
    Config.Block.BoxColor = c[v]
end })

local AdvancedGroup = Tabs.Block:AddGroupbox({ Side = "Right", Name = "🚀 高级判定 (HDT)" })
AdvancedGroup:AddToggle("HDTEnable", { Text = "启用 HDT 拖拽", Default = false, Callback = function(v) Config.HDT.Enabled = v end })
AdvancedGroup:AddSlider("HDTDuration", { Text = "拖拽时长", Default = 1.0, Min = 0.1, Max = 3.0, Rounding = 1, Callback = function(v) Config.HDT.Duration = v end })
AdvancedGroup:AddSlider("HDTRange", { Text = "触发半径", Default = 15, Min = 5, Max = 30, Rounding = 0, Callback = function(v) Config.HDT.Range = v end })
AdvancedGroup:AddToggle("VisionEnable", { Text = "视野锥检测", Default = true, Callback = function(v) Config.Vision.Enabled = v end })
AdvancedGroup:AddSlider("VisionRange", { Text = "贴脸判定距离", Default = 13.5, Min = 1, Max = 20, Rounding = 1, Callback = function(v) Config.Vision.Range = v end })
AdvancedGroup:AddSlider("VisionAngle", { Text = "视野角度", Default = 85, Min = 10, Max = 180, Rounding = 0, Callback = function(v) Config.Vision.Angle = v end })

local BackstabGroup = Tabs.Backstab:AddGroupbox({ Side = "Left", Name = "🗡️ 两次背刺" })
BackstabGroup:AddToggle("TwoTimeBackstab", { Text = "启用自动背刺", Callback = function(v) Config.Backstab.Enabled = v end })
BackstabGroup:AddSlider("BackDist", { Text = "触发距离", Default = 8, Min = 2, Max = 20, Rounding = 1, Callback = function(v) Config.Backstab.Dist = v end })

local AimbotGroup = Tabs.Aimbot:AddGroupbox({ Side = "Left", Name = "🎯 角色自瞄" })
local chanceAimbotEnabled = false
AimbotGroup:AddToggle("ChanceAimbot", { Text = "机会自瞄", Callback = function(v) chanceAimbotEnabled = v end })
AimbotGroup:AddSlider("AimDist", { Text = "距离", Default = 100, Min = 20, Max = 300, Rounding = 0, Callback = function(v) Config.Aimbot.Dist = v end })

local UtilGroup = Tabs.Utility:AddGroupbox({ Side = "Left", Name = "🔧 实用" })
UtilGroup:AddToggle("InfStamina", { Text = "无限体力", Callback = function(v) Config.Utility.Stamina = v end })
UtilGroup:AddToggle("AntiSlow", { Text = "无减速", Callback = function(v) Config.Utility.AntiSlow = v end })
UtilGroup:AddToggle("Noclip", { Text = "穿墙", Callback = function(v) Config.Utility.Noclip = v end })
local VisGroup = Tabs.Visual:AddGroupbox({ Side = "Left", Name = "👁️ 视觉" })
VisGroup:AddToggle("Fullbright", { Text = "全亮", Callback = function(v) Config.Visual.Fullbright = v end })
VisGroup:AddToggle("NoFog", { Text = "去雾", Callback = function(v) Config.Visual.NoFog = v end })

-- 7. 制作者页面
local CreditsGroup = Tabs.Credits:AddGroupbox({ Side = "Left", Name = "👥 制作者" })
CreditsGroup:AddLabel("制作者：坤坤")
CreditsGroup:AddLabel("制作者：Gemini")
CreditsGroup:AddLabel("缝合：Gemini")
CreditsGroup:AddLabel("特别感谢：所有贡献者")
CreditsGroup:AddDivider()
CreditsGroup:AddButton("复制官方 QQ 群：1131863921", function()
    if setclipboard then setclipboard("1131863921"); Library:Notify({Title="复制成功", Description="QQ 群号已复制", Time=3}) end
end)

Library:Notify({Title = "QE V1", Description = "第一部分已加载 | 请继续运行第二部分", Time = 5})
-- ====================================================
-- QE V1 (Part 2/2) - 悬浮按钮、出拳自瞄、HDT 拖拽、主循环
-- ====================================================

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualInputManager")
local c3rgb = Color3.fromRGB
local c3n = Color3.new

-- HDT 拖拽逻辑
local hdtActive = false
local hdtTarget = nil
local hdtEndTime = 0

local function StartHDT(killer)
    if not Config.HDT.Enabled or hdtActive then return end
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local kRoot = killer and killer:FindFirstChild("HumanoidRootPart")
    if not root or not kRoot or not hum then return end
    
    hdtActive = true
    hdtTarget = killer
    hdtEndTime = tick() + Config.HDT.Duration
    
    hum.WalkSpeed = 0
    hum.AutoRotate = false
end

local function StopHDT()
    if not hdtActive then return end
    hdtActive = false
    hdtTarget = nil
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 16
        hum.AutoRotate = true
    end
end

-- 出拳自瞄逻辑
local punchAimbotActive = false
local punchTarget = nil
local punchLastHit = 0
local punchConnection = nil

local function IsPunchAnimation(id)
    return id == "89448354637442" or id == "128647082364719" or id == "111415926592375"
end

local function SetupPunchAimbot(char)
    if punchConnection then punchConnection:Disconnect() punchConnection = nil end
    if not Config.Aimbot.Punch then return end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    
    punchConnection = animator.AnimationPlayed:Connect(function(track)
        if not Config.Aimbot.Punch then return end
        local id = track.Animation and track.Animation.AnimationId:match("%d+")
        if not id or not IsPunchAnimation(id) then return end
        
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        
        local kf = WS:FindFirstChild("Players") and WS.Players:FindFirstChild("Killers")
        if not kf then return end
        
        local nearest, minDist = nil, Config.Aimbot.Dist
        for _, k in ipairs(kf:GetChildren()) do
            local hrp = k:FindFirstChild("HumanoidRootPart")
            if hrp then
                local d = (hrp.Position - root.Position).Magnitude
                if d < minDist then nearest = hrp; minDist = d end
            end
        end
        
        if nearest then
            punchTarget = nearest
            punchAimbotActive = true
            punchLastHit = tick()
            
            task.spawn(function()
                while punchAimbotActive and tick() - punchLastHit < 0.5 do
                    task.wait(0.05)
                end
                punchAimbotActive = false
                punchTarget = nil
            end)
        end
    end)
end

-- 主循环
local boxUpdateCounter = 0
local boxUpdateInterval = 2

RunService.Heartbeat:Connect(function(dt)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not root then return end

    if hdtActive and hdtTarget then
        local kRoot = hdtTarget:FindFirstChild("HumanoidRootPart")
        if kRoot and tick() < hdtEndTime then
            local targetPos = kRoot.Position + (kRoot.AssemblyLinearVelocity * Config.HDT.Predict)
            local delta = targetPos - root.Position
            root.AssemblyLinearVelocity = delta.Unit * math.min(Config.HDT.Speed, delta.Magnitude * 12)
            root.CFrame = CFrame.lookAt(root.Position, Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
        else
            StopHDT()
        end
    end

    boxUpdateCounter = boxUpdateCounter + 1
    for killer, data in pairs(BoxPool) do
        if tick() > data.expire or not killer.Parent or not data.box.Parent then
            if data.folder then data.folder:Destroy() end
            BoxPool[killer] = nil
        else
            if boxUpdateCounter >= boxUpdateInterval then
                local kRoot = killer:FindFirstChild("HumanoidRootPart")
                if kRoot then
                    local forward = kRoot.CFrame.LookVector
                    local pos = kRoot.Position + forward * Config.Block.BoxOffset
                    data.box.Size = GetBoxSize()
                    data.box.CFrame = CFrame.lookAt(pos, pos + forward * 100)
                end
            end
        end
    end
    if boxUpdateCounter >= boxUpdateInterval then boxUpdateCounter = 0 end

    if Config.Block.Enabled then
        for killer, data in pairs(BoxPool) do
            local kRoot = killer:FindFirstChild("HumanoidRootPart")
            if kRoot and CanBlock(root, kRoot) then
                if Config.HDT.Enabled then StartHDT(killer) end
                task.delay(Config.Block.Delay, function() FireBlock() end)
            end
        end
    end

    backstabBeam.Enabled = false
    if Config.Backstab.Enabled and isLocalPlayerTwoTime() and tick() - Backstab.LastTime >= 1 then
        local kf = WS:FindFirstChild("Players") and WS.Players:FindFirstChild("Killers")
        if kf then
            local nearest, minDist = nil, math.huge
            for _, k in ipairs(kf:GetChildren()) do
                local kRoot = k:FindFirstChild("HumanoidRootPart")
                if kRoot then
                    local dist = (kRoot.Position - root.Position).Magnitude
                    if dist < nearest then nearest = k; minDist = dist end
                    local dot = kRoot.CFrame.LookVector:Dot((root.Position - kRoot.Position).Unit)
                    local isBehind = dot < -0.2
                    local inDistance = dist <= Config.Backstab.Dist
                    if k == nearest then
                        beamPart1.Position = root.Position
                        beamPart2.Position = kRoot.Position
                        backstabBeam.Enabled = true
                        backstabBeam.Color = (inDistance and isBehind) and ColorSequence.new(c3rgb(0,255,0)) or ColorSequence.new(c3rgb(255,0,0))
                    end
                    if inDistance and isBehind and tick() - Backstab.LastTime >= 1 then
                        pcall(function() VirtualUser:SendKeyEvent(true, Enum.KeyCode.LeftControl, false, game) end)
                        task.wait(0.1)
                        pcall(function() VirtualUser:SendKeyEvent(true, Config.Backstab.Key, false, game); task.wait(0.05); VirtualUser:SendKeyEvent(false, Config.Backstab.Key, false, game) end)
                        pcall(function() VirtualUser:SendKeyEvent(false, Enum.KeyCode.LeftControl, false, game) end)
                        Backstab.LastTime = tick(); break
                    end
                end
            end
        end
    end

    if chanceAimbotEnabled and char.Name == "Chance" then
        local kf = WS:FindFirstChild("Players") and WS.Players:FindFirstChild("Killers")
        if kf then
            local nearest, minDist = nil, Config.Aimbot.Dist
            for _, k in ipairs(kf:GetChildren()) do
                local hrp = k:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < minDist then nearest = hrp; minDist = d end
                end
            end
            if nearest then root.CFrame = CFrame.lookAt(root.Position, Vector3.new(nearest.Position.X, root.Position.Y, nearest.Position.Z)) end
        end
    end

    if punchAimbotActive and punchTarget and punchTarget.Parent then
        root.CFrame = CFrame.lookAt(root.Position, Vector3.new(punchTarget.Position.X, root.Position.Y, punchTarget.Position.Z))
        punchLastHit = tick()
    end

    if Config.Utility.Stamina then
        pcall(function()
            local systems = RS:FindFirstChild("Systems")
            local sprinting = systems and systems:FindFirstChild("Character") and systems.Character:FindFirstChild("Game") and systems.Character.Game:FindFirstChild("Sprinting")
            if sprinting then local m = require(sprinting); m.Stamina = m.MaxStamina; m.StaminaLoss = 0 end
        end)
    end
    if Config.Utility.AntiSlow then
        local sm = char:FindFirstChild("SpeedMultipliers")
        if sm then for _, v in ipairs(sm:GetChildren()) do if v:IsA("NumberValue") and v.Value < 1 then v.Value = 1 end end end
    end
    if Config.Utility.Noclip then for _, v in ipairs(char:GetChildren()) do if v:IsA("BasePart") then v.CanCollide = false end end end

    if Config.Visual.Fullbright then Lighting.Ambient = c3rgb(255,255,255); Lighting.OutdoorAmbient = c3rgb(255,255,255); Lighting.GlobalShadows = false end
    if Config.Visual.NoFog then Lighting.FogEnd = math.huge; Lighting.FogStart = 0 end
end)

-- 出拳自瞄开关
local AimbotGroup = Tabs.Aimbot:AddGroupbox({ Side = "Right", Name = "🥊 出拳自瞄" })
AimbotGroup:AddToggle("PunchAimbot", { Text = "启用出拳自瞄", Callback = function(v) 
    Config.Aimbot.Punch = v 
    if v then SetupPunchAimbot(LP.Character) end
end })
AimbotGroup:AddLabel("按下出拳键后自动锁定最近的杀手，打中后自动停止。")

LP.CharacterAdded:Connect(function(c)
    task.wait(1)
    SetupPunchAimbot(c)
end)
if LP.Character then SetupPunchAimbot(LP.Character) end

-- ====================================================
-- 悬浮按钮
-- ====================================================
local floatGui = Instance.new("ScreenGui")
floatGui.Name = "QE_FloatGui"
floatGui.ResetOnSpawn = false
floatGui.Parent = game:GetService("CoreGui")

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 100, 0, 40)
floatBtn.Position = UDim2.new(0, 20, 0, 20)
floatBtn.BackgroundColor3 = c3rgb(200, 50, 50)
floatBtn.TextColor3 = c3n(1,1,1)
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 14
floatBtn.Text = "自动格挡: 关"
floatBtn.Parent = floatGui
floatBtn.Active = true
floatBtn.Draggable = true

local floatCorner = Instance.new("UICorner", floatBtn)
floatCorner.CornerRadius = UDim.new(0, 8)

floatBtn.MouseButton1Click:Connect(function()
    Config.Block.Enabled = not Config.Block.Enabled
    if Config.Block.Enabled then
        floatBtn.BackgroundColor3 = c3rgb(50, 200, 50)
        floatBtn.Text = "自动格挡: 开"
    else
        floatBtn.BackgroundColor3 = c3rgb(200, 50, 50)
        floatBtn.Text = "自动格挡: 关"
    end
end)

-- 同步 UI 和悬浮按钮的开关状态
local blockToggle = Window:GetToggle("AutoBlock")
if blockToggle then
    blockToggle:OnChanged(function()
        Config.Block.Enabled = blockToggle.Value
        if blockToggle.Value then
            floatBtn.BackgroundColor3 = c3rgb(50, 200, 50)
            floatBtn.Text = "自动格挡: 开"
        else
            floatBtn.BackgroundColor3 = c3rgb(200, 50, 50)
            floatBtn.Text = "自动格挡: 关"
        end
    end)
end

Library:Notify({Title = "QE V1", Description = "全功能版已加载", Time = 5})
