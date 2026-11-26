
local CONSTANTS = CONSTANTS
local api = api

local self_shield_forces
local self_shield_hitpoints_per_tick
local self_shield_max_health
local self_shield_energy_capacity

local provider_shield_hitpoints_per_tick
local provider_shield_max_health

local self_hitpoints_per_tick = 1
local self_max_health_base = 1
local self_shield_energy_capacity_base = 1

local provider_shield_hitpoints_per_tick_base = 1
local provider_shield_max_health_base = 1
local provider_shield_energy_capacity_base = 1

on_init_globals(function()
	storage.self_shield_forces = {}
	storage.self_shield_hitpoints_per_tick = {}
	storage.self_shield_max_health = {}
	storage.self_shield_energy_capacity = {}

	storage.provider_shield_hitpoints_per_tick = {}
	storage.provider_shield_max_health = {}
	storage.provider_shield_energy_capacity = {}
end)

on_setup_globals(function()
	self_shield_forces = assert(storage.self_shield_forces)
	self_shield_hitpoints_per_tick = assert(storage.self_shield_hitpoints_per_tick)
	self_shield_max_health = assert(storage.self_shield_max_health)
	self_shield_energy_capacity = assert(storage.self_shield_energy_capacity)

	provider_shield_hitpoints_per_tick = assert(storage.provider_shield_hitpoints_per_tick)
	provider_shield_max_health = assert(storage.provider_shield_max_health)
	provider_shield_energy_capacity = assert(storage.provider_shield_energy_capacity)

	for _, modifiers in pairs(self_shield_hitpoints_per_tick) do
		modifier_list.reattach(modifiers)
	end

	for force, modifiers in pairs(self_shield_max_health) do
		local force = assert(game.forces[force], 'force ' .. force .. ' is missing, and was not cleaned up during script.on_configuration_changed or on_force_merging')
		modifier_list.reattach(modifiers, function(new_value) refresh_self_shield_health(force, new_value) end)
	end

	for force, modifiers in pairs(self_shield_energy_capacity) do
		local force = assert(game.forces[force], 'force ' .. force .. ' is missing, and was not cleaned up during script.on_configuration_changed or on_force_merging')
		modifier_list.reattach(modifiers):listen(function(new_value) refresh_self_shields(force) end)
	end

	for _, modifiers in pairs(provider_shield_hitpoints_per_tick) do
		modifier_list.reattach(modifiers)
	end

	for force, modifiers in pairs(provider_shield_max_health) do
		local force = assert(game.forces[force], 'force ' .. force .. ' is missing, and was not cleaned up during script.on_configuration_changed or on_force_merging')
		modifier_list.reattach(modifiers):listen(function(new_value) refresh_provider_shields_max_health(force) end)
	end

	for force, modifiers in pairs(provider_shield_energy_capacity) do
		local force = assert(game.forces[force], 'force ' .. force .. ' is missing, and was not cleaned up during script.on_configuration_changed or on_force_merging')
		modifier_list.reattach(modifiers):listen(function(new_value) refresh_provider_shields_energy_capacity(force) end)
	end

	self_hitpoints_per_tick = settings.global['shield-generators-hitpoints-base-rate-turret'].value / 60
	self_max_health_base = settings.global['shield-generators-self-multiplier'].value / 100.0
	self_shield_energy_capacity_base = settings.global['shield-generators-turret-charge-base-capacity'].value

	provider_shield_hitpoints_per_tick_base = settings.global['shield-generators-hitpoints-base-rate-provider'].value / 60
	provider_shield_max_health_base = settings.global['shield-generators-multiplier'].value / 100.0
	provider_shield_energy_capacity_base = settings.global['shield-generators-provider-capacity'].value
end)

on_config_changed(function()
	-- migrations don't recalculate modifiers by themselves
	for _, modifiers in pairs(self_shield_hitpoints_per_tick) do modifiers:recalculate() end
	for _, modifiers in pairs(self_shield_max_health) do modifiers:recalculate() end
	for _, modifiers in pairs(self_shield_energy_capacity) do modifiers:recalculate() end
	for _, modifiers in pairs(provider_shield_hitpoints_per_tick) do modifiers:recalculate() end
	for _, modifiers in pairs(provider_shield_max_health) do modifiers:recalculate() end
	for _, modifiers in pairs(provider_shield_energy_capacity) do modifiers:recalculate() end
end)

script_hook(defines.events.on_force_reset, function(event)
	self_shield_hitpoints_per_tick[event.force.name] = nil
	self_shield_max_health[event.force.name] = nil
	self_shield_energy_capacity[event.force.name] = nil
	provider_shield_hitpoints_per_tick[event.force.name] = nil
	provider_shield_max_health[event.force.name] = nil
	provider_shield_energy_capacity[event.force.name] = nil
end)

script_hook(defines.events.on_force_created, function(event)
	self_shield_hitpoints_per_tick[event.force.name] = nil
	self_shield_max_health[event.force.name] = nil
	self_shield_energy_capacity[event.force.name] = nil
	provider_shield_hitpoints_per_tick[event.force.name] = nil
	provider_shield_max_health[event.force.name] = nil
	provider_shield_energy_capacity[event.force.name] = nil
end)

script_hook(defines.events.on_forces_merging, function(event)
	self_shield_hitpoints_per_tick[event.source.name] = nil
	self_shield_max_health[event.source.name] = nil
	self_shield_energy_capacity[event.source.name] = nil
	provider_shield_hitpoints_per_tick[event.source.name] = nil
	provider_shield_max_health[event.source.name] = nil
	provider_shield_energy_capacity[event.source.name] = nil
end)

local function cleanup_missing_forces(modifiers)
	local to_remove = {}

	for name in pairs(modifiers) do
		if not game.forces[name] then
			table.insert(to_remove, name)
		end
	end

	for _, name in ipairs(to_remove) do
		modifiers[name] = nil
	end
end

on_config_changed(function()
	cleanup_missing_forces(self_shield_hitpoints_per_tick)
	cleanup_missing_forces(self_shield_max_health)
	cleanup_missing_forces(self_shield_energy_capacity)
	cleanup_missing_forces(provider_shield_hitpoints_per_tick)
	cleanup_missing_forces(provider_shield_max_health)
	cleanup_missing_forces(provider_shield_energy_capacity)
end)

script_hook(defines.events.on_runtime_mod_setting_changed, function(event)
	if event.setting == 'shield-generators-hitpoints-base-rate-turret' then
		self_hitpoints_per_tick = settings.global['shield-generators-hitpoints-base-rate-turret'].value / 60

		for _, modifiers in pairs(self_shield_hitpoints_per_tick) do
			modifiers:set_base(self_hitpoints_per_tick)
		end
	end

	if event.setting == 'shield-generators-self-multiplier' then
		self_max_health_base = settings.global['shield-generators-self-multiplier'].value / 100.0

		for _, modifiers in pairs(self_shield_max_health) do
			modifiers:set_base(self_max_health_base)
		end
	end

	if event.setting == 'shield-generators-multiplier' then
		provider_shield_max_health_base = settings.global['shield-generators-multiplier'].value / 100.0

		for _, modifiers in pairs(provider_shield_max_health) do
			modifiers:set_base(provider_shield_max_health_base)
		end
	end

	if event.setting == 'shield-generators-turret-charge-base-capacity' then
		self_shield_energy_capacity_base = settings.global['shield-generators-turret-charge-base-capacity'].value

		for _, modifiers in pairs(self_shield_energy_capacity) do
			modifiers:set_base(self_shield_energy_capacity_base)
		end
	end

	if event.setting == 'shield-generators-hitpoints-base-rate-provider' then
		provider_shield_hitpoints_per_tick_base = settings.global['shield-generators-hitpoints-base-rate-provider'].value / 60

		for _, modifiers in pairs(provider_shield_hitpoints_per_tick) do
			modifiers:set_base(provider_shield_hitpoints_per_tick_base)
		end
	end

	if event.setting == 'shield-generators-provider-capacity' then
		provider_shield_energy_capacity_base = settings.global['shield-generators-provider-capacity'].value

		for _, modifiers in pairs(provider_shield_energy_capacity) do
			modifiers:set_base(provider_shield_energy_capacity_base)
		end
	end
end)

-- returns: whenever force got self shields (false means force already had self shields available)
function api.enable_self_shields(force, label)
	if type(label) ~= 'string' then
		error('Label should be a string, ' .. type(label) .. ' given')
	end

	local force_data = self_shield_forces[force.name]
	local first = false

	if not force_data then
		force_data = {}
		self_shield_forces[force.name] = force_data
	end

	if not force_data[label] then
		first = next(force_data) == nil
		force_data[label] = true

		if first then
			for _, surface in pairs(game.surfaces) do
				local found = surface.find_entities_filtered({
					force = force,
					type = CONSTANTS._allowed_types_self,
				})

				local tick = assert(game.tick)

				for i, ent in ipairs(found) do
					create_self_shield(ent, tick)
				end
			end
		end
	end

	return first
end

-- returns: whenever force have lost self shields
-- (false means force continues to have self shields available due to other label still present)
function api.disable_self_shields(force, label)
	if type(label) ~= 'string' then
		error('Label should be a string, ' .. type(label) .. ' given')
	end

	local force_data = self_shield_forces[force.name]

	if not force_data then
		return false
	end

	if force_data[label] then
		force_data[label] = nil

		if next(force_data) == nil then
			self_shield_forces[force.name] = nil

			for _, surface in pairs(game.surfaces) do
				local found = surface.find_entities_filtered({
					force = force,
					type = CONSTANTS._allowed_types_self,
				})

				local tick = assert(game.tick)

				for i, ent in ipairs(found) do
					destroy_shield(ent.unit_number, tick)
				end
			end

			return true
		end
	end

	return false
end

function api.self_shield_labels(force)
	local data = {}
	local get = self_shield_forces[force.name]

	if get then
		for k in pairs(get) do
			data[#data + 1] = k
		end
	end

	return data
end

function api.self_shield_hitpoints_per_tick(force)
	local modifier = self_shield_hitpoints_per_tick[force.name]
	return modifier and modifier.computed or self_hitpoints_per_tick
end

function api.self_shield_max_health(force)
	local modifier = self_shield_max_health[force.name]
	return modifier and modifier.computed or self_max_health_base
end

function api.self_shield_energy_capacity(force)
	local modifier = self_shield_energy_capacity[force.name]
	return modifier and modifier.computed or self_shield_energy_capacity_base
end

function api.provider_shield_hitpoints_per_tick(force)
	local modifier = provider_shield_hitpoints_per_tick[force.name]
	return modifier and modifier.computed or provider_shield_hitpoints_per_tick_base
end

function api.provider_shield_max_health(force)
	local modifier = provider_shield_hitpoints_per_tick[force.name]
	return modifier and modifier.computed or provider_shield_max_health_base
end

function api.provider_shield_energy_capacity(force)
	local modifier = provider_shield_energy_capacity[force.name]
	return modifier and modifier.computed or provider_shield_energy_capacity_base
end

local function make_modifier_api(target, base)
	local function call(force_obj, create, name, ...)
		local modifiers = storage[target]
		local force = force_obj.name
		local modifier = modifiers[force]

		if not modifier and create then
			modifier = base(force_obj)
			modifiers[force] = modifier
		end

		if modifier then
			local changes = modifier[name](modifier, ...)

			if changes and not create and modifier:is_empty() then
				modifiers[force] = nil
			end

			return changes
		end

		return false
	end

	api[target .. '_add_base_addition'] = function(force, label, value)
		return call(force, true, 'add_base_addition', label, value)
	end

	api[target .. '_add_base_multiplication'] = function(force, label, value)
		return call(force, true, 'add_base_multiplication', label, value)
	end

	api[target .. '_add_total_multiplication'] = function(force, label, value)
		return call(force, true, 'add_total_multiplication', label, value)
	end

	api[target .. '_update_base_addition'] = function(force, label, value)
		return call(force, false, 'update_base_addition', label, value)
	end

	api[target .. '_update_base_multiplication'] = function(force, label, value)
		return call(force, false, 'update_base_multiplication', label, value)
	end

	api[target .. '_update_total_multiplication'] = function(force, label, value)
		return call(force, false, 'update_total_multiplication', label, value)
	end

	api[target .. '_remove_base_addition'] = function(force, label)
		return call(force, false, 'remove_base_addition', label)
	end

	api[target .. '_remove_base_multiplication'] = function(force, label)
		return call(force, false, 'remove_base_multiplication', label)
	end

	api[target .. '_remove_total_multiplication'] = function(force, label)
		return call(force, false, 'remove_total_multiplication', label)
	end
end

make_modifier_api('self_shield_hitpoints_per_tick', function(force)
	return modifier_list.create(self_hitpoints_per_tick, 0.1)
end)

make_modifier_api('self_shield_max_health', function(force)
	return modifier_list.create(self_max_health_base, 0.01):listen(function(new_value) refresh_self_shield_health(force, new_value) end)
end)

make_modifier_api('self_shield_energy_capacity', function(force)
	return modifier_list.create(self_shield_energy_capacity_base, 0.01):listen(function(new_value) refresh_self_shields(force) end)
end)

make_modifier_api('provider_shield_hitpoints_per_tick', function(force)
	return modifier_list.create(provider_shield_hitpoints_per_tick_base, 0.1)
end)

make_modifier_api('provider_shield_max_health', function(force)
	return modifier_list.create(provider_shield_hitpoints_per_tick_base, 0.01):listen(function(new_value) refresh_provider_shields_max_health(force) end)
end)

make_modifier_api('provider_shield_energy_capacity', function(force)
	return modifier_list.create(provider_shield_energy_capacity_base, 0.01):listen(function(new_value) refresh_provider_shields_energy_capacity(force) end)
end)

remote.add_interface('shield-generators', api)
require('__shield-generators__/src/runtime/api_derative')(api)
