local isSmoking = false
local currentItem = nil
local smokeProp = nil
local currentPuffs = 0
local cherryLight = nil

print('[Moorssmoke] Client script loaded')

-- ox_inventory event handlers
AddEventHandler('ox_inventory:usedItem', function(itemName, slot, data)
    print('[Moorssmoke DEBUG] ox_inventory:usedItem called for: ' .. itemName)
    if Config.Smokeable[itemName] then
        print('[Moorssmoke DEBUG] Starting smoking via usedItem event')
        startSmoking(itemName)
    end
end)

RegisterNetEvent('ox_inventory:itemUsed', function(itemName, slotId, data)
    print('[Moorssmoke DEBUG] ox_inventory:itemUsed called for: ' .. itemName)
    if Config.Smokeable[itemName] then
        print('[Moorssmoke DEBUG] Starting smoking via itemUsed event')
        startSmoking(itemName)
    end
end)

-- Direct item events
AddEventHandler('black_cigs', function()
    startSmoking('black_cigs')
end)

AddEventHandler('silver_cigs', function()
    startSmoking('silver_cigs')
end)

AddEventHandler('royal_cigs', function()
    startSmoking('royal_cigs')
end)

AddEventHandler('joint', function()
    startSmoking('joint')
end)

-- Export for ox_inventory
exports('useItem', function(data, slot)
    print('[Moorssmoke DEBUG] Export called!')
    local itemName = slot.name
    print('[Moorssmoke DEBUG] Item name: ' .. itemName)
    if Config.Smokeable[itemName] then
        print('[Moorssmoke DEBUG] Starting smoking for: ' .. itemName)
        startSmoking(itemName)
    else
        print('[Moorssmoke DEBUG] Unknown item: ' .. itemName)
    end
end)

function startSmoking(itemName)
    print('[Moorssmoke DEBUG] startSmoking called for: ' .. itemName)
    print('[Moorssmoke DEBUG] isSmoking: ' .. tostring(isSmoking))
    
    if isSmoking then
        print('[Moorssmoke DEBUG] Already smoking, returning')
        ShowNotification('You are already smoking!')
        return
    end
    
    local smokeable = Config.Smokeable[itemName]
    print('[Moorssmoke DEBUG] smokeable exists: ' .. tostring(smokeable ~= nil))
    
    if not smokeable then
        print('[Moorssmoke DEBUG] Unknown item: ' .. itemName)
        return
    end
    
    isSmoking = true
    currentItem = itemName
    currentPuffs = 0
    
    print('[Moorssmoke DEBUG] Started smoking: ' .. itemName)
    print('[Moorssmoke DEBUG] Prop model: ' .. tostring(smokeable.prop))
    print('[Moorssmoke DEBUG] About to create prop...')
    ShowNotification('You started smoking ' .. smokeable.label)
    
    -- Create and attach prop to hand
    local ped = PlayerPedId()
    print('[Moorssmoke DEBUG] Creating prop for attachment: ' .. tostring(smokeable.prop))
    
    -- Create prop at player position first
    local pedCoords = GetEntityCoords(ped)
    smokeProp = CreateObject(smokeable.prop, pedCoords.x, pedCoords.y, pedCoords.z, true, true, true)
    print('[Moorssmoke DEBUG] Prop created: ' .. tostring(smokeProp))
    
    if DoesEntityExist(smokeProp) then
        print('[Moorssmoke DEBUG] Prop exists, attaching to hand')
        local boneIndex = GetPedBoneIndex(ped, smokeable.bone)
        print('[Moorssmoke DEBUG] Bone index: ' .. boneIndex)
        
        -- Use proper attachment parameters
        AttachEntityToEntity(smokeProp, ped, boneIndex, 
            smokeable.offset.x, smokeable.offset.y, smokeable.offset.z,
            smokeable.rotation.x, smokeable.rotation.y, smokeable.rotation.z,
            true, true, false, true, 1, true)
        print('[Moorssmoke DEBUG] Prop attached to hand')
    else
        print('[Moorssmoke DEBUG] ERROR: Prop does not exist after creation!')
    end
    
    -- Cherry light disabled (CreatePointLight doesn't exist in FiveM)
    -- if itemName ~= 'joint' then
    --     createCherryLight(smokeProp)
    -- end
    
    -- Use walkable animation system (proven solution from Cfx.re forum)
    if smokeable.animation and smokeable.animDict then
        print('[Moorssmoke DEBUG] Loading walkable animation: ' .. smokeable.animation)
        RequestAnimDict(smokeable.animation)
        local animTimeout = 0
        while not HasAnimDictLoaded(smokeable.animation) and animTimeout < 50 do
            Wait(100)
            animTimeout = animTimeout + 1
        end
        
        if HasAnimDictLoaded(smokeable.animation) then
            print('[Moorssmoke DEBUG] Animation loaded, playing with movement (flag 50): ' .. smokeable.animDict)
            -- Longer duration for more realistic smoking: TaskPlayAnim(ped, dict, anim, 5.0, -1, 30000, 50, 0, false, false, false)
            TaskPlayAnim(ped, smokeable.animation, smokeable.animDict, 5.0, -1, 30000, 50, 0, false, false, false)
            
            -- Create thread to maintain animation while walking
            CreateThread(function()
                while isSmoking do
                    if not IsEntityPlayingAnim(ped, smokeable.animation, smokeable.animDict, 3) then
                        TaskPlayAnim(ped, smokeable.animation, smokeable.animDict, 5.0, -1, 30000, 50, 0, false, false, false)
                    end
                    Wait(1000)
                end
            end)
        else
            print('[Moorssmoke DEBUG] Failed to load animation')
        end
    else
        print('[Moorssmoke DEBUG] No animation defined')
    end
    
    print('[Moorssmoke DEBUG] Applying effect: ' .. smokeable.effect)
    SetTimecycleModifier(smokeable.effect)
    SetTimecycleModifierStrength(smokeable.effectStrength)
    print('[Moorssmoke DEBUG] Effects applied')
    
-- Manual smoking system - no automatic puffs
    ShowNotification('Cigarette ready! Use /smoke to take a puff, /dropcig to drop it')
end

-- Drop cigarette function
function dropCigarette()
    if DoesEntityExist(smokeProp) then
        -- Get cigarette position
        local pedCoords = GetEntityCoords(PlayerPedId())
        
        -- Detach and drop cigarette
        DetachEntity(smokeProp, false, false)
        SetEntityCoords(smokeProp, pedCoords.x, pedCoords.y, pedCoords.z - 0.5, false, false, false, false)
        SetEntityRotation(smokeProp, math.random(0, 360), math.random(0, 360), math.random(0, 360), 2, true)
        
        -- Make cigarette fall to ground
        PlaceObjectOnGroundProperly(smokeProp)
        
        -- Delete after 30 seconds
        Citizen.SetTimeout(30000, function()
            if DoesEntityExist(smokeProp) then
                DeleteEntity(smokeProp)
            end
        end)
        
        ShowNotification('Cigarette dropped')
    end
    
    -- Reset smoking state
    isSmoking = false
    currentItem = nil
    currentPuffs = 0
    smokeProp = nil
    
    -- Clear animation and effects
    ClearPedTasks(PlayerPedId())
    ClearTimecycleModifier()
end

-- Stop smoking function
function stopSmoking()
    if isSmoking then
        dropCigarette()
    end
end

-- Manual smoking controls
RegisterCommand('smoke', function()
    if isSmoking and DoesEntityExist(smokeProp) then
        -- Take a puff
        currentPuffs = currentPuffs + 1
        local ped = PlayerPedId()
        
        -- Restore health
        local health = GetEntityHealth(ped)
        SetEntityHealth(ped, math.min(health + 2, 200))
        
        -- Create smoke effect
        createSmokeParticle(ped)
        
        -- Play smoking animation
        local smokeable = Config.Smokeable[currentItem]
        if smokeable and smokeable.animation and smokeable.animDict then
            TaskPlayAnim(ped, smokeable.animation, smokeable.animDict, 8.0, -8.0, -1, 50, 0, false, false, false)
        end
        
        ShowNotification('Puff ' .. currentPuffs .. ' taken')
        
        -- Auto-drop after 20 puffs
        if currentPuffs >= 20 then
            ShowNotification('Cigarette finished - dropping it')
            dropCigarette()
        end
    else
        ShowNotification('You need to start smoking first (use cigarette/joint from inventory)')
    end
end, false)

-- Drop cigarette command
RegisterCommand('dropcig', function()
    dropCigarette()
end, false)

-- Stop smoking commands
RegisterCommand('stopsmoking', function()
    stopSmoking()
end, false)

-- Reset smoking state command
RegisterCommand('resetsmoking', function()
    isSmoking = false
    currentItem = nil
    currentPuffs = 0
    if DoesEntityExist(smokeProp) then
        DeleteEntity(smokeProp)
        smokeProp = nil
    end
    if DoesEntityExist(cherryLight) then
        DeleteEntity(cherryLight)
        cherryLight = nil
    end
    ClearPedTasks(PlayerPedId())
    ClearTimecycleModifier()
    print('[Moorssmoke] Smoking state reset')
end, false)

-- Auto-stop conditions
AddEventHandler('playerEnteredVehicle', function()
    if isSmoking then
        stopSmoking()
    end
end)

AddEventHandler('esx:onPlayerDeath', function()
    if isSmoking then
        stopSmoking()
    end
end)

-- Cherry light function
function createCherryLight(prop)
    if not DoesEntityExist(prop) then return end
    
    -- Get the end of the cigarette (tip position)
    local propCoords = GetEntityCoords(prop)
    local offset = vector3(0.08, 0.0, 0.02) -- Offset to the tip of the cigarette
    
    -- Create a point light at the cigarette tip
    cherryLight = CreatePointLight(propCoords.x + offset.x, propCoords.y + offset.y, propCoords.z + offset.z, 
        255, 100, 0, -- Bright orange color
        10.0, -- Increased distance
        50.0, -- Much higher brightness
        2.0) -- Larger radius
    
    -- Attach light to prop
    AttachEntityToEntity(cherryLight, prop, 0, offset.x, offset.y, offset.z, 0.0, 0.0, 0.0, false, false, false, false, 0, true)
    
    print('[Moorssmoke DEBUG] Cherry light created with intensity 50.0')
    
    -- Create pulsing effect
    CreateThread(function()
        while isSmoking and cherryLight do
            -- Pulse the light intensity more dramatically
            local brightness = 50.0 + math.sin(GetGameTimer() * 0.003) * 20.0
            SetPointLightIntensity(cherryLight, brightness)
            
            -- Randomly change brightness for flickering effect
            if math.random(1, 5) <= 1 then
                SetPointLightIntensity(cherryLight, brightness + math.random(-10, 10))
            end
            
            Wait(50) -- Faster updates for smoother effect
        end
    end)
end

-- Drag animation function
function playDragAnimation(ped)
    local animDict = "amb@world_human_smoking@male@idle_a"
    local animName = "idle_c"
    
    -- Load animation dictionary
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Wait(0)
    end
    
    -- Play the drag animation (bring cigarette to mouth)
    TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, 1500, 0, 0, false, false, false)
    
    -- Remove animation after 1.5 seconds
    Citizen.SetTimeout(1500, function()
        ClearPedTasks(ped)
    end)
end

-- QTM-Smoking proven particle method
function createSmokeParticle(ped)
    print('[Moorssmoke DEBUG] Creating QTM-STYLE smoke effect')
    
    -- Use same particle as QTM-Smoking
    local p_smoke_particle = "exp_grd_bzgas_smoke"
    local p_smoke_particle_asset = "core"
    
    -- Head bone for smoke (same as QTM uses bone 20279 for mouth area)
    local smokeBones = {20279, 31086} -- Try mouth and head bones
    
    for _, boneId in pairs(smokeBones) do
        if DoesEntityExist(ped) and not IsEntityDead(ped) then
            -- Load particle asset (QTM method)
            UseParticleFxAsset(p_smoke_particle_asset)
            
            -- Create particle attached to bone (QTM method)
            local createdPart = StartParticleFxLoopedOnEntityBone(p_smoke_particle, ped, 
                0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 
                GetPedBoneIndex(ped, boneId), 
                0.1, true, true, true) -- Much smaller scale for realistic smoke
            
            if createdPart ~= 0 then
                print('[Moorssmoke DEBUG] QTM SMOKE CREATED: ' .. tostring(createdPart))
                
                -- Remove particle after 3 seconds (shorter duration for realistic smoke)
                Citizen.SetTimeout(3000, function()
                    while DoesParticleFxLoopedExist(createdPart) do
                        StopParticleFxLooped(createdPart, true)
                        Citizen.Wait(0)
                    end
                end)
                
                -- Key control thread for manual smoking (QTM-style)
                Citizen.CreateThread(function()
                    while true do
                        local sleep = 1000
                        local ped = PlayerPedId()
                        
                        if isSmoking then
                            sleep = 0
                            
                            -- Hold to smoke (like QTM-Smoking uses key hold)
                            if IsControlPressed(0, 51) then -- 51 = E key
                                Citizen.Wait(500) -- Hold for 500ms like QTM
                                if IsControlPressed(0, 51) then -- Still holding
                                    createSmokeParticle(ped)
                                    Citizen.Wait(1000) -- Cooldown between puffs
                                end
                            end
                            
                            -- Drop cigarette button (X key)  
                            if IsControlJustPressed(0, 73) then -- 73 = X key
                                stopSmoking()
                            end
                        end
                        
                        Citizen.Wait(sleep)
                    end
                end)
                
                break -- Success, exit loop
            else
                print('[Moorssmoke DEBUG] QTM SMOKE FAILED for bone: ' .. boneId)
            end
        end
    end
end

-- Key control thread for manual smoking (QTM-style)
Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        
        if isSmoking then
            sleep = 0
            
            -- E key does same as /smoke command
            if IsControlJustPressed(0, 51) then -- 51 = E key
                if isSmoking and DoesEntityExist(smokeProp) then
                    -- Take a puff (same as smoke command)
                    currentPuffs = currentPuffs + 1
                    local ped = PlayerPedId()
                    
                    -- Restore health
                    local health = GetEntityHealth(ped)
                    SetEntityHealth(ped, math.min(health + 2, 200))
                    
                    -- Create smoke effect
                    createSmokeParticle(ped)
                    
                    -- Play smoking animation
                    local smokeable = Config.Smokeable[currentItem]
                    if smokeable and smokeable.animation and smokeable.animDict then
                        TaskPlayAnim(ped, smokeable.animation, smokeable.animDict, 8.0, -8.0, -1, 50, 0, false, false, false)
                    end
                    
                    ShowNotification('Puff ' .. currentPuffs .. ' taken')
                    
                    -- Auto-drop after 20 puffs
                    if currentPuffs >= 20 then
                        ShowNotification('Cigarette finished - dropping it')
                        dropCigarette()
                    end
                else
                    ShowNotification('You need to start smoking first (use cigarette/joint from inventory)')
                end
            end
            
            -- Drop cigarette button (X key)  
            if IsControlJustPressed(0, 73) then -- 73 = X key
                stopSmoking()
            end
        end
        
        Citizen.Wait(sleep)
    end
end)

-- Notification function
function ShowNotification(text)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(text)
    DrawNotification(false, true)
end
