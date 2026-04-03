local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local KEY = "vvv-2651-eixo"
local liberado = false

-- KEY UI
local KeyWin = Rayfield:CreateWindow({
   Name = "Sistema de Key",
   LoadingTitle = "vvvlabel",
   LoadingSubtitle = "Digite a key",
   ConfigurationSaving = { Enabled = false }
})

local KeyTab = KeyWin:CreateTab("Key", 4483362458)

KeyTab:CreateInput({
    Name = "Key",
    PlaceholderText = "Digite aqui",
    Callback = function(txt)
        if txt == KEY then
            liberado = true
            Rayfield:Notify({Title="OK",Content="Key correta",Duration=2})
        else
            Rayfield:Notify({Title="Erro",Content="Key errada",Duration=2})
        end
    end
})

repeat task.wait() until liberado

-- limpa UI
for _,v in pairs(game.CoreGui:GetChildren()) do
    if v.Name:lower():find("rayfield") then
        v:Destroy()
    end
end

Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

-- UI PRINCIPAL
local Window = Rayfield:CreateWindow({
   Name = "vvvlabel",
   LoadingTitle = "Carregando...",
   LoadingSubtitle = "vvvlabel",
   ConfigurationSaving = { Enabled = false }
})

local AimbotTab = Window:CreateTab("Aimbot", 4483362458)
local ESPTab = Window:CreateTab("ESP", 4483362458)
local ExtrasTab = Window:CreateTab("Extras", 4483362458)

local players = game:GetService("Players")
local runService = game:GetService("RunService")
local userInput = game:GetService("UserInputService")
local camera = workspace.CurrentCamera

local lp = players.LocalPlayer

-- CONFIG
local AIMBOT = false
local ESP = false
local HOLD = false
local TRACERS = false

local FOV = false
local FOVSHOW = false
local FOVR = 180
local SMOOTH = 0.2

local ESP_COLOR = Color3.fromRGB(255,255,255)
local TRACER_COLOR = Color3.fromRGB(255,0,0)

local tracerLines = {}

-- FOV
local gui = Instance.new("ScreenGui", lp.PlayerGui)
local circle = Instance.new("Frame", gui)
circle.BackgroundTransparency = 1

local stroke = Instance.new("UIStroke", circle)
stroke.Thickness = 2
Instance.new("UICorner", circle).CornerRadius = UDim.new(1,0)

-- ESP
local function applyESP(p)
    if p == lp then return end

    local function onChar(char)
        if not ESP then return end

        if not char:FindFirstChild("ESP_H") then
            local h = Instance.new("Highlight")
            h.Name = "ESP_H"
            h.FillTransparency = 0.5
            h.FillColor = ESP_COLOR
            h.OutlineColor = ESP_COLOR
            h.Parent = char
        end
    end

    if p.Character then onChar(p.Character) end
    p.CharacterAdded:Connect(onChar)
end

local function removeESP(p)
    if p.Character and p.Character:FindFirstChild("ESP_H") then
        p.Character.ESP_H:Destroy()
    end
end

for _,p in pairs(players:GetPlayers()) do
    applyESP(p)
end
players.PlayerAdded:Connect(applyESP)

-- TRACERS FIXO
local function updateTracers()
    for _,l in pairs(tracerLines) do
        l.Visible = false
    end

    for _,p in pairs(players:GetPlayers()) do
        if p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local pos,vis = camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)

            if vis then
                local line = tracerLines[p] or Drawing.new("Line")
                tracerLines[p] = line

                line.From = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y)
                line.To = Vector2.new(pos.X,pos.Y)
                line.Color = TRACER_COLOR
                line.Thickness = 1
                line.Visible = TRACERS and AIMBOT
            end
        end
    end
end

-- TOGGLES
local AimbotToggle
local ESPToggle

-- INPUT
userInput.InputBegan:Connect(function(i,g)
    if g then return end

    if i.UserInputType == Enum.UserInputType.MouseButton2 then
        HOLD = true
    end

    if i.KeyCode == Enum.KeyCode.Z then
        AIMBOT = not AIMBOT
        if AimbotToggle then AimbotToggle:Set(AIMBOT) end
    end

    if i.KeyCode == Enum.KeyCode.X then
        ESP = not ESP
        if ESPToggle then ESPToggle:Set(ESP) end

        for _,p in pairs(players:GetPlayers()) do
            if ESP then applyESP(p) else removeESP(p) end
        end
    end
end)

userInput.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton2 then
        HOLD = false
    end
end)

-- TARGET
local function getT()
    local closest=nil
    local dist=FOV and FOVR or math.huge

    for _,p in pairs(players:GetPlayers()) do
        if p~=lp and p.Character and p.Character:FindFirstChild("Head") then
            local part = p.Character.Head
            local pos,vis=camera:WorldToViewportPoint(part.Position)

            if vis then
                local mag=(Vector2.new(pos.X,pos.Y)-Vector2.new(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)).Magnitude
                if mag<dist then
                    dist=mag
                    closest=part
                end
            end
        end
    end
    return closest
end

-- LOOP
runService.RenderStepped:Connect(function()
    local cx=camera.ViewportSize.X/2
    local cy=camera.ViewportSize.Y/2-50

    circle.Size=UDim2.new(0,FOVR*2,0,FOVR*2)
    circle.Position=UDim2.new(0,cx-FOVR,0,cy-FOVR)
    circle.Visible=FOVSHOW and FOV

    updateTracers()

    if AIMBOT and HOLD then
        local t=getT()
        if t then
            camera.CFrame=camera.CFrame:Lerp(
                CFrame.new(camera.CFrame.Position,t.Position),
                SMOOTH
            )
        end
    end
end)

-- UI

AimbotTab:CreateLabel("Z = Aimbot | X = ESP")

AimbotToggle = AimbotTab:CreateToggle({
    Name="Aimbot",
    CurrentValue=false,
    Callback=function(v) AIMBOT=v end
})

AimbotTab:CreateSlider({
    Name="Suavização",
    Range={1,10},
    Increment=1,
    CurrentValue=2,
    Callback=function(v) SMOOTH=v/10 end
})

AimbotTab:CreateSlider({
    Name="Tamanho FOV",
    Range={50,400},
    Increment=10,
    CurrentValue=180,
    Callback=function(v) FOVR=v end
})

AimbotTab:CreateToggle({Name="FOV",CurrentValue=false,Callback=function(v)FOV=v end})
AimbotTab:CreateToggle({Name="Mostrar FOV",CurrentValue=false,Callback=function(v)FOVSHOW=v end})

ESPToggle = ESPTab:CreateToggle({
    Name="ESP",
    CurrentValue=false,
    Callback=function(v)
        ESP=v
        for _,p in pairs(players:GetPlayers()) do
            if ESP then applyESP(p) else removeESP(p) end
        end
    end
})

ESPTab:CreateToggle({
    Name="Tracers",
    CurrentValue=false,
    Callback=function(v) TRACERS=v end
})

ESPTab:CreateColorPicker({
    Name="Cor ESP",
    Color=ESP_COLOR,
    Callback=function(c) ESP_COLOR=c end
})

ESPTab:CreateColorPicker({
    Name="Cor Tracer",
    Color=TRACER_COLOR,
    Callback=function(c) TRACER_COLOR=c end
})

ExtrasTab:CreateLabel("Paiola é gay e faz 67 com as teta")

ExtrasTab:CreateButton({
    Name="Infinite Yield",
    Callback=function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end
})
