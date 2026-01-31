local isBuckled = false
local currentSpeed = 0
local prevVelocity = vector3(0, 0, 0)

-- [ SEATBELT & EJECTION ]
Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped then
            sleep = 5 
            local velocity = GetEntityVelocity(vehicle)
            local speed = #(velocity)
            
            -- Detect sudden stop (Impact)
            local diff = #(prevVelocity - velocity)
            if not isBuckled and diff > 15.0 and currentSpeed > 10.0 then
                local co = GetEntityCoords(ped)
                local fw = GetEntityForwardVector(ped)
                
                -- Physics: Launch player
                SetEntityCoords(ped, co.x + fw.x, co.y + fw.y, co.z + 0.45)
                Citizen.Wait(1)
                SetPedToRagdoll(ped, 10000, 10000, 0, 0, 0, 0)
                ApplyForceToEntity(ped, 1, fw.x * speed, fw.y * speed, fw.z * speed, 0, 0, 0, false, false, true, true, true, true)
            end
            
            currentSpeed = speed
            prevVelocity = velocity

            -- Toggle Key: B
            if IsControlJustReleased(0, 29) then 
                isBuckled = not isBuckled
                if isBuckled then
                    TriggerEvent('chat:addMessage', {color = {50, 255, 50}, args = {"ASWRS", "Seatbelt fastened."}})
                    PlaySoundFrontend(-1, "IDLE_BEEP", "EPSILONISM_04_SOUNDS", 1)
                else
                    TriggerEvent('chat:addMessage', {color = {255, 50, 50}, args = {"ASWRS", "Seatbelt removed!"}})
                    PlaySoundFrontend(-1, "IDLE_BEEP", "EPSILONISM_04_SOUNDS", 1)
                end
            end
        else
            isBuckled = false
            sleep = 1000
        end
        Citizen.Wait(sleep)
    end
end)

-- [ WEAPON RECOIL ]
Citizen.CreateThread(function()
    while true do
        local sleep = 250
        local ped = PlayerPedId()
        
        if IsPedShooting(ped) then
            sleep = 0
            local _, weapon = GetCurrentPedWeapon(ped, true)
            local group = GetWeapontypeGroup(weapon)
            
            local recoil = 0.2
            local shake = 0.1

            -- Refined recoil values
            if group == 970334282 then -- Rifles
                recoil = math.random(6, 9) / 10
                shake = 0.2
            elseif group == -1212478332 then -- Snipers
                recoil = math.random(20, 30) / 10
                shake = 0.5
            elseif group == 416676503 then -- SMGs
                recoil = math.random(3, 5) / 10
                shake = 0.15
            end

            if recoil > 0 then
                local pitch = GetGameplayCamRelativePitch()
                ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', shake)
                SetGameplayCamRelativePitch(pitch + recoil, 1.0)
            end
        end
        Citizen.Wait(sleep)
    end
end)