
local function make_modifiers(base, min, max)
	min = min or -math.huge
	max = max or math.huge
	assert(max > min, 'min is bigger or equal than max')

	return {
		base_additions = {},
		base_multiplications = {},
		total_multiplications = {},
		base = base,
		computed = base,
		min = min,
		max = max,
	}
end

return function()
	storage.self_shield_forces = {}
	storage.self_shield_hitpoints_per_tick = {}
	storage.self_shield_max_health = {}
	storage.self_shield_energy_capacity = {}

	storage.provider_shield_hitpoints_per_tick = {}
	storage.provider_shield_max_health = {}
	storage.provider_shield_energy_capacity = {}

	local self_hitpoints_per_tick = settings.global['shield-generators-hitpoints-base-rate-turret'].value / 60
	local self_max_health_base = settings.global['shield-generators-self-multiplier'].value / 100.0
	local self_shield_energy_capacity_base = settings.global['shield-generators-turret-charge-base-capacity'].value

	local provider_shield_hitpoints_per_tick_base = settings.global['shield-generators-hitpoints-base-rate-provider'].value / 60
	local provider_shield_max_health_base = settings.global['shield-generators-multiplier'].value / 100.0
	local provider_shield_energy_capacity_base = settings.global['shield-generators-provider-capacity'].value

	-- all tables are populated manually, because in future structure might change, but migration should
	-- stay intact on what structures it produce (so potential future migrations will migrate this structure)
	for _, force in pairs(game.forces) do
		do
			local tech = force.technologies['shield-generators-turret-shields-basics']

			if tech and tech.researched then
				storage.self_shield_forces[force.name] = {['shield-generators'] = true}
			end
		end

		for name, value in pairs(CONSTANTS.TURRET_SHIELD_SPEED_RESEARCH_MAPPING) do
			local tech = force.technologies[name]

			if tech and tech.researched then
				storage.self_shield_hitpoints_per_tick[force.name] = storage.self_shield_hitpoints_per_tick[force.name] or make_modifiers(self_hitpoints_per_tick, 0.1)
				storage.self_shield_hitpoints_per_tick[force.name].base_multiplications[name] = value / 100
			end
		end

		for name, value in pairs(CONSTANTS.TURRET_SHIELD_CAPACITY_RESEARCH_MAPPING) do
			local tech = force.technologies[name]

			if tech and tech.researched then
				storage.self_shield_energy_capacity[force.name] = storage.self_shield_energy_capacity[force.name] or make_modifiers(self_shield_energy_capacity_base, 0.01)
				storage.self_shield_energy_capacity[force.name].base_multiplications[name] = value / 100
			end
		end

		for name, value in pairs(CONSTANTS.PROVIDER_SHIELD_SPEED_RESEARCH_MAPPING) do
			local tech = force.technologies[name]

			if tech and tech.researched then
				storage.provider_shield_hitpoints_per_tick[force.name] = storage.provider_shield_hitpoints_per_tick[force.name] or make_modifiers(provider_shield_hitpoints_per_tick_base, 0.1)
				storage.provider_shield_hitpoints_per_tick[force.name].base_multiplications[name] = value / 100
			end
		end

		do
			local tech = force.technologies['shield-generators-superconducting-shields']

			if tech and tech.researched then
				storage.provider_shield_max_health[force.name] = storage.provider_shield_max_health[force.name] or make_modifiers(provider_shield_max_health_base, 0.01)
				storage.provider_shield_max_health[force.name].base_multiplications['shield-generators-superconducting-shields'] = CONSTANTS.SUPERCONDUCTING_PERCENT
			end
		end
	end
end
