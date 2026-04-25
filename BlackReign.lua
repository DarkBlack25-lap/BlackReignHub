-- HUB PERSONALIZADO: HACKS & CÂMERA
local sg = Instance.new("ScreenGui", game.CoreGui)
local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 400, 0, 300)
main.Position = UDim2.new(0.5, -200, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(120, 0, 60) -- Degradê Base
local grad = Instance.new("UIGradient", main)
grad.Color = ColorSequence.new(Color3.fromRGB(150, 0, 80), Color3.fromRGB(40, 0, 20))
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 20)

-- BARRA LATERAL (CINZA)
local side = Instance.new("Frame", main)
side.Size = UDim2.new(0, 100, 1, 0)
side.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Instance.new("UICorner", side).CornerRadius = UDim.new(0, 20)

-- ABAS E VARIAVEIS
local currentTab = "Hacks"
local targetPlayer = nil
local flying = false
local speedVal = 16
local flySpeed = 50

-- CORPO DO CONTEÚDO
local container = Instance.new("ScrollingFrame", main)
container.Size = UDim2.new(0, 280, 0, 240)
container.Position = UDim2.new(0, 110, 0, 40)
container.BackgroundTransparency = 1
container.CanvasSize = UDim2.new(0, 0, 2, 0)

-- FUNÇÃO PARA CRIAR INPUT (DIGITAÇÃO)
local function createInput(name, y, placeholder, callback)
    local txt = Instance.new("TextBox", container)
    txt.Size = UDim2.new(0, 250, 0, 35)
    txt.Position = UDim2.new(0, 5, 0, y)
    txt.PlaceholderText = name .. ": " .. placeholder
    txt.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    txt.TextColor3 = Color3.new(1, 1, 1)
    Instance.new("UICorner", txt)
    txt.FocusLost:Connect(function() callback(txt.Text) end)
end

-- FUNÇÃO PARA LISTA DE PLAYERS
local function showPlayerList(y, callback)
    local btn = Instance.new("TextButton", container)
    btn.Text = "Selecionar Player..."
    btn.Size = UDim2.new(0, 250, 0, 35)
    btn.Position = UDim2.new(0, 5, 0, y)
    btn.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    btn.TextColor3 = Color3.new(1, 1, 1)
    
    btn.MouseButton1Click:Connect(function()
        local listFrame = Instance.new("Frame", sg)
        listFrame.Size = UDim2.new(0, 200, 0, 250)
        listFrame.Position = UDim2.new(0.5, -100, 0.5, -125)
        listFrame.BackgroundColor3 = Color3.new(0,0,0)
        local scroll = Instance.new("ScrollingFrame", listFrame)
        scroll.Size = UDim2.new(1,0,1,0)
        
        local layout = Instance.new("UIListLayout", scroll)
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= game.Players.LocalPlayer then
                local pBtn = Instance.new("TextButton", scroll)
                pBtn.Text = p.Name
                pBtn.Size = UDim2.new(1, 0, 0, 30)
                pBtn.MouseButton1Click:Connect(function()
                    targetPlayer = p
                    callback(p)
                    listFrame:Destroy()
                end)
            end
        end
    end)
end

-- CARREGAR ABA HACKS
local function loadHacks()
    container:ClearAllChildren()
    createInput("Velocidade", 10, "Digite (ex: 100)", function(val)
        speedVal = tonumber(val) or 16
        game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = speedVal
    end)
    
    createInput("Fly Speed", 55, "Velocidade Voo", function(val)
        flySpeed = tonumber(val) or 50
    end)

    showPlayerList(100, function(p) print("Alvo: " .. p.Name) end)
    
    -- Botões de Ação
    local actions = {"Teleport", "Seguir", "Orbitar"}
    for i, v in ipairs(actions) do
        local b = Instance.new("TextButton", container)
        b.Text = v
        b.Size = UDim2.new(0, 80, 0, 35)
        b.Position = UDim2.new(0, (i-1)*85 + 5, 0, 145)
        b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        b.TextColor3 = Color3.new(1,1,1)
        Instance.new("UICorner", b)
        
        b.MouseButton1Click:Connect(function()
            if not targetPlayer then return end
            local char = game.Players.LocalPlayer.Character
            local targetChar = targetPlayer.Character
            if v == "Teleport" then
                char.HumanoidRootPart.CFrame = targetChar.HumanoidRootPart.CFrame
            elseif v == "Seguir" then
                _G.Seguir = true
                while _G.Seguir do task.wait() 
                    char.Humanoid:MoveTo(targetChar.HumanoidRootPart.Position) 
                end
            end
        end)
    end
end

-- ABA CÂMERA
local function loadCamera()
    container:ClearAllChildren()
    local espBtn = Instance.new("TextButton", container)
    espBtn.Text = "Modo Espectador"
    espBtn.Size = UDim2.new(0, 250, 0, 40)
    espBtn.Position = UDim2.new(0, 5, 0, 10)
    espBtn.BackgroundColor3 = Color3.new(0.2, 0.5, 0.2)
    espBtn.TextColor3 = Color3.new(1,1,1)
    
    espBtn.MouseButton1Click:Connect(function()
        if targetPlayer then
            workspace.CurrentCamera.CameraSubject = targetPlayer.Character.Humanoid
        end
    end)
end

-- BOTÕES LATERAIS
local bHacks = Instance.new("TextButton", side)
bHacks.Text = "Hacks"
bHacks.Size = UDim2.new(0, 80, 0, 40)
bHacks.Position = UDim2.new(0, 10, 0, 50)
bHacks.MouseButton1Click:Connect(loadHacks)

local bCam = Instance.new("TextButton", side)
bCam.Text = "Câmera"
bCam.Size = UDim2.new(0, 80, 0, 40)
bCam.Position = UDim2.new(0, 10, 0, 100)
bCam.MouseButton1Click:Connect(loadCamera)

-- Inicializar
loadHacks()

