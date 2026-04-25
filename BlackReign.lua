local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

if pg:FindFirstChild("BlackReignHub") then
    pg.BlackReignHub:Destroy()
end

local function getHumanoid()
    local char = player.Character or player.CharacterAdded:Wait()
    return char:WaitForChild("Humanoid")
end

local function getHRP()
    local char = player.Character or player.CharacterAdded:Wait()
    return char:WaitForChild("HumanoidRootPart")
end

-- GUI
local sg = Instance.new("ScreenGui", pg)
sg.Name = "BlackReignHub"

local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0,420,0,280)
main.Position = UDim2.new(0.5,-210,0.5,-140)
main.BackgroundColor3 = Color3.fromRGB(18,18,22)
main.Visible = true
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

-- TOGGLE BUTTON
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
        TweenService:Create(main,TweenInfo.new(0.3),{Size = UDim2.new(0,420,0,280)}):Play()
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
content.BackgroundTransparency = 1

local pages = {}

local function createPage(name)
    local p = Instance.new("Frame", content)
    p.Size = UDim2.new(1,0,1,0)
    p.Visible = false
    p.BackgroundTransparency = 1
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
    return b
end

local function createToggle(parent,text,cb)
    local state = false
    local b = createButton(parent,text.." OFF",function()
        state = not state
        b.Text = text.." "..(state and "ON" or "OFF")
        cb(state)
    end)
end

local function createSlider(parent,label,min,max,default,cb)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1,-10,0,50)
    frame.BackgroundTransparency = 1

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
local worldPage = createPage("World")
local cameraPage = createPage("Camera")

createTab("Player")
createTab("World")
createTab("Camera")

switchPage("Player")

-- PLAYER
createSlider(playerPage,"Speed",1,200,16,function(v)
    getHumanoid().WalkSpeed = v
end)

createSlider(playerPage,"Jump",20,200,50,function(v)
    getHumanoid().JumpPower = v
end)

local infJump = false
UIS.JumpRequest:Connect(function()
    if infJump then
        getHumanoid():ChangeState("Jumping")
    end
end)

createToggle(playerPage,"Infinite Jump",function(v)
    infJump = v
end)

local noclip = false
RS.Stepped:Connect(function()
    if noclip and player.Character then
        for _,v in pairs(player.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end
end)

createToggle(playerPage,"Noclip",function(v)
    noclip = v
end)

-- FLY
local flying = false
local flySpeed = 60
local bv

createSlider(playerPage,"Fly Speed",10,200,60,function(v)
    flySpeed = v
end)

createToggle(playerPage,"Fly",function(v)
    flying = v
    local hrp = getHRP()

    if v then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e5,1e5,1e5)
        bv.Parent = hrp
    else
        if bv then bv:Destroy() end
    end
end)

RS.RenderStepped:Connect(function()
    if flying and bv then
        bv.Velocity = workspace.CurrentCamera.CFrame.LookVector * flySpeed
    end
end)

-- WORLD
createSlider(worldPage,"Gravity",20,196,196,function(v)
    workspace.Gravity = v
end)

-- CAMERA
local selected = nil

local search = Instance.new("TextBox", cameraPage)
search.Size = UDim2.new(1,-10,0,30)
search.PlaceholderText = "Buscar player..."
search.BackgroundColor3 = Color3.fromRGB(35,35,40)
search.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", search)

local list = Instance.new("Frame", cameraPage)
list.Size = UDim2.new(1,-10,0,120)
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

createButton(cameraPage,"Atualizar Lista",refresh)

createButton(cameraPage,"Spectate",function()
    if selected and selected.Character then
        workspace.CurrentCamera.CameraSubject = selected.Character:FindFirstChild("Humanoid")
    end
end)

createButton(cameraPage,"Voltar Camera",function()
    workspace.CurrentCamera.CameraSubject = player.Character:FindFirstChild("Humanoid")
end)

createButton(cameraPage,"Teleport",function()
    if selected and selected.Character then
        getHRP().CFrame = selected.Character.HumanoidRootPart.CFrame + Vector3.new(3,0,0)
    end
end)
