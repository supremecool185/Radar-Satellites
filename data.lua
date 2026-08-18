data:extend{
    {
        type = "technology",
        name = "radar-satellites",
        icon = "__base__/graphics/icons/satellite.png",
        unit = {
            count = 1000,
            time = 30,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        },
        prerequisites = {
            "space-science-pack",
            "utility-science-pack"
        },
        effects = {
            {
                type = "unlock-recipe",
                recipe = "radar-satellite"
            }
        }
    },
    {
        type = "item",
        icon = "__base__/graphics/icons/satellite.png",
        name = "radar-satellite",
        order = "d[rocket-parts]-e[radar-satellite]",
        send_to_orbit_mode = "automated",
        stack_size = 1,
        subgroup = "space-related",
        weight = 1000000
    },
    {
        type = "recipe",
        name = "radar-satellite",
        categories = { "crafting" },
        enabled = false,
        energy_required = 5,
        ingredients = {
            {type = "item", name = "low-density-structure", amount = 50},
            {type = "item", name = "solar-panel", amount = 20},
            {type = "item", name = "accumulator", amount = 20},
            {type = "item", name = "radar", amount = 5},
            {type = "item", name = "processing-unit", amount = 50},
            {type = "item", name = "rocket-fuel", amount = 50}
        },
        requester_paste_multiplier = 1,
        results = {
            {type = "item", name = "radar-satellite", amount = 1}
        }
    },
    {
        type = "radar",
        name = "satellite-receiver",
        energy_usage = "10W",
        energy_per_nearby_scan = "9J",
        max_distance_of_nearby_sector_revealed = 5,
        energy_per_sector = "1000J",
        max_distance_of_sector_revealed = 200,
        energy_source = {
            type = "void"
        },
        is_military_target = false,
        collision_box = {{0,0}, {0,0}},
        selection_box = {{0,0}, {0,0}},
        selectable_in_game = false,
        hidden = true,
        max_health = 100000000,
        healing_per_tick = 100000000,
        collision_mask = { layers = {}}
    }
}

for key, value in pairs(data.raw.planet) do
    if value.lightning_properties ~= nil then
        table.insert(data.raw.planet[key].lightning_properties.exemption_rules, {
            type = "id",
            string = "satellite-receiver"
        })
    end
end

if settings.startup["radar-satellites-enable-scanning"].value == false then
    data.raw.radar["satellite-receiver"].max_distance_of_sector_revealed = 0
end