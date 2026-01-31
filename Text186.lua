--// 4D BOX ESP CON TOGGLE
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local npcFolder = Workspace:WaitForChild("Bots")
local Camera = Workspace.CurrentCamera

local espObjects = {}

-- Toggle global
if _G.BoxESP == nil then _G.BoxESP = false end
_G.BoxESP = not _G.BoxESP -- cambia estado cada ejecución

-- Crear caja 4D
local function create4DBox(model, color)
    if espObjects[model] then return end

    local lines = {}
    for i = 1, 12 do
        local line = Drawing.new("Line")
        line.Color = color
        line.Thickness = 2
        line.Transparency = 1
        line.Visible = _G.BoxESP
        table.insert(lines, line)
    end
    espObjects[model] = {lines = lines, color = color}
end

-- Función para NPCs
local function setupNPCESP(npc)
    if not espObjects[npc] then
        create4DBox(npc, Color3.fromRGB(255,255,0))
    end
end

-- Función para jugadores
local function setupPlayerESP(plr)
    if plr == LocalPlayer then return end

    local function onCharAdded(char)
        if not espObjects[char] then
            create4DBox(char, Color3.fromRGB(0,255,0))
        end
    end

    local function onCharRemoving(char)
        if espObjects[char] then
            for _, l in pairs(espObjects[char].lines) do
                l.Visible = false
            end
            espObjects[char] = nil
        end
    end

    plr.CharacterAdded:Connect(onCharAdded)
    plr.CharacterRemoving:Connect(onCharRemoving)

    if plr.Character then
        create4DBox(plr.Character, Color3.fromRGB(0,255,0))
    end
end

-- Inicial: todos los jugadores menos tú
for _, plr in pairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then setupPlayerESP(plr) end
end
Players.PlayerAdded:Connect(function(plr)
    if plr ~= LocalPlayer then setupPlayerESP(plr) end
end)

-- Inicial NPCs
for _, npc in pairs(npcFolder:GetChildren()) do
    setupNPCESP(npc)
end
npcFolder.ChildAdded:Connect(setupNPCESP)

-- Toggle manual
function ToggleBoxESP()
    _G.BoxESP = not _G.BoxESP
    for _, data in pairs(espObjects) do
        for _, l in pairs(data.lines) do
            l.Visible = _G.BoxESP
        end
    end
end

-- Actualizar posiciones
RunService.RenderStepped:Connect(function()
    for model, data in pairs(espObjects) do
        local hrp = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
        if hrp then
            local size = Vector3.new(2,4,1.5)
            local corners = {
                Vector3.new(-size.X,size.Y,-size.Z),
                Vector3.new(size.X,size.Y,-size.Z),
                Vector3.new(size.X,size.Y,size.Z),
                Vector3.new(-size.X,size.Y,size.Z),
                Vector3.new(-size.X,-size.Y,-size.Z),
                Vector3.new(size.X,-size.Y,-size.Z),
                Vector3.new(size.X,-size.Y,size.Z),
                Vector3.new(-size.X,-size.Y,size.Z),
            }
            for i=1,#corners do
                corners[i] = hrp.Position + corners[i]
            end

            local function project(p) return Camera:WorldToViewportPoint(p) end
            local pts = {}
            for i,v in pairs(corners) do
                local pos,_ = project(v)
                pts[i] = Vector2.new(pos.X,pos.Y)
            end

            local indices = {
                {1,2},{2,3},{3,4},{4,1},
                {5,6},{6,7},{7,8},{8,5},
                {1,5},{2,6},{3,7},{4,8},
            }

            for i,ind in pairs(indices) do
                data.lines[i].From = pts[ind[1]]
                data.lines[i].To = pts[ind[2]]
                data.lines[i].Visible = _G.BoxESP
            end
        else
            for _, l in pairs(data.lines) do l.Visible = false end
        end
    end
end)
