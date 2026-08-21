function planet_setup()
    
    if storage.satellite_surfaces == nil then
        storage.satellite_surfaces = {}
    end

    for key, value in pairs(game.planets) do
        if storage.satellite_surfaces[key] == nil then
            local planet_satellites = {
                total = 0,
                radius = 0,
                next_x = 0,
                next_y = 0,
                next_a = 4
            }
            storage.satellite_surfaces[key] = planet_satellites
        end
    end
end
script.on_init(planet_setup)
script.on_configuration_changed(planet_setup)


script.on_event(defines.events.on_cargo_pod_finished_ascending, 
    function(event)
        local pod = event.cargo_pod
        if pod.cargo_pod_origin == nil then return end

        if
            pod.cargo_pod_destination.type == defines.cargo_destination.orbit
            and
            pod.get_inventory(defines.inventory.cargo_unit).get_item_count_filtered({name = "radar-satellite"}) > 0
        then 

            local surfaces = storage.satellite_surfaces
            local S = surfaces[pod.cargo_pod_origin.surface.planet.name]
            if S == nil then log("Tried to make a satellite on a surface with no initalized storage") return end

            S.total = S.total + 1
            
            if script.active_mods["custom-bonus-gui"] ~= nil then
                local bonus = {
                    name = "radar-satellites-count",
                    mod_name = "radar-satellites",
                    order = "a",
                    icons = {{type = "item", name = "radar-satellite"}},
                    texts = {{"radar-satellites.satellite-count-header"}}
                }

                for key, value in pairs(surfaces) do
                    if value.total > 0 then
                        table.insert(bonus.texts, {"radar-satellites.satellite-count-bonus", key, key:sub(1,1):upper()..key:sub(2), value.total})
                    end
                end

                remote.call("custom-bonus-gui", "set", pod.force, bonus)
            end

            local x = S.next_x
            local y = S.next_y

            pod.cargo_pod_origin.surface.create_entity(
                {
                    name = "satellite-receiver",
                    position = {x=x*32, y=y*32},
                    force = pod.force
                }
            )

            if y == 0 and S.next_a == 4 then
                S.radius = S.radius + 10
                S.next_x = S.radius
                S.next_a = 0
                return
            end
            

            if S.next_a == 0 then
                y = y + 1
                x = math.floor(math.sqrt(S.radius*S.radius - y*y))
                
                if y > x then
                    y = y - 1
                    x = S.next_x
                    S.next_a = S.next_a + 1

                end
                
            end

            if S.next_a == 1 then
                x = x - 1
                y = math.floor(math.sqrt(S.radius*S.radius - x*x))
                
                if math.abs(x) > y then
                    x = x + 1
                    y = S.next_y
                    S.next_a = S.next_a + 1

                end

            end

            if S.next_a == 2 then
                y = y - 1
                x = -math.floor(math.sqrt(S.radius*S.radius - y*y))
                
                if math.abs(y) > math.abs(x) then
                    y = y + 1
                    x = S.next_x
                    S.next_a = S.next_a + 1

                end

            end

            if S.next_a == 3 then
                x = x + 1
                y = -math.floor(math.sqrt(S.radius*S.radius - x*x))
                
                if x > math.abs(y) then
                    x = x - 1
                    y = S.next_y
                    S.next_a = S.next_a + 1

                end

            end

            if S.next_a == 4 then
                y = y + 1

                if y == 0 then
                    S.radius = S.radius + 10
                    S.next_x = S.radius
                    S.next_a = 0
                    return
                end

                x = math.floor(math.sqrt(S.radius*S.radius - y*y))
                
            end

            S.next_x = x
            S.next_y = y

        end
    end
)