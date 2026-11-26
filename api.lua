
-- include this file in your mod like so:
-- local shield_generators = require('__shield-generators__/api')

local api = {}

-- returns: whenever force got self shields (false means force already had self shields available)
-- force is LuaForce
-- label is string of your choice
function api.enable_self_shields(force, label)
	return remote.call('shield-generators', 'enable_self_shields', force, label)
end

-- returns: whenever force have lost self shields
-- (false means force continues to have self shields available due to other label still present)
-- force is LuaForce
-- label is string of your choice
function api.disable_self_shields(force, label)
	return remote.call('shield-generators', 'disable_self_shields', force, label)
end

-- returns a table of labels
-- force is LuaForce
function api.self_shield_labels(force)
	return remote.call('shield-generators', 'self_shield_labels', force)
end

-- force is LuaForce
function api.self_shield_hitpoints_per_tick(force)
	return remote.call('shield-generators', 'self_shield_hitpoints_per_tick', force)
end

-- force is LuaForce
function api.self_shield_max_health(force)
	return remote.call('shield-generators', 'self_shield_max_health', force)
end

-- force is LuaForce
function api.self_shield_energy_capacity(force)
	return remote.call('shield-generators', 'self_shield_energy_capacity', force)
end

-- force is LuaForce
function api.provider_shield_hitpoints_per_tick(force)
	return remote.call('shield-generators', 'provider_shield_hitpoints_per_tick', force)
end

-- force is LuaForce
function api.provider_shield_max_health(force)
	return remote.call('shield-generators', 'provider_shield_max_health', force)
end

-- force is LuaForce
function api.provider_shield_energy_capacity(force)
	return remote.call('shield-generators', 'provider_shield_energy_capacity', force)
end

-- all functions defined return boolean indicating operation affected final modifier
-- (modifier list was modified in any way)
local function make_modifier_api(target)
	-- adds or replaces modifier with specified label
	local add_base = target .. '_add_base_addition'
	local add_base_mult = target .. '_add_base_multiplication'
	local add_total_mult = target .. '_add_total_multiplication'

	-- replaces modifier ONLY if already exists with specified label
	local update_base = target .. '_update_base_addition'
	local update_base_mult = target .. '_update_base_multiplication'
	local update_total_mult = target .. '_update_total_multiplication'

	-- removes modifier with specified label
	local remove_base = target .. '_remove_base_addition'
	local remove_base_mult = target .. '_remove_base_multiplication'
	local remove_total_mult = target .. '_remove_total_multiplication'

	api[add_base] = function(force, label, value)
		return remote.call('shield-generators', add_base, force, label, value)
	end

	api[add_base_mult] = function(force, label, value)
		return remote.call('shield-generators', add_base_mult, force, label, value)
	end

	api[add_total_mult] = function(force, label, value)
		return remote.call('shield-generators', add_total_mult, force, label, value)
	end

	api[update_base] = function(force, label, value)
		return remote.call('shield-generators', update_base, force, label, value)
	end

	api[update_base_mult] = function(force, label, value)
		return remote.call('shield-generators', update_base_mult, force, label, value)
	end

	api[update_total_mult] = function(force, label, value)
		return remote.call('shield-generators', update_total_mult, force, label, value)
	end

	api[remove_base] = function(force, label)
		return remote.call('shield-generators', remove_base, force, label)
	end

	api[remove_base_mult] = function(force, label)
		return remote.call('shield-generators', remove_base_mult, force, label)
	end

	api[remove_total_mult] = function(force, label)
		return remote.call('shield-generators', remove_total_mult, force, label)
	end
end

make_modifier_api('self_shield_hitpoints_per_tick') -- hp/tick of turret shields
make_modifier_api('self_shield_max_health') -- turret hp to shield hp of turret shields ratio
make_modifier_api('self_shield_energy_capacity') -- shield hp to battery capacity ratio
make_modifier_api('provider_shield_hitpoints_per_tick') -- hp/tick of shield providers
make_modifier_api('provider_shield_max_health') -- provider shield hp relative to shielded entity health (ratio)
make_modifier_api('provider_shield_energy_capacity') -- provider shield battery capacity

return api
