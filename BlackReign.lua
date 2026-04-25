-- BLACK_REIGN ULTRA

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

if pg:FindFirstChild("BlackReignHub") then
    pg.BlackReignHub:Destroy()
end

-- CONFIG SAVE
local config = {
    speed = 16,
    flySpeed = 60,
    jump = 50
}

local function save()
    if writefile then
        writefile("blackreign.txt", game:GetService("HttpService"):JSONEncode(config))
    end
end

local function load()
    if readfile and isfile and isfile("blackreign.txt") then
        config = game:GetService("HttpService"):JSONDecode(readfile("blackreign.txt"))
    end
end

pcall(load)

-- FUNCTIONS
local function getHumanoid()
    return (player.Character or player.CharacterAdded:Wait()):WaitForChild("Humanoid")
end

local function getHRP()
    return (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
end

-- GUI
local sg = Instance.new("ScreenGui", pg)
sg.Name = "BlackReignHub"

local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0,420,0,300)
main.Position = UDim2.new(0.5,-210,0.5,-150)
main.BackgroundColor3 = Color3.fromRGB(18,18,22)
main.Active = true
main.Draggable = true
Instance.new("UICorner", main)

-- RGB
local stroke = Instance.new("UIStroke", main)
stroke.Thickness = 2
task.spawn(function()
    while true do
        for i=0,1,0.01 do
            stroke.Color = Color3.fromHSV(i,1,1)
            task.wait()
        end
    end
end)

-- TOGGLE
local toggle = Instance.new("TextButton", sg)
toggle.Size = UDim2.new(0,50,0,50)
toggle.Position = UDim2.new(0,20,0.5,0)
toggle.Text = "⚡"
toggle.BackgroundColor3 = Color3.fromRGB(30,30,30)
toggle.TextColor3 = Color3.new(1,1,1)
toggle.Active = true
toggle.Draggable = true
Instance.new("UICorner", toggle)

local open = true

toggle.MouseButton1Click:Connect(function()
    open = not open
    if open then
        main.Visible = true
        main.Size = UDim2.new(0,0,0,0)
        TweenService:Create(main,TweenInfo.new(0.3),{Size = UDim2.new(0,420,0,300)}):Play()
    else
        local t = TweenService:Create(main,TweenInfo.new(0.3),{Size = UDim2.new(0,0,0,0)})
        t:Play()
        t.Completed:Wait()
        main.Visible = false
    end
end)

-- TABS
local side = Instance.new("Frame", main)
side.Size = UDim2.new(0,110,1,0)
side.BackgroundColor3 = Color3.fromRGB(22,22,26)

local content = Instance.new("Frame", main)
content.Size = UDim2.new(1,-110,1,0)
content.Position = UDim2.new(0,110,0,0)

local pages = {}

local function createPage(name)
    local p = Instance.new("Frame", content)
    p.Size = UDim2.new(1,0,1,0)
    p.Visible = false
    Instance.new("UIListLayout", p).Padding = UDim.new(0,5)
    pages[name] = p
    return p
end

local function switchPage(name)
    for _,p in pairs(pages) do p.Visible = false end
    pages[name].Visible = true
end

local function createTab(name)
    local b = Instance.new("TextButton", side)
    b.Size = UDim2.new(1,0,0,40)
    b.Text = name
    b.BackgroundColor3 = Color3.fromRGB(30,30,35)
    b.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(function()
        switchPage(name)
    end)
end

local function createButton(parent,text,cb)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(1,-10,0,35)
    b.Text = text
    b.BackgroundColor3 = Color3.fromRGB(35,35,40)
    b.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(cb)
end

local function createToggle(parent,text,cb)
    local state = false
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(1,-10,0,35)
    b.Text = text.." OFF"
    b.BackgroundColor3 = Color3.fromRGB(35,35,40)
    b.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", b)

    b.MouseButton1Click:Connect(function()
        state = not state
        b.Text = text.." "..(state and "ON" or "OFF")
        cb(state)
    end)
end

local function createSlider(parent,label,min,max,default,cb)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1,-10,0,50)

    local txt = Instance.new("TextLabel", frame)
    txt.Size = UDim2.new(1,0,0,20)
    txt.Text = label..": "..default
    txt.TextColor3 = Color3.new(1,1,1)
    txt.BackgroundTransparency = 1

    local bar = Instance.new("Frame", frame)
    bar.Size = UDim2.new(1,0,0,15)
    bar.Position = UDim2.new(0,0,0,25)
    bar.BackgroundColor3 = Color3.fromRGB(40,40,45)
    Instance.new("UICorner", bar)

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
    fill.BackgroundColor3 = Color3.fromRGB(46,204,113)
    Instance.new("UICorner", fill)

    local dragging = false

    bar.InputBegan:Connect(function(i)
        if i.UserInputType.Name:find("Mouse") then dragging = true end
    end)

    UIS.InputEnded:Connect(function() dragging = false end)

    UIS.InputChanged:Connect(function(i)
        if dragging then
            local pos = math.clamp((i.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
            fill.Size = UDim2.new(pos,0,1,0)
            local val = math.floor(min+(max-min)*pos)
            txt.Text = label..": "..val
            cb(val)
        end
    end)
end

-- PAGES
local playerPage = createPage("Player")
local cameraPage = createPage("Camera")

createTab("Player")
createTab("Camera")

switchPage("Player")

-- PLAYER SYSTEMS
createSlider(playerPage,"Speed",1,200,config.speed,function(v)
    config.speed = v
    getHumanoid().WalkSpeed = v
    save()
end)

createSlider(playerPage,"Fly Speed",10,200,config.flySpeed,function(v)
    config.flySpeed = v
    save()
end)

local flying = false

createToggle(playerPage,"Fly",function(v)
    flying = v
end)

RS.RenderStepped:Connect(function()
    if flying then
        local hrp = getHRP()
        hrp.Velocity = workspace.CurrentCamera.CFrame.LookVector * config.flySpeed
    end
end)

-- FOLLOW PLAYER
local selected = nil
local follow = false
local orbit = false

-- CAMERA PAGE
local search = Instance.new("TextBox", cameraPage)
search.Size = UDim2.new(1,-10,0,30)
search.PlaceholderText = "Buscar player..."
search.BackgroundColor3 = Color3.fromRGB(35,35,40)
search.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", search)

local list = Instance.new("Frame", cameraPage)
list.Size = UDim2.new(1,-10,0,150)
list.BackgroundColor3 = Color3.fromRGB(25,25,30)
Instance.new("UICorner", list)
Instance.new("UIListLayout", list)

local function refresh()
    for _,v in pairs(list:GetChildren()) do
        if v:IsA("TextButton") then v:Destroy() end
    end

    local txt = string.lower(search.Text)

    for _,plr in pairs(Players:GetPlayers()) do
        if plr ~= player then
            if txt == "" or string.find(string.lower(plr.Name), txt) then
                local b = Instance.new("TextButton", list)
                b.Size = UDim2.new(1,0,0,30)
                b.Text = plr.Name
                b.BackgroundColor3 = Color3.fromRGB(35,35,40)
                b.TextColor3 = Color3.new(1,1,1)
                Instance.new("UICorner", b)

                b.MouseButton1Click:Connect(function()
                    selected = plr
                end)
            end
        end
    end
end

search:GetPropertyChangedSignal("Text"):Connect(refresh)

createButton(cameraPage,"Atualizar",refresh)

createToggle(cameraPage,"Follow Player",function(v)
    follow = v
end)

createToggle(cameraPage,"Orbit Player",function(v)
    orbit = v
end)

RS.RenderStepped:Connect(function()
    if selected and selected.Character then
        local target = selected.Character:FindFirstChild("HumanoidRootPart")
        local me = getHRP()

        if target and me then
            if follow then
                me.CFrame = target.CFrame * CFrame.new(0,0,3)
            end

            if orbit then
                local t = tick()
                local r = 5
                me.CFrame = target.CFrame * CFrame.new(math.cos(t*3)*r,2,math.sin(t*3)*r)
            end
        end
    end
end)
