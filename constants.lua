
-- Copyright (C) 2021 DBotThePony

-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
-- of the Software, and to permit persons to whom the Software is furnished to do so,
-- subject to the following conditions:

-- The above copyright notice and this permission notice shall be included in all copies
-- or substantial portions of the Software.

-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED,
-- INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR
-- PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE
-- FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
-- OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
-- DEALINGS IN THE SOFTWARE.

CONSTANTS = {
	BACKGROUND_COLOR = {40 / 255, 40 / 255, 40 / 255},
	SHIELD_COLOR = {243 / 255, 236 / 255, 53 / 255},
	SHIELD_COLOR_VISUAL = {1, 0, 0},
	SHIELD_RADIUS_COLOR = {r = 243, g = 236, b = 53, a = 1},
	SHIELD_BUFF_COLOR = {92 / 255, 143 / 255, 247 / 255},

	BAR_HEIGHT = 0.15,
}

CONSTANTS.SHIELD_RADIUS_COLOR = {243 / 255, 236 / 255, 53 / 255, 15 / 255}
CONSTANTS.SHIELD_RADIUS_COLOR[1] = CONSTANTS.SHIELD_RADIUS_COLOR[1] * CONSTANTS.SHIELD_RADIUS_COLOR[4]
CONSTANTS.SHIELD_RADIUS_COLOR[2] = CONSTANTS.SHIELD_RADIUS_COLOR[2] * CONSTANTS.SHIELD_RADIUS_COLOR[4]
CONSTANTS.SHIELD_RADIUS_COLOR[3] = CONSTANTS.SHIELD_RADIUS_COLOR[3] * CONSTANTS.SHIELD_RADIUS_COLOR[4]

CONSTANTS.VISUAL_DAMAGE_BAR_SHRINK_SPEED = 0.01
CONSTANTS.VISUAL_DAMAGE_BAR_WAIT_TICKS = 30
CONSTANTS.VISUAL_DAMAGE_BAR_WAIT_TICKS_MAX = 90

CONSTANTS.GENERATORS = {
	'shield-generators-generator',
	'shield-generators-generator-advanced',
	'shield-generators-generator-elite',
	'shield-generators-generator-ultimate',
}


CONSTANTS.TURRET_SHIELD_CAPACITY_RESEARCH = {
	{15, {}, 100, 30},
	{25, {{'military-3', false}}, 150, 30},

	{35, {{'utility-science-pack', true}}, 400, 45},
	{45, {{'military-4', false}}, 500, 45},
}

CONSTANTS.SUPERCONDUCTING_PERCENT = settings.startup['shield-generators-superconducting-percent'].value / 100.0

CONSTANTS.TURRET_SHIELD_INPUT_RESEARCH = {
	{25, {}, 250, 30},
	{35, {{'military-3', false}}, 350, 45},

	{45, {{'utility-science-pack', true}}, 500, 45},
	{45, {{'military-4', false}}, 675, 45},
	{45, {}, 800, 45},

	{65, {{'space-science-pack', true}}, 1500, 60}, -- final level
}

CONSTANTS.SELF_GENERATORS = {
	'shield-generators-interface-0'
}

for i, data in ipairs(CONSTANTS.TURRET_SHIELD_INPUT_RESEARCH) do
	table.insert(CONSTANTS.SELF_GENERATORS, 'shield-generators-interface-' .. i)
end

CONSTANTS.TURRET_SHIELD_SPEED_RESEARCH = {
	{25, {}, 300, 30},
	{45, {{'military-3', false}}, 400, 30},

	{55, {{'utility-science-pack', true}}, 500, 45},
	{65, {{'military-4', false}}, 600, 45},

	{85, {{'space-science-pack', true}}, 1000, 60}, -- final level
}

CONSTANTS.SHIELD_SPEED_RESEARCH = {
	{15, {}, 200, 30},
	{25, {}, 300, 30},
	{35, {{'military-3', false}}, 400, 30},
	{35, {}, 500, 30},

	{45, {{'utility-science-pack', true}}, 600, 45},
	{45, {}, 700, 60},
	{55, {{'military-4', false}}, 800, 75},
	{55, {}, 900, 75},

	{65, {{'space-science-pack', true}}, 2000, 90},
}

CONSTANTS.TURRET_SHIELD_SPEED_RESEARCH_MAPPING = {}
CONSTANTS.TURRET_SHIELD_INPUT_RESEARCH_MAPPING = {}
CONSTANTS.TURRET_SHIELD_CAPACITY_RESEARCH_MAPPING = {}
CONSTANTS.PROVIDER_SHIELD_SPEED_RESEARCH_MAPPING = {}

for i, data in ipairs(CONSTANTS.SHIELD_SPEED_RESEARCH) do
	CONSTANTS.PROVIDER_SHIELD_SPEED_RESEARCH_MAPPING['shield-generators-provider-shield-speed-' .. i] = data[1]
end

for i, data in ipairs(CONSTANTS.TURRET_SHIELD_SPEED_RESEARCH) do
	CONSTANTS.TURRET_SHIELD_SPEED_RESEARCH_MAPPING['shield-generators-turret-shield-speed-' .. i] = data[1]
end

for i in ipairs(CONSTANTS.TURRET_SHIELD_INPUT_RESEARCH) do
	CONSTANTS.TURRET_SHIELD_INPUT_RESEARCH_MAPPING['shield-generators-turret-shield-input-' .. i] = true
end

for i, data in ipairs(CONSTANTS.TURRET_SHIELD_CAPACITY_RESEARCH) do
	CONSTANTS.TURRET_SHIELD_CAPACITY_RESEARCH_MAPPING['shield-generators-turret-shield-capacity-' .. i] = data[1]
end

-- lookup hash table
CONSTANTS.allowed_types = {}

CONSTANTS.allowed_types_self = {
	['turret'] = true,
	['ammo-turret'] = true,
	['electric-turret'] = true,
	['fluid-turret'] = true,
	['artillery-turret'] = true,
}

CONSTANTS.filter_types_self = {}

for protoname in pairs(CONSTANTS.allowed_types_self) do
	table.insert(CONSTANTS.filter_types_self, {
		filter = 'type',
		type = protoname
	})
end

CONSTANTS._allowed_types_self = {}

-- array to pass to find_entities_filtered and to build hash above
CONSTANTS._allowed_types = {
	-- space age
	'agricultural-tower',
	'asteroid-collector',
	'cargo-bay',
	'lightning-attractor',
	'space-platform-hub',
	'thruster',

	-- vanilla
	'boiler',
	'beacon',
	'accumulator',
	'burner-generator',
	'assembling-machine',
	'rocket-silo',
	'furnace',
	-- 'electric-energy-interface', -- porbably, interfaces are not good for this
	'electric-pole',
	'gate',
	'generator',
	'heat-pipe',
	-- 'heat-interface', -- porbably, interfaces are not good for this
	'inserter',
	'lab',
	'lamp',
	-- 'land-mine', -- i think no
	'linked-container',
	'market',
	'mining-drill',
	'offshore-pump',
	'pipe',
	'infinity-pipe', -- editor stuff
	'pipe-to-ground',
	'power-switch',
	'programmable-speaker',
	'pump',
	'radar',
	'curved-rail',
	'straight-rail',
	'rail-chain-signal',
	'rail-signal',
	'reactor',
	'roboport',
	'solar-panel',
	'storage-tank',
	'train-stop',
	'loader-1x1',
	'loader',
	'splitter',
	'transport-belt',
	'underground-belt',

	-- turrets have their own shield, but if we build shield protector near them
	-- protect them too
	'turret',
	'artillery-turret',
	'ammo-turret',
	'electric-turret',
	'fluid-turret',

	'wall',

	-- logic entities
	'arithmetic-combinator',
	'decider-combinator',
	'constant-combinator',

	-- chests
	'container',
	'logistic-container',
	'infinity-container', -- editor specific
}

CONSTANTS.blacklist = {}
CONSTANTS.self_blacklist = {}

CONSTANTS._blacklist = {
	'tf-pole', -- tidy factory pole
}

CONSTANTS._self_blacklist = {
	'chcs-heliostat-mirror', -- solar panel from solar laser
}

CONSTANTS.filter_types = {}

for i, _type in ipairs(CONSTANTS._allowed_types) do
	CONSTANTS.allowed_types[_type] = true

	table.insert(CONSTANTS.filter_types, {
		filter = 'type',
		type = _type
	})
end

for _, provider in ipairs(CONSTANTS.GENERATORS) do
	table.insert(CONSTANTS.filter_types, {
		filter = 'name',
		name = provider
	})
end

for i, _type in ipairs(CONSTANTS._blacklist) do
	CONSTANTS.blacklist[_type] = true
end

for i, _type in ipairs(CONSTANTS._self_blacklist) do
	CONSTANTS.self_blacklist[_type] = true
end

for _type in pairs(CONSTANTS.allowed_types_self) do
	table.insert(CONSTANTS._allowed_types_self, _type)
end

return CONSTANTS
