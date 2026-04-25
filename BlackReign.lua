local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

-- limpar antigo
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
main.Size = UDim2.new(0,360,0,260)
main.Position = UDim2.new(0.5,-180,0.5,-130)
main.BackgroundColor3 = Color3.fromRGB(20,20,25)
main.Active, main.Draggable = true, true
Instance.new("UICorner", main)

-- abas
local top = Instance.new("Frame", main)
top.Size = UDim2.new(1,0,0,40)
top.BackgroundColor3 = Color3.fromRGB(30,30,35)

local hacksBtn = Instance.new("TextButton", top)
hacksBtn.Size = UDim2.new(0.5,0,1,0)
hacksBtn.Text = "Hacks"
hacksBtn.BackgroundColor3 = Color3.fromRGB(40,40,45)
hacksBtn.TextColor3 = Color3.new(1,1,1)

local camBtn = Instance.new("TextButton", top)
camBtn.Size = UDim2.new(0.5,0,1,0)
camBtn.Position = UDim2.new(0.5,0,0,0)
camBtn.Text = "Câmera"
camBtn.BackgroundColor3 = Color3.fromRGB(40,40,45)
camBtn.TextColor3 = Color3.new(1,1,1)

-- páginas
local hacksPage = Instance.new("Frame", main)
hacksPage.Size = UDim2.new(1,0,1,-40)
hacksPage.Position = UDim2.new(0,0,0,40)

local camPage = Instance.new("Frame", main)
camPage.Size = UDim2.new(1,0,1,-40)
camPage.Position = UDim2.new(0,0,0,40)
camPage.Visible = false

local function switch(page)
    hacksPage.Visible = false
    camPage.Visible = false
    page.Visible = true
end

hacksBtn.MouseButton1Click:Connect(function()
    switch(hacksPage)
end)

camBtn.MouseButton1Click:Connect(function()
    switch(camPage)
end)

-- ================= HACKS =================

local speedBox = Instance.new("TextBox", hacksPage)
speedBox.Size = UDim2.new(1,-20,0,30)
speedBox.Position = UDim2.new(0,10,0,10)
speedBox.PlaceholderText = "Velocidade (ex: 50)"
speedBox.BackgroundColor3 = Color3.fromRGB(35,35,40)
speedBox.TextColor3 = Color3.new(1,1,1)

speedBox.FocusLost:Connect(function()
    local n = tonumber(speedBox.Text)
    if n then getHumanoid().WalkSpeed = n end
end)

local flyBox = Instance.new("TextBox", hacksPage)
flyBox.Size = UDim2.new(1,-20,0,30)
flyBox.Position = UDim2.new(0,10,0,50)
flyBox.PlaceholderText = "Velocidade Fly (ex: 80)"
flyBox.BackgroundColor3 = Color3.fromRGB(35,35,40)
flyBox.TextColor3 = Color3.new(1,1,1)

local flySpeed = 60
flyBox.FocusLost:Connect(function()
    local n = tonumber(flyBox.Text)
    if n then flySpeed = n end
end)

local flying = false

local flyBtn = Instance.new("TextButton", hacksPage)
flyBtn.Size = UDim2.new(1,-20,0,30)
flyBtn.Position = UDim2.new(0,10,0,90)
flyBtn.Text = "Fly OFF"
flyBtn.BackgroundColor3 = Color3.fromRGB(40,40,45)
flyBtn.TextColor3 = Color3.new(1,1,1)

flyBtn.MouseButton1Click:Connect(function()
    flying = not flying
    flyBtn.Text = "Fly "..(flying and "ON" or "OFF")
end)

-- controle fly
local control = {f=0,b=0,l=0,r=0,u=0,d=0}

UIS.InputBegan:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.W then control.f=1 end
    if i.KeyCode == Enum.KeyCode.S then control.b=1 end
    if i.KeyCode == Enum.KeyCode.A then control.l=1 end
    if i.KeyCode == Enum.KeyCode.D then control.r=1 end
    if i.KeyCode == Enum.KeyCode.Space then control.u=1 end
    if i.KeyCode == Enum.KeyCode.LeftControl then control.d=1 end
end)

UIS.InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.W then control.f=0 end
    if i.KeyCode == Enum.KeyCode.S then control.b=0 end
    if i.KeyCode == Enum.KeyCode.A then control.l=0 end
    if i.KeyCode == Enum.KeyCode.D then control.r=0 end
    if i.KeyCode == Enum.KeyCode.Space then control.u=0 end
    if i.KeyCode == Enum.KeyCode.LeftControl then control.d=0 end
end)

RS.RenderStepped:Connect(function()
    if flying then
        local hrp = getHRP()
        local cam = workspace.CurrentCamera

        local move = cam.CFrame.LookVector*(control.f-control.b)
            + cam.CFrame.RightVector*(control.r-control.l)
            + Vector3.new(0,control.u-control.d,0)

        hrp.Velocity = move * flySpeed
    end
end)

-- ================= CAMERA =================

local selected = nil

local list = Instance.new("Frame", camPage)
list.Size = UDim2.new(1,-20,0,120)
list.Position = UDim2.new(0,10,0,10)
list.BackgroundColor3 = Color3.fromRGB(30,30,35)
list.Visible = false

Instance.new("UIListLayout", list)

local openBtn = Instance.new("TextButton", camPage)
openBtn.Size = UDim2.new(1,-20,0,30)
openBtn.Position = UDim2.new(0,10,0,140)
openBtn.Text = "Escolher Player"
openBtn.BackgroundColor3 = Color3.fromRGB(40,40,45)
openBtn.TextColor3 = Color3.new(1,1,1)

openBtn.MouseButton1Click:Connect(function()
    list.Visible = not list.Visible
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

            b.MouseButton1Click:Connect(function()
                selected = plr
                list.Visible = false -- FECHA AUTOMATICO
            end)
        end
    end
end

refresh()

-- botões
local function makeBtn(text, y, func)
    local b = Instance.new("TextButton", camPage)
    b.Size = UDim2.new(1,-20,0,30)
    b.Position = UDim2.new(0,10,0,y)
    b.Text = text
    b.BackgroundColor3 = Color3.fromRGB(40,40,45)
    b.TextColor3 = Color3.new(1,1,1)
    b.MouseButton1Click:Connect(func)
end

makeBtn("Spectate",180,function()
    if selected and selected.Character then
        workspace.CurrentCamera.CameraSubject =
            selected.Character:FindFirstChild("Humanoid")
    end
end)

makeBtn("Voltar Camera",220,function()
    workspace.CurrentCamera.CameraSubject = getHumanoid()
end)

makeBtn("Teleport",260,function()
    if selected and selected.Character then
        getHRP().CFrame =
            selected.Character.HumanoidRootPart.CFrame + Vector3.new(3,0,0)
    end
end)

local follow=false
makeBtn("Seguir ON/OFF",300,function()
    follow = not follow
end)

local orbit=false
makeBtn("Orbitar ON/OFF",340,function()
    orbit = not orbit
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
                me.CFrame = target.CFrame *
                    CFrame.new(math.cos(t*3)*5,2,math.sin(t*3)*5)
            end
        end
    end
end)
