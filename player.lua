--// POTASSIUM ENVIRONMENT CHECK
local request = request or http_request or (http and http.request)
local writefile = writefile
local getcustomasset = getcustomasset or getsynasset

if not request or not writefile or not getcustomasset then
    return warn("Potassium environment check failed: Missing core UNC functions.")
end

--// CORE SERVICES
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

-- Clear previous instances
if CoreGui:FindFirstChild("PotassiumAudioUI") then
    CoreGui.PotassiumAudioUI:Destroy()
end

--// UI TREE GENERATION
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PotassiumAudioUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

-- Canvas Group handles flawless, simultaneous fading of all child UI elements
local CanvasGroup = Instance.new("CanvasGroup")
CanvasGroup.Name = "WindowCanvas"
CanvasGroup.Size = UDim2.new(0, 380, 0, 270)
CanvasGroup.Position = UDim2.new(0.5, -190, 0.4, -135)
CanvasGroup.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
CanvasGroup.BorderSizePixel = 0
CanvasGroup.GroupTransparency = 0
CanvasGroup.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = CanvasGroup

-- Windows-Style Top Window Bar (Exclusive Drag Region)
local TopDragBar = Instance.new("Frame")
TopDragBar.Name = "TopDragBar"
TopDragBar.Size = UDim2.new(1, 0, 0, 35)
TopDragBar.BackgroundColor3 = Color3.fromRGB(33, 150, 243) -- Highlighted Windows blue
TopDragBar.BorderSizePixel = 0
TopDragBar.Parent = CanvasGroup

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 8)
TopCorner.Parent = TopDragBar

-- Flat bottom layout patch to prevent rounded corners leaking into the player body
local TopBarFlatPatch = Instance.new("Frame")
TopBarFlatPatch.Size = UDim2.new(1, 0, 0, 10)
TopBarFlatPatch.Position = UDim2.new(0, 0, 1, -10)
TopBarFlatPatch.BackgroundColor3 = Color3.fromRGB(33, 150, 243)
TopBarFlatPatch.BorderSizePixel = 0
TopBarFlatPatch.Parent = TopDragBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -50, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Potassium Audio Player"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.Font = Enum.Font.SourceSansBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopDragBar

-- Minimize/Collapse UI Button
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 35, 0, 35)
MinimizeBtn.Position = UDim2.new(1, -35, 0, 0)
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Text = "—"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextSize = 14
MinimizeBtn.Font = Enum.Font.SourceSansBold
MinimizeBtn.Parent = TopDragBar

-- Container for content below top bar
local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, 0, 1, -35)
ContentFrame.Position = UDim2.new(0, 0, 0, 35)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = CanvasGroup

-- URL input box
local URLInput = Instance.new("TextBox")
URLInput.Size = UDim2.new(0, 340, 0, 35)
URLInput.Position = UDim2.new(0, 20, 0, 15)
URLInput.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
URLInput.TextColor3 = Color3.fromRGB(255, 255, 255)
URLInput.Text = "Enter instant MP3 URL here..."
URLInput.TextSize = 14
URLInput.Font = Enum.Font.SourceSans
URLInput.ClearTextOnFocus = true
URLInput.ClipsDescendants = true
URLInput.Parent = ContentFrame

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 6)
InputCorner.Parent = URLInput

-- Action Buttons
local PlayBtn = Instance.new("TextButton")
PlayBtn.Size = UDim2.new(0, 100, 0, 35)
PlayBtn.Position = UDim2.new(0, 20, 0, 65)
PlayBtn.BackgroundColor3 = Color3.fromRGB(46, 125, 50)
PlayBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PlayBtn.Text = "Play/Load"
PlayBtn.Font = Enum.Font.SourceSansBold
PlayBtn.TextSize = 14
PlayBtn.Parent = ContentFrame
Instance.new("UICorner", PlayBtn).CornerRadius = UDim.new(0, 6)

local PauseBtn = Instance.new("TextButton")
PauseBtn.Size = UDim2.new(0, 100, 0, 35)
PauseBtn.Position = UDim2.new(0, 140, 0, 65)
PauseBtn.BackgroundColor3 = Color3.fromRGB(198, 105, 0)
PauseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PauseBtn.Text = "Pause"
PauseBtn.Font = Enum.Font.SourceSansBold
PauseBtn.TextSize = 14
PauseBtn.Parent = ContentFrame
Instance.new("UICorner", PauseBtn).CornerRadius = UDim.new(0, 6)

local KillBtn = Instance.new("TextButton")
KillBtn.Size = UDim2.new(0, 100, 0, 35)
KillBtn.Position = UDim2.new(0, 260, 0, 65)
KillBtn.BackgroundColor3 = Color3.fromRGB(183, 28, 28)
KillBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
KillBtn.Text = "Kill Sound"
KillBtn.Font = Enum.Font.SourceSansBold
KillBtn.TextSize = 14
KillBtn.Parent = ContentFrame
Instance.new("UICorner", KillBtn).CornerRadius = UDim.new(0, 6)

-- --- SLIDERS ENGINE ---

-- 1. Music Player Scrub Track
local PlaybackSlider = Instance.new("TextButton")
PlaybackSlider.Name = "PlaybackSlider"
PlaybackSlider.Size = UDim2.new(0, 340, 0, 10)
PlaybackSlider.Position = UDim2.new(0, 20, 0, 120)
PlaybackSlider.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
PlaybackSlider.Text = ""
PlaybackSlider.AutoButtonColor = false
PlaybackSlider.Parent = ContentFrame
Instance.new("UICorner", PlaybackSlider).CornerRadius = UDim.new(0, 4)

local PlaybackFill = Instance.new("Frame")
PlaybackFill.Size = UDim2.new(0, 0, 1, 0)
PlaybackFill.BackgroundColor3 = Color3.fromRGB(33, 150, 243)
PlaybackFill.BorderSizePixel = 0
PlaybackFill.Parent = PlaybackSlider

-- 2. Volume Adjust Track
local VolLabel = Instance.new("TextLabel")
VolLabel.Size = UDim2.new(0, 60, 0, 20)
VolLabel.Position = UDim2.new(0, 20, 0, 145)
VolLabel.BackgroundTransparency = 1
VolLabel.Text = "Volume:"
VolLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
VolLabel.TextSize = 13
VolLabel.Font = Enum.Font.SourceSans
VolLabel.TextXAlignment = Enum.TextXAlignment.Left
VolLabel.Parent = ContentFrame

local VolumeSlider = Instance.new("TextButton")
VolumeSlider.Name = "VolumeSlider"
VolumeSlider.Size = UDim2.new(0, 265, 0, 10)
VolumeSlider.Position = UDim2.new(0, 95, 0, 150)
VolumeSlider.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
VolumeSlider.Text = ""
VolumeSlider.AutoButtonColor = false
VolumeSlider.Parent = ContentFrame
Instance.new("UICorner", VolumeSlider).CornerRadius = UDim.new(0, 4)

local VolumeFill = Instance.new("Frame")
VolumeFill.Size = UDim2.new(1, 0, 1, 0) -- Starts at 100% volume default
VolumeFill.BackgroundColor3 = Color3.fromRGB(76, 175, 80)
VolumeFill.BorderSizePixel = 0
VolumeFill.Parent = VolumeSlider

-- Display Outputs
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(0, 340, 0, 20)
StatusLabel.Position = UDim2.new(0, 20, 0, 175)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status: Idle | 0:00 / 0:00"
StatusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
StatusLabel.TextSize = 13
StatusLabel.Font = Enum.Font.SourceSans
StatusLabel.Parent = ContentFrame


--// EXECUTION SYSTEM CORE LOGIC
local currentSound = nil
local isDraggingTrack = false
local currentVolume = 1.0
local uiVisible = true
local uiCollapsed = false
local activeUrl = ""

local function formatTime(seconds)
    if not seconds or seconds ~= seconds then return "0:00" end
    return string.format("%d:%02d", math.floor(seconds / 60), math.floor(seconds % 60))
end

local function cleanupAudioInstance()
    if currentSound then
        currentSound:Stop()
        currentSound:Destroy()
        currentSound = nil
    end
end

-- Stream Pipeline
PlayBtn.MouseButton1Click:Connect(function()
    local inputUrl = URLInput.Text
    if inputUrl == "" or inputUrl:find("Enter instant") then
        StatusLabel.Text = "Status: Please input a valid URL first!"
        return
    end
    
    -- If same track was paused, resume it without re-downloading
    if currentSound and inputUrl == activeUrl and not currentSound.IsPlaying and currentSound.TimePosition > 0 then
        currentSound:Play()
        StatusLabel.Text = "Status: Resumed Track"
        return
    end

    cleanupAudioInstance()
    StatusLabel.Text = "Status: Downloading File..."
    activeUrl = inputUrl

    task.spawn(function()
        local success, response = pcall(function()
            return request({
                Url = inputUrl,
                Method = "GET",
                Headers = { ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" }
            })
        end)

        if not success or not response or not response.Success then
            StatusLabel.Text = "Status: HTTP Download Failed!"
            return
        end

        local bodyStart = response.Body:sub(1, 100):lower()
        if bodyStart:find("<!doctype html") or bodyStart:find("<html") then
            StatusLabel.Text = "Status: Failed. Domain returned a webpage!"
            return
        end

        -- PATCH: Generate a completely unique filename structure per download to force a getcustomasset cache bypass
        local randomizedFilename = string.format("potassium_%d.mp3", math.random(100000, 999999))
        writefile(randomizedFilename, response.Body)
        local localAsset = getcustomasset(randomizedFilename)

        currentSound = Instance.new("Sound")
        currentSound.Name = "Potassium_SoundPipe"
        currentSound.SoundId = localAsset
        currentSound.Volume = currentVolume 
        currentSound.Parent = SoundService
        
        if not currentSound.IsLoaded then currentSound.Loaded:Wait() end
        currentSound:Play()
    end)
end)

PauseBtn.MouseButton1Click:Connect(function()
    if currentSound and currentSound.IsPlaying then
        currentSound:Pause()
        StatusLabel.Text = "Status: Paused"
    end
end)

KillBtn.MouseButton1Click:Connect(function()
    cleanupAudioInstance()
    activeUrl = ""
    PlaybackFill.Size = UDim2.new(0, 0, 1, 0)
    StatusLabel.Text = "Status: Sound Instance Completely Killed"
end)

-- Dynamic Track Scrub Runtime Loop
task.spawn(function()
    while task.wait(0.1) do
        if currentSound and currentSound.IsLoaded and currentSound.TimeLength > 0 then
            local totalLength = currentSound.TimeLength
            local currentTime = currentSound.TimePosition
            
            if currentSound.IsPlaying then
                StatusLabel.Text = "Status: Playing | " .. formatTime(currentTime) .. " / " .. formatTime(totalLength)
            end
            if not isDraggingTrack then
                PlaybackFill.Size = UDim2.new(math.clamp(currentTime / totalLength, 0, 1), 0, 1, 0)
            end
        elseif not currentSound then
            StatusLabel.Text = "Status: Idle | 0:00 / 0:00"
        end
    end
end)


--// FIXED SLIDERS DRAG INTERACTION IMPLEMENTATION
local function setupSliderLogic(trackFrame, fillFrame, onUpdate)
    trackFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local function updateFill(inputObj)
                local sizeX = trackFrame.AbsoluteSize.X
                local posX = trackFrame.AbsolutePosition.X
                local ratio = math.clamp((inputObj.Position.X - posX) / sizeX, 0, 1)
                fillFrame.Size = UDim2.new(ratio, 0, 1, 0)
                onUpdate(ratio)
            end
            
            updateFill(input)
            local moveCon, endCon
            
            moveCon = UserInputService.InputChanged:Connect(function(moveInput)
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch then
                    updateFill(moveInput)
                end
            end)
            
            endCon = UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
                    moveCon:Disconnect()
                    endCon:Disconnect()
                end
            end)
        end
    end)
end

-- Initialize the Music Timeline scrubbing system
setupSliderLogic(PlaybackSlider, PlaybackFill, function(ratio)
    if currentSound and currentSound.IsLoaded and currentSound.TimeLength > 0 then
        isDraggingTrack = true
        currentSound.TimePosition = ratio * currentSound.TimeLength
        isDraggingTrack = false
    end
end)

-- Initialize the Linear Volume setting adjustments
setupSliderLogic(VolumeSlider, VolumeFill, function(ratio)
    currentVolume = ratio * 2 -- Maps length to maximum 2.0 (boosted) scale audio ceiling
    if currentSound then
        currentSound.Volume = currentVolume
    end
end)


--// ISOLATED WINDOW BAR DRAG CONTROLLER
local dragging, dragInput, dragStart, startPos
TopDragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = CanvasGroup.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

TopDragBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        CanvasGroup.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)


--// WINDOW STATE ACTIONS (COLLAPSE & TOGGLE HOTKEY)

-- Frame Minimize/Expand Action
MinimizeBtn.MouseButton1Click:Connect(function()
    uiCollapsed = not uiCollapsed
    local targetHeight = uiCollapsed and 35 or 270
    MinimizeBtn.Text = uiCollapsed and "+" or "—"
    TweenService:Create(CanvasGroup, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 380, 0, targetHeight)}):Play()
end)

-- Z-Key Panel Animation Toggle Connection
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.Z then
        uiVisible = not uiVisible
        local targetAlpha = uiVisible and 0 or 1
        
        if uiVisible then CanvasGroup.Visible = true end
        
        local fadeTween = TweenService:Create(CanvasGroup, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {GroupTransparency = targetAlpha})
        fadeTween.Completed:Connect(function()
            if not uiVisible then CanvasGroup.Visible = false end
        end)
        fadeTween:Play()
    end
end)

print("Audio UI Loaded Successfully! Use 'Z' key to hide/show panel.")
