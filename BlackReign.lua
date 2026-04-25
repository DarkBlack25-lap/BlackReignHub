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
    return (player.Character or player.CharacterAdded:Wait()):WaitForChild("Humanoid")
end

local function getHRP()
    return (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
end

-- GUI
local sg = Instance.new("ScreenGui", pg)
sg.Name = "BlackReignHub"

local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0,400,0,300)
main.Position = UDim2.new(0.5,-200,0.5,-150)
main.BackgroundColor3 = Color3.fromRGB(20,20,25)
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

toggle.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

-- TABS
local side = Instance.new("Frame", main)
side.Size = UDim2.new(0,100,1,0)
side.BackgroundColor3 = Color3.fromRGB(25,25,30)

local content = Instance.new("Frame", main)
content.Size = UDim2.new(1,-100,1,0)
content.Position = UDim2.new(0,100,0,0)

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
    for _,p in pairs(pages) do
        p.Visible = false
    end
    if pages[name] then
        pages[name].Visible = true
    end
end

local function createTab(name)
    local b = Instance.new("TextButton", side)
    b.Size = UDim2.new(1,0,0,40)
    b.Text = name
    b.BackgroundColor3 = Color3.fromRGB(35,35,40)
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
    b.BackgroundColor3 = Color3.fromRGB(40,40,45)
    b.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(cb)
end

local function createToggle(parent,text,cb)
    local state = false
    createButton(parent,text.." OFF",function(btn)
        state = not state
        btn.Text = text.." "..(state and "ON" or "OFF")
        cb(state)
    end)
end

-- PAGES
local playerPage = createPage("Player")
local cameraPage = createPage("Camera")

createTab("Player")
createTab("Camera")

switchPage("Player")

-- SPEED INPUT
local speedBox = Instance.new("TextBox", playerPage)
speedBox.Size = UDim2.new(1,-10,0,30)
speedBox.PlaceholderText = "Velocidade Player"
speedBox.BackgroundColor3 = Color3.fromRGB(35,35,40)
speedBox.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", speedBox)

speedBox.FocusLost:Connect(function()
    local n = tonumber(speedBox.Text)
    if n then getHumanoid().WalkSpeed = n end
end)

-- FLY
local flying = false
local flySpeed = 60

local flyBox = Instance.new("TextBox", playerPage)
flyBox.Size = UDim2.new(1,-10,0,30)
flyBox.PlaceholderText = "Velocidade Fly"
flyBox.BackgroundColor3 = Color3.fromRGB(35,35,40)
flyBox.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", flyBox)

flyBox.FocusLost:Connect(function()
    local n = tonumber(flyBox.Text)
    if n then flySpeed = n end
end)

createButton(playerPage,"Fly ON/OFF",function()
    flying = not flying
end)

local control = {f=0,b=0,l=0,r=0,u=0,d=0}

UIS.InputBegan:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.W then control.f = 1 end
    if i.KeyCode == Enum.KeyCode.S then control.b = 1 end
    if i.KeyCode == Enum.KeyCode.A then control.l = 1 end
    if i.KeyCode == Enum.KeyCode.D then control.r = 1 end
    if i.KeyCode == Enum.KeyCode.Space then control.u = 1 end
    if i.KeyCode == Enum.KeyCode.LeftControl then control.d = 1 end
end)

UIS.InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.W then control.f = 0 end
    if i.KeyCode == Enum.KeyCode.S then control.b = 0 end
    if i.KeyCode == Enum.KeyCode.A then control.l = 0 end
    if i.KeyCode == Enum.KeyCode.D then control.r = 0 end
    if i.KeyCode == Enum.KeyCode.Space then control.u = 0 end
    if i.KeyCode == Enum.KeyCode.LeftControl then control.d = 0 end
end)

RS.RenderStepped:Connect(function()
    if flying then
        local hrp = getHRP()
        local cam = workspace.CurrentCamera

        local move = cam.CFrame.LookVector * (control.f - control.b)
            + cam.CFrame.RightVector * (control.r - control.l)
            + Vector3.new(0, control.u - control.d, 0)

        hrp.Velocity = move * flySpeed
    end
end)

-- CAMERA SYSTEM
local selected = nil

local openList = false

local list = Instance.new("Frame", cameraPage)
list.Size = UDim2.new(1,-10,0,120)
list.Visible = false
list.BackgroundColor3 = Color3.fromRGB(30,30,35)
Instance.new("UICorner", list)

Instance.new("UIListLayout", list)

createButton(cameraPage,"Abrir/Fechar Lista",function()
    openList = not openList
    list.Visible = openList
end)

local function refresh()
    for _,v in pairs(list:GetChildren()) do
        if v:IsA("TextButton") then v:Destroy() end
    end

    for _,plr in pairs(Players:GetPlayers()) do
        if plr ~= player then
            local b = Instance.new("TextButton", list)
            b.Size = UDim2.new(1,0,0,30)
            b.Text = plr.Name
            b.BackgroundColor3 = Color3.fromRGB(40,40,45)
            b.TextColor3 = Color3.new(1,1,1)
            Instance.new("UICorner", b)

            b.MouseButton1Click:Connect(function()
                selected = plr
            end)
        end
    end
end

createButton(cameraPage,"Atualizar Lista",refresh)

createButton(cameraPage,"Spectate",function()
    if selected and selected.Character then
        workspace.CurrentCamera.CameraSubject =
            selected.Character:FindFirstChild("Humanoid")
    end
end)

createButton(cameraPage,"Voltar Camera",function()
    workspace.CurrentCamera.CameraSubject =
        getHumanoid()
end)

createButton(cameraPage,"Teleport",function()
    if selected and selected.Character then
        getHRP().CFrame =
            selected.Character.HumanoidRootPart.CFrame + Vector3.new(3,0,0)
    end
end)
