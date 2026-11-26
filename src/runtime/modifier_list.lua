
local math_min = math.min
local math_max = math.max

modifier_list = {}

local function makemt()
	return {
		__index = modifier_list,
		listeners = {} -- Wube, why you make me do this?
		-- why i can't just have nice things and write functions
		-- directly into base table, and restore them during `on_load`?
	}
end

function modifier_list.create(base, min, max)
	min = min or -math.huge
	max = max or math.huge
	assert(max > min, 'min is bigger or equal than max')

	return setmetatable({
		base_additions = {},
		base_multiplications = {},
		total_multiplications = {},
		base = base,
		computed = base,
		min = min,
		max = max,
	}, makemt())
end

function modifier_list.reattach(self, ...)
	if getmetatable(self) ~= nil then return end
	local self = setmetatable(self, makemt())

	for i = 1, select('#', ...) do
		self:listen(select(i, ...))
	end

	return self
end

function modifier_list:is_empty()
	return next(self.base_additions) == nil and next(self.base_multiplications) == nil and next(self.total_multiplications) == nil
end

function modifier_list:set_base(value)
	if self.base ~= value then
		self.base = value
		self:recalculate()
	end
end

function modifier_list:listen(fn)
	if type(fn) ~= 'function' then
		error('function expected, got ' .. type(fn), 2)
	end

	table.insert(getmetatable(self).listeners, fn)
	return self
end

-- a = base + base_addition0 + base_addition1 + ... + base_additionN
-- b = base * (base_multiplication0 + base_multiplication1 + ... + base_multiplicationN)
-- c = total_multiplier0 * total_multiplier1 * ... * total_multiplierN
-- result = (a + b) * c
function modifier_list:recalculate()
	local computed = self.base

	for _, v in pairs(self.base_additions) do
		computed = computed + v
	end

	local base_multiplier = 0

	for _, v in pairs(self.base_multiplications) do
		base_multiplier = base_multiplier + v
	end

	computed = computed + self.base * base_multiplier

	local total_multiplier = 1

	for _, v in pairs(self.total_multiplications) do
		total_multiplier = total_multiplier * v
	end

	computed = math_min(math_max(computed * total_multiplier, self.min), self.max)

	if self.computed ~= computed then
		local old = self.computed
		self.computed = computed

		for _, fn in ipairs(getmetatable(self).listeners) do
			fn(computed, old)
		end
	end

	return computed
end

local function check_args0(label)
	if type(label) ~= 'string' then
		error('Label should be a string, ' .. type(label) .. ' given', 2)
	end
end

local function check_args(label, value)
	if type(label) ~= 'string' then
		error('Label should be a string, ' .. type(label) .. ' given', 2)
	end

	if type(value) ~= 'number' then
		error('Value should be a number, ' .. type(value) .. ' given', 2)
	end
end

function modifier_list:add_base_addition(label, value)
	check_args(label, value)

	if self.base_additions[label] ~= value then
		self.base_additions[label] = value
		self:recalculate()
		return true
	end

	return false
end

function modifier_list:add_base_multiplication(label, value)
	check_args(label, value)

	if self.base_multiplications[label] ~= value then
		self.base_multiplications[label] = value
		self:recalculate()
		return true
	end

	return false
end

function modifier_list:add_total_multiplication(label, value)
	check_args(label, value)

	if self.total_multiplications[label] ~= value then
		self.total_multiplications[label] = value
		self:recalculate()
		return true
	end

	return false
end

function modifier_list:update_base_addition(label, value)
	check_args(label, value)

	if self.base_additions[label] and self.base_additions[label] ~= value then
		self.base_additions[label] = value
		self:recalculate()
		return true
	end

	return false
end

function modifier_list:update_base_multiplication(label, value)
	check_args(label, value)

	if self.base_multiplications[label] and self.base_multiplications[label] ~= value then
		self.base_multiplications[label] = value
		self:recalculate()
		return true
	end

	return false
end

function modifier_list:update_total_multiplication(label, value)
	check_args(label, value)

	if self.total_multiplications[label] and self.total_multiplications[label] ~= value then
		self.total_multiplications[label] = value
		self:recalculate()
		return true
	end

	return false
end

function modifier_list:remove_base_addition(label)
	check_args0(label)

	if self.base_additions[label] then
		self.base_additions[label] = nil
		self:recalculate()
		return true
	end

	return false
end

function modifier_list:remove_base_multiplication(label)
	check_args0(label)

	if self.base_multiplications[label] then
		self.base_multiplications[label] = nil
		self:recalculate()
		return true
	end

	return false
end

function modifier_list:remove_total_multiplication(label)
	check_args0(label)

	if self.total_multiplications[label] then
		self.total_multiplications[label] = nil
		self:recalculate()
		return true
	end

	return false
end
