
return function(shield_generators)
	function shield_generators.switch_self_shields(force, label, is_enabled)
		if is_enabled then
			shield_generators.enable_self_shields(force, label)
		else
			shield_generators.disable_self_shields(force, label)
		end
	end
end
