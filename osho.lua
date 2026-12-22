--=============================================================
--  OSHO // BROOKHAVEN SPAM CORE  (HINDI ONLY)
--  Executor: Delta
--  Access gate: follow @TheOriginalOsho
--=============================================================

local Players           = game:GetService("Players")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local HttpService       = game:GetService("HttpService")
local TextChatService   = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui           = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
repeat task.wait() until LocalPlayer

--// re-execution guard
if _G.__VNH_STOP then pcall(_G.__VNH_STOP) end
if _G.__VNH_GUI  then pcall(function() _G.__VNH_GUI:Destroy() end) end

local TARGET_USER  = "TheOriginalOsho"
local PROFILE_URL  = "https://www.roblox.com/users/profile?username=" .. TARGET_USER
local CACHE_FILE   = "venice_bh_access.json"
local VERIFY_TTL   = 900

--//==================== THEME ====================
local C_BG     = Color3.fromRGB(5, 6, 12)
local C_PANEL  = Color3.fromRGB(9, 11, 20)
local C_TEXT   = Color3.fromRGB(230, 240, 255)
local C_DIM    = Color3.fromRGB(110, 130, 165)
local C_CYAN   = Color3.fromRGB(0, 235, 255)
local C_PINK   = Color3.fromRGB(255, 0, 150)
local C_PURPLE = Color3.fromRGB(150, 60, 255)
local C_RED    = Color3.fromRGB(255, 60, 90)
local C_GREEN  = Color3.fromRGB(0, 255, 160)

--//==================== HELPERS ====================
local function new(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" then inst[k] = v end
    end
    if parent then inst.Parent = parent end
    return inst
end

local tweens = {}
local function rgbStroke(stroke, speed)
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0,    Color3.fromRGB(255, 0, 140)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(120, 0, 255)),
        ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 220, 255)),
        ColorSequenceKeypoint.new(1,    Color3.fromRGB(255, 0, 140)),
    }
    grad.Parent = stroke
    local t = TweenService:Create(grad,
        TweenInfo.new(speed or 3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
        {Rotation = 360})
    t:Play()
    table.insert(tweens, t)
    return grad
end

local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging, dragInput, startPos, startFrame
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = input
            startPos = input.Position
            startFrame = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local d = input.Position - startPos
            frame.Position = UDim2.new(startFrame.X.Scale,
                startFrame.X.Offset + d.X,
                startFrame.Y.Scale,
                startFrame.Y.Offset + d.Y)
        end
    end)
end

local function makeCard(size, parent)
    local card = new("Frame", {
        Size = size,
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C_PANEL,
        BorderSizePixel = 0,
    }, parent)
    new("UICorner", {CornerRadius = UDim.new(0, 12)}, card)
    local stroke = new("UIStroke", {Color = C_CYAN, Thickness = 1.5, Transparency = 0.15}, card)
    rgbStroke(stroke, 2.4)
    new("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 16, 32)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 7, 14)),
        },
    }, card)
    return card
end

local function makeButton(text, size, pos, parent, colorA, colorB)
    local btn = new("TextButton", {
        Size = size,
        Position = pos,
        BackgroundColor3 = colorA,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, parent)
    new("UICorner", {CornerRadius = UDim.new(0, 7)}, btn)
    new("UIGradient", {
        Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, colorA),
            ColorSequenceKeypoint.new(1, colorB),
        },
    }, btn)
    local stroke = new("UIStroke", {Color = Color3.new(1,1,1), Thickness = 1, Transparency = 0.55}, btn)
    local lbl = new("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Color3.new(1, 1, 1),
    }, btn)
    btn.MouseEnter:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.15), {Transparency = 0}):Play()
        TweenService:Create(lbl, TweenInfo.new(0.15), {TextTransparency = 0.1}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.15), {Transparency = 0.55}):Play()
        TweenService:Create(lbl, TweenInfo.new(0.15), {TextTransparency = 0}):Play()
    end)
    return btn, lbl, stroke
end

--//==================== HTTP / FOLLOW CHECK ====================
local function httpJson(url)
    local ok, res = pcall(function() return game:HttpGet(url, true) end)
    if not ok or type(res) ~= "string" then return nil end
    local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
    if ok2 then return data end
    return nil
end

local function resolveUserId(username)
    local data = httpJson("https://users.roblox.com/v1/users/search?keyword="
        .. HttpService:UrlEncode(username) .. "&limit=10")
    if data and data.data then
        for _, u in ipairs(data.data) do
            if string.lower(u.name) == string.lower(username) then return u.id end
        end
    end
    local alt = httpJson("https://api.roblox.com/users/get-by-username?username="
        .. HttpService:UrlEncode(username))
    if alt and alt.Id then return alt.Id end
    return nil
end

local function scanList(url, myId, pages)
    local cursor = ""
    for _ = 1, pages do
        local u = url
        if cursor ~= "" then u = u .. "&cursor=" .. cursor end
        local d = httpJson(u)
        if not d or not d.data then return false, false end
        for _, p in ipairs(d.data) do
            if p.id == myId then return true, true end
        end
        cursor = d.nextPageCursor
        if not cursor or cursor == "" then return false, true end
    end
    return false, true
end

local function verifyFollow()
    local myId = LocalPlayer.UserId
    local targetId = resolveUserId(TARGET_USER)
    if not targetId then return nil end

    local ok1 = scanList("https://friends.roblox.com/v1/users/" .. myId
        .. "/followings?limit=100&sortOrder=Asc", targetId, 5)
    if ok1 then return true end

    local ok2 = scanList("https://friends.roblox.com/v1/users/" .. targetId
        .. "/followers?limit=100&sortOrder=Desc", myId, 3)
    if ok2 then return true end

    return false
end

local function readCache()
    local ok, raw = pcall(readfile, CACHE_FILE)
    if not ok or not raw then return nil end
    local ok2, d = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok2 then return nil end
    return d
end

local function writeCache(granted)
    pcall(writefile, CACHE_FILE, HttpService:JSONEncode({ok = granted, t = os.time()}))
end

--//==================== ROOT ====================
local parent = CoreGui
pcall(function() parent = gethui() end)
if not parent then parent = LocalPlayer:WaitForChild("PlayerGui") end

local gui = new("ScreenGui", {
    Name = "VeniceBH",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parent)
_G.__VNH_GUI = gui

local accessGranted = false
local spamming = false
local emojiOn = false
local interval = 1.5
local targetName = ""
local sent = 0

local function stopSpam()
    spamming = false
end
_G.__VNH_STOP = function() stopSpam() end

--//==================== INTRO ====================
local introHolder = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
    Visible = false,
}, gui)

local intro = makeCard(UDim2.fromOffset(400, 340), introHolder)

local topBar = new("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Color3.fromRGB(12, 14, 26),
    BorderSizePixel = 0,
}, intro)
new("UICorner", {CornerRadius = UDim.new(0, 12)}, topBar)
makeDraggable(intro, topBar)

new("TextLabel", {
    Size = UDim2.new(1, -20, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "// VENICE CORE",
    Font = Enum.Font.Code,
    TextSize = 13,
    TextColor3 = C_CYAN,
    TextXAlignment = Enum.TextXAlignment.Left,
}, topBar)

local closeBtn = new("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -32, 0, 3),
    BackgroundColor3 = C_RED,
    Text = "X",
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Color3.new(1,1,1),
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, intro)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, closeBtn)
closeBtn.MouseButton1Click:Connect(function() gui.Enabled = false end)

local lockIcon = new("TextLabel", {
    Size = UDim2.fromOffset(400, 40),
    Position = UDim2.fromOffset(0, 44),
    BackgroundTransparency = 1,
    Text = "ACCESS LOCKED",
    Font = Enum.Font.Code,
    TextSize = 22,
    TextColor3 = C_PINK,
}, intro)

new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 20),
    Position = UDim2.fromOffset(20, 88),
    BackgroundTransparency = 1,
    Text = "FOLLOW FOR PERMANENT ACCESS",
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextColor3 = C_TEXT,
}, intro)

local urlBox = new("TextBox", {
    Size = UDim2.new(1, -40, 0, 32),
    Position = UDim2.fromOffset(20, 116),
    BackgroundColor3 = Color3.fromRGB(14, 17, 30),
    Text = PROFILE_URL,
    Font = Enum.Font.Code,
    TextSize = 11,
    TextColor3 = C_CYAN,
    TextEditable = false,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, intro)
new("UICorner", {CornerRadius = UDim.new(0, 6)}, urlBox)
new("UIStroke", {Color = C_PURPLE, Thickness = 1, Transparency = 0.4}, urlBox)

local copyBtn = makeButton("COPY PROFILE LINK", UDim2.new(1, -40, 0, 32),
    UDim2.fromOffset(20, 156), intro, C_PURPLE, C_PINK)
copyBtn.MouseButton1Click:Connect(function()
    pcall(setclipboard, PROFILE_URL)
    copyBtn.Text = "COPIED - PASTE IN BROWSER"
    task.delay(1.6, function()
        if copyBtn.Parent then copyBtn.Text = "COPY PROFILE LINK" end
    end)
end)

local statusLbl = new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 18),
    Position = UDim2.fromOffset(20, 196),
    BackgroundTransparency = 1,
    Text = "follow @TheOriginalOsho then verify",
    Font = Enum.Font.Code,
    TextSize = 11,
    TextColor3 = C_DIM,
}, intro)

local verifyBtn = makeButton("VERIFY FOLLOW", UDim2.new(1, -40, 0, 38),
    UDim2.fromOffset(20, 224), intro, C_CYAN, C_GREEN)

local hint = new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 30),
    Position = UDim2.fromOffset(20, 272),
    BackgroundTransparency = 1,
    Text = "unfollow = access revoked automatically",
    Font = Enum.Font.Code,
    TextSize = 10,
    TextColor3 = C_DIM,
    TextWrapped = true,
}, intro)

--//==================== MAIN PANEL ====================
local main = makeCard(UDim2.fromOffset(400, 400), gui)
main.Visible = false

local mTop = new("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Color3.fromRGB(12, 14, 26),
    BorderSizePixel = 0,
}, main)
new("UICorner", {CornerRadius = UDim.new(0, 12)}, mTop)
makeDraggable(main, mTop)

new("TextLabel", {
    Size = UDim2.new(1, -20, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "// SPAM CORE  ::  @TheOriginalOsho",
    Font = Enum.Font.Code,
    TextSize = 12,
    TextColor3 = C_CYAN,
    TextXAlignment = Enum.TextXAlignment.Left,
}, mTop)

local mClose = new("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -32, 0, 3),
    BackgroundColor3 = C_RED,
    Text = "X",
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Color3.new(1,1,1),
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, main)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, mClose)
mClose.MouseButton1Click:Connect(function()
    stopSpam()
    gui.Enabled = false
end)

-- page 1 : module list
local page1 = new("Frame", {
    Size = UDim2.new(1, -32, 1, -50),
    Position = UDim2.fromOffset(16, 42),
    BackgroundTransparency = 1,
}, main)

new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 18),
    BackgroundTransparency = 1,
    Text = "MODULES",
    Font = Enum.Font.Code,
    TextSize = 12,
    TextColor3 = C_DIM,
    TextXAlignment = Enum.TextXAlignment.Left,
}, page1)

local hindiRow = new("TextButton", {
    Size = UDim2.new(1, 0, 0, 64),
    Position = UDim2.fromOffset(0, 26),
    BackgroundColor3 = Color3.fromRGB(14, 17, 32),
    Text = "",
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, page1)
new("UICorner", {CornerRadius = UDim.new(0, 8)}, hindiRow)
local hrStroke = new("UIStroke", {Color = C_PINK, Thickness = 1.4, Transparency = 0.2}, hindiRow)
rgbStroke(hrStroke, 2)

new("TextLabel", {
    Size = UDim2.new(1, -80, 0, 20),
    Position = UDim2.fromOffset(14, 12),
    BackgroundTransparency = 1,
    Text = "HINDI",
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = C_TEXT,
    TextXAlignment = Enum.TextXAlignment.Left,
}, hindiRow)

new("TextLabel", {
    Size = UDim2.new(1, -80, 0, 16),
    Position = UDim2.fromOffset(14, 34),
    BackgroundTransparency = 1,
    Text = "short-form gaali spam  //  filter safe",
    Font = Enum.Font.Code,
    TextSize = 10,
    TextColor3 = C_DIM,
    TextXAlignment = Enum.TextXAlignment.Left,
}, hindiRow)

new("TextLabel", {
    Size = UDim2.fromOffset(40, 64),
    Position = UDim2.new(1, -50, 0, 0),
    BackgroundTransparency = 1,
    Text = ">>",
    Font = Enum.Font.Code,
    TextSize = 18,
    TextColor3 = C_CYAN,
}, hindiRow)

-- page 2 : config
local page2 = new("Frame", {
    Size = UDim2.new(1, -32, 1, -50),
    Position = UDim2.fromOffset(16, 42),
    BackgroundTransparency = 1,
    Visible = false,
}, main)

local backBtn = new("TextButton", {
    Size = UDim2.fromOffset(52, 22),
    BackgroundColor3 = Color3.fromRGB(18, 21, 38),
    Text = "< BACK",
    Font = Enum.Font.Code,
    TextSize = 10,
    TextColor3 = C_CYAN,
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, page2)
new("UICorner", {CornerRadius = UDim.new(0, 5)}, backBtn)

new("TextLabel", {
    Size = UDim2.new(1, -60, 0, 22),
    Position = UDim2.fromOffset(60, 0),
    BackgroundTransparency = 1,
    Text = "HINDI CONFIG",
    Font = Enum.Font.Code,
    TextSize = 12,
    TextColor3 = C_PINK,
    TextXAlignment = Enum.TextXAlignment.Left,
}, page2)

new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 16),
    Position = UDim2.fromOffset(0, 32),
    BackgroundTransparency = 1,
    Text = "TARGET NAME",
    Font = Enum.Font.Code,
    TextSize = 10,
    TextColor3 = C_DIM,
    TextXAlignment = Enum.TextXAlignment.Left,
}, page2)

local nameBox = new("TextBox", {
    Size = UDim2.new(1, 0, 0, 34),
    Position = UDim2.fromOffset(0, 50),
    BackgroundColor3 = Color3.fromRGB(14, 17, 30),
    PlaceholderText = "type player name...",
    PlaceholderColor3 = Color3.fromRGB(80, 95, 120),
    Text = "",
    Font = Enum.Font.Gotham,
    TextSize = 13,
    TextColor3 = C_TEXT,
    BorderSizePixel = 0,
    ClearTextOnFocus = false,
}, page2)
new("UICorner", {CornerRadius = UDim.new(0, 6)}, nameBox)
local nameStroke = new("UIStroke", {Color = C_PURPLE, Thickness = 1, Transparency = 0.3}, nameBox)

-- emoji toggle
new("TextLabel", {
    Size = UDim2.new(1, -70, 0, 20),
    Position = UDim2.fromOffset(0, 96),
    BackgroundTransparency = 1,
    Text = "EMOJI",
    Font = Enum.Font.Code,
    TextSize = 11,
    TextColor3 = C_DIM,
    TextXAlignment = Enum.TextXAlignment.Left,
}, page2)

local toggle = new("TextButton", {
    Size = UDim2.fromOffset(44, 22),
    Position = UDim2.new(1, -44, 0, 95),
    BackgroundColor3 = Color3.fromRGB(30, 34, 54),
    Text = "",
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, page2)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)
local knob = new("Frame", {
    Size = UDim2.fromOffset(16, 16),
    Position = UDim2.fromOffset(3, 3),
    BackgroundColor3 = Color3.fromRGB(200, 210, 230),
    BorderSizePixel = 0,
}, toggle)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

toggle.MouseButton1Click:Connect(function()
    emojiOn = not emojiOn
    TweenService:Create(knob, TweenInfo.new(0.15), {
        Position = emojiOn and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = emojiOn and Color3.new(1,1,1) or Color3.fromRGB(200, 210, 230),
    }):Play()
    TweenService:Create(toggle, TweenInfo.new(0.15), {
        BackgroundColor3 = emojiOn and C_GREEN or Color3.fromRGB(30, 34, 54),
    }):Play()
end)

-- interval slider
new("TextLabel", {
    Size = UDim2.new(1, -70, 0, 20),
    Position = UDim2.fromOffset(0, 128),
    BackgroundTransparency = 1,
    Text = "DELAY",
    Font = Enum.Font.Code,
    TextSize = 11,
    TextColor3 = C_DIM,
    TextXAlignment = Enum.TextXAlignment.Left,
}, page2)

local delayLbl = new("TextLabel", {
    Size = UDim2.fromOffset(60, 20),
    Position = UDim2.new(1, -60, 0, 128),
    BackgroundTransparency = 1,
    Text = "1.5s",
    Font = Enum.Font.Code,
    TextSize = 11,
    TextColor3 = C_CYAN,
    TextXAlignment = Enum.TextXAlignment.Right,
}, page2)

local track = new("Frame", {
    Size = UDim2.new(1, 0, 0, 4),
    Position = UDim2.fromOffset(0, 158),
    BackgroundColor3 = Color3.fromRGB(30, 34, 54),
    BorderSizePixel = 0,
}, page2)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, track)

local fill = new("Frame", {
    Size = UDim2.fromScale(0.1667, 1),
    BackgroundColor3 = C_CYAN,
    BorderSizePixel = 0,
}, track)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

local sKnob = new("Frame", {
    Size = UDim2.fromOffset(12, 12),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.1667, 0, 0.5, 0),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
    ZIndex = 2,
}, track)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, sKnob)

local MIN_I, MAX_I = 1.0, 4.0
local function setInterval(alpha)
    alpha = math.clamp(alpha, 0, 1)
    interval = MIN_I + (MAX_I - MIN_I) * alpha
    fill.Size = UDim2.fromScale(alpha, 1)
    sKnob.Position = UDim2.new(alpha, 0, 0.5, 0)
    delayLbl.Text = string.format("%.1fs", interval)
end

local sliderDrag = false
track.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch then
        sliderDrag = true
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch then
        sliderDrag = false
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if sliderDrag and (i.UserInputType == Enum.UserInputType.MouseMovement
    or i.UserInputType == Enum.UserInputType.Touch) then
        local rel = (i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
        setInterval(rel)
    end
end)

-- spam data
local GAALI = {
    "mc", "bc", "bk1", "cud", "bsdk", "mkc", "lodu", "gndu",
    "hrmi", "rndi", "kmin4", "kut4", "chodu", "jhatu", "nalla", "gwar",
}
local TEMPLATES = {
    "oye {n} {g}", "{n} tu {g} hai", "sun {n} {g}",
    "{n} {g} kaha mar gaya", "chal {n} {g}", "{n} teri {g} aukaat",
    "{n} {g} idhar aa", "abe {n} {g}", "{n} bada {g} ban raha",
    "{n} {g} chill",
}
local EMOJIS = {"🔥","💀","😹","⚡","👺","🗿","😈","✨"}

local function buildMessage()
    local g = GAALI[math.random(#GAALI)]
    local t = TEMPLATES[math.random(#TEMPLATES)]
    local msg = string.gsub(t, "{n}", targetName)
    msg = string.gsub(msg, "{g}", g)
    if emojiOn then
        msg = msg .. " " .. EMOJIS[math.random(#EMOJIS)]
    end
    return msg
end

local useNewChat = TextChatService.ChatVersion == Enum.ChatVersion.TextChatService

local function sendChat(msg)
    if useNewChat then
        local ok = pcall(function()
            local channels = TextChatService:FindFirstChild("TextChannels")
            local ch = channels and channels:FindFirstChild("RBXGeneral")
            if ch then ch:SendAsync(msg) else error("no channel") end
        end)
        if ok then return end
    end
    pcall(function()
        local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if ev then ev.SayMessageRequest:FireServer(msg, "All") end
    end)
end

-- activate button
local activateBtn, activateLbl = makeButton("ACTIVATE", UDim2.new(1, 0, 0, 40),
    UDim2.fromOffset(0, 180), page2, C_PURPLE, C_PINK)
local activateGrad = activateBtn:FindFirstChild("UIGradient")

local statusLine = new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    Position = UDim2.fromOffset(0, 228),
    BackgroundTransparency = 1,
    Text = "idle",
    Font = Enum.Font.Code,
    TextSize = 11,
    TextColor3 = C_DIM,
    TextXAlignment = Enum.TextXAlignment.Left,
}, page2)

activateBtn.MouseButton1Click:Connect(function()
    if spamming then
        stopSpam()
        activateGrad.Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, C_PURPLE),
            ColorSequenceKeypoint.new(1, C_PINK),
        }
        activateLbl.Text = "ACTIVATE"
        statusLine.Text = "stopped  //  sent " .. sent
        statusLine.TextColor3 = C_DIM
        return
    end

    targetName = string.gsub(nameBox.Text, "^%s*(.-)%s*$", "%1")
    if targetName == "" then
        TweenService:Create(nameStroke, TweenInfo.new(0.1), {Color = C_RED, Thickness = 2}):Play()
        statusLine.Text = "enter a target name"
        statusLine.TextColor3 = C_RED
        task.delay(0.8, function()
            TweenService:Create(nameStroke, TweenInfo.new(0.2), {Color = C_PURPLE, Thickness = 1}):Play()
        end)
        return
    end

    spamming = true
    sent = 0
    activateGrad.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, C_RED),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 130, 60)),
    }
    activateLbl.Text = "STOP"
    statusLine.Text = "spamming " .. targetName .. " ..."
    statusLine.TextColor3 = C_GREEN

    task.spawn(function()
        while spamming and accessGranted and gui.Parent do
            sendChat(buildMessage())
            sent = sent + 1
            if spamming then
                statusLine.Text = "spamming " .. targetName .. "  //  " .. sent .. " sent"
            end
            task.wait(interval)
        end
    end)
end)

-- navigation
hindiRow.MouseButton1Click:Connect(function()
    page1.Visible = false
    page2.Visible = true
end)
backBtn.MouseButton1Click:Connect(function()
    page2.Visible = false
    page1.Visible = true
end)

--//==================== FLOW ====================
local function showIntro(reason)
    accessGranted = false
    stopSpam()
    main.Visible = false
    introHolder.Visible = true
    intro.Visible = true
    statusLbl.Text = reason or "follow @TheOriginalOsho then verify"
    statusLbl.TextColor3 = C_DIM
    verifyBtn.Text = "VERIFY FOLLOW"
    verifyBtn.Active = true
end

local function showMain()
    accessGranted = true
    writeCache(true)
    introHolder.Visible = false
    main.Visible = true
    page1.Visible = true
    page2.Visible = false
end

local verifying = false
local function doVerify(silent)
    if verifying then return end
    verifying = true
    if not silent then
        verifyBtn.Text = "CHECKING..."
        statusLbl.Text = "contacting roblox api..."
        statusLbl.TextColor3 = C_CYAN
    end

    local ok = verifyFollow()
    verifying = false

    if ok == true then
        writeCache(true)
        showMain()
    elseif ok == nil then
        local c = readCache()
        if c and c.ok then
            showMain()
        else
            showIntro("network error  //  retry")
            statusLbl.TextColor3 = C_RED
        end
    else
        writeCache(false)
        showIntro("not following  //  follow + verify")
        statusLbl.TextColor3 = C_RED
    end
end

verifyBtn.MouseButton1Click:Connect(function() doVerify(false) end)

-- boot
local cached = readCache()
if cached and cached.ok and (os.time() - (cached.t or 0) < VERIFY_TTL) then
    showMain()
    task.spawn(function() doVerify(true) end)
else
    showIntro()
    task.spawn(function() doVerify(true) end)
end

-- periodic re-verify (revokes on unfollow)
task.spawn(function()
    while gui.Parent do
        task.wait(180)
        if accessGranted then
            local ok = verifyFollow()
            if ok == false then
                showIntro("follow removed  //  access locked")
                statusLbl.TextColor3 = C_RED
            end
        end
    end
end)

gui.Destroying:Connect(function()
    stopSpam()
    for _, t in ipairs(tweens) do pcall(function() t:Cancel() end) end
end)
