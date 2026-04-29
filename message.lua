local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LivingFolder = workspace:WaitForChild("Living")

local skinBase = ReplicatedStorage:WaitForChild("SkinFolders"):WaitForChild("Energized TV:1")

local attachmentMap = {
    ["Head"] = {"MeshPart", "Object_592"},
    ["Left Arm"] = {"Model", "Blade"},
    ["Right Arm"] = {"Model", "Blade"},
    ["Torso"] = {"Model", "Cloak"}
}

local function applySkin(character)
    for bodyPartName, assetList in pairs(attachmentMap) do
        local targetPart = character:WaitForChild(bodyPartName, 5)
        local bodyPartFolder = skinBase:FindFirstChild(bodyPartName)

        if targetPart and bodyPartFolder then
            local sourceMeshes = {}
            local sourceWelds = {}
            
            -- 1. Gather all items first
            for _, item in ipairs(bodyPartFolder:GetChildren()) do
                if item:IsA("BasePart") or item:IsA("Model") then
                    table.insert(sourceMeshes, item)
                elseif item:IsA("Weld") or item:IsA("ManualWeld") then
                    table.insert(sourceWelds, item)
                end
            end

            -- 2. Process each Mesh/Model
            for _, meshSource in ipairs(sourceMeshes) do
                local isMatch = false
                for _, name in ipairs(assetList) do
                    if meshSource.Name == name then isMatch = true break end
                end

                if isMatch then
                    local clone = meshSource:Clone()
                    clone.Parent = (bodyPartName == "Torso") and targetPart or character

                    local p1 = clone
                    
                    -- DEEP PATHING
                    if bodyPartName == "Left Arm" and meshSource.Name == "Model" then
                        p1 = clone:FindFirstChild("Meshes/Tvman_Leftarm.002", true)
                    elseif bodyPartName == "Right Arm" and meshSource.Name == "Model" then
                        p1 = clone:FindFirstChild("Meshes/Tvman_Leftarm", true)
                    elseif bodyPartName == "Torso" and meshSource.Name == "Model" then
                        local level1 = clone:FindFirstChild("Core")
                        if level1 then p1 = level1:FindFirstChild("Core") end
                    end

                    -- 3. JOINT LOGIC
                    if p1 and p1:IsA("BasePart") then
                        local weldSource = nil
                        
                        -- Find matching weld
                        for i, w in ipairs(sourceWelds) do
                            if w.Name == meshSource.Name then
                                weldSource = w
                                table.remove(sourceWelds, i) 
                                break
                            end
                        end

                        local joint
                        if weldSource then
                            joint = weldSource:Clone()
                        else
                            -- Fallback logic
                            if meshSource.Name == "Blade" then
                                joint = Instance.new("Motor6D")
                            else
                                joint = Instance.new("Weld")
                            end
                            
                            -- Apply Offsets
                            if bodyPartName == "Torso" and meshSource.Name == "Model" then
                                joint.C0 = CFrame.new(0.00595092773, 0.160519123, -0.556427002, -1, 0, -0, 0, 0, -1, 0, -1, -0)
                            elseif bodyPartName == "Left Arm" and meshSource.Name == "Model" then
                                joint.C0 = CFrame.new(-0.015045166, 0.142298937, 0.00399780273, 1, 0, 0, 0, 1, 0, 0, 0, 1) 
                            elseif bodyPartName == "Right Arm" and meshSource.Name == "Model" then
                                joint.C0 = CFrame.new(0.0102081299, -0.0227181911, 0.00465393066, 1, 0, 0, 0, 1, 0, 0, 0, 1) 
                            elseif bodyPartName == "Left Arm" and meshSource.Name == "Blade" then
                                joint.C0 = CFrame.new(-0.559234619, 0.449540138, 0.0731506348, 1.07884407e-05, -1, -1.57952309e-06, 0.957720816, 1.07884407e-05, -0.287699252, 0.287699252, 1.57952309e-06, 0.957720816)
                            elseif bodyPartName == "Right Arm" and meshSource.Name == "Blade" then
                                joint.C0 = CFrame.new(0.556121826, 0.449533463, 0.0731506348, 1.79409981e-05, 1.00000012, 2.9951334e-06, 0.945718944, -1.80006027e-05, 0.324985862, 0.324985862, -2.9951334e-06, -0.945719004)
                            else
                                joint.C1 = CFrame.new(0.0114679337, 1.11799216, -0.133346558, -1, 0, 0, 0, 1, 0, 0, 0, -1)
                            end
                        end

                        joint.Name = meshSource.Name .. "_Joint"
                        joint.Part0 = targetPart 
                        joint.Part1 = p1         
                        joint.Parent = p1
                    end
                end
            end
        end
    end
end

-- Function to find a target that hasn't been skinned yet
local function findNewTarget()
    for _, char in ipairs(LivingFolder:GetChildren()) do
        -- Check for the script and ensure we haven't applied the skin already
        if char:FindFirstChild("EnergizedTVScript") and char:FindFirstChild("Head") then
            if not char:GetAttribute("SkinApplied") then
                return char
            end
        end
    end
    return nil
end

task.spawn(function()
    while true do
        local targetCharacter = findNewTarget()
        
        if targetCharacter then
            -- Tag it first to prevent multiple threads running on the same NPC
            targetCharacter:SetAttribute("SkinApplied", true)
            applySkin(targetCharacter)
        end
        
        task.wait(1) -- Check once per second
    end
end)