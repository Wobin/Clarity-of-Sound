local Wwise = Wwise
local WwiseWorld = WwiseWorld
local pairs = pairs
local rawget = rawget
local setmetatable = setmetatable

local NO_STATE         = "none"
local LEFT_ATTACHMENT  = "left"
local RIGHT_ATTACHMENT = "right"
local COMPANION_SWITCH = ""

local IDLE_LOOP_CLASSES = {
	WieldedIdlingEffects            = true,
	ChainWeaponEffects              = true,
	DualWieldedIdlingEffects        = true,
	BurningMaulWieldedIdlingEffects = true,
}

local SPECIAL_LOOP_CLASSES = {
	ThunderHammerEffects = true,
	PowerWeaponEffects   = true,
}

local FX_HANDLER_FIELDS = {
	"_effect_templates_handler",
	"_player_effect_templates_handler",
	"_local_effect_templates_handler",
}

local shared = {
	reapplying = false,
}

-- ─────────────────────────────────────────────
-- Class helpers
-- ─────────────────────────────────────────────

local SoundPart = {}

SoundPart.__index = SoundPart

SoundPart.init = function(self, definition, router)
	return
end

SoundPart.reapply = function(self, batch)
	return
end

SoundPart.forget = function(self)
	return
end

local function define_class()
	local class = setmetatable({}, SoundPart)

	class.__index = class

	class.new = function(definition, router)
		local instance = setmetatable({ audible = true }, class)

		instance:init(definition, router)

		return instance
	end

	return class
end

local function class_group_for(groups, key)
	local class_group = groups[key]

	if not class_group then
		class_group = { members = {}, fallback = nil }
		groups[key] = class_group
	end

	return class_group
end

local function join_class_group(class_group, part, definition)
	class_group.members[definition.archetype] = part

	if definition.is_fallback then
		class_group.fallback = part
	end
end

local function local_class_member(class_group, default_part)
	local player_manager = Managers.player
	local player = player_manager and player_manager:local_player_safe(1)
	local archetype_name = player and player:archetype_name()

	return archetype_name and class_group.members[archetype_name] or class_group.fallback or default_part
end

local function register_events(part, definition, router)
	local events = definition.events
	local has_husk = definition.has_husk
	local router_events = router.events

	for i = 1, #events do
		local event_name = events[i]

		router_events[event_name] = part

		if has_husk then
			router_events[event_name .. "_husk"] = part
		end
	end
end

-- ─────────────────────────────────────────────
-- One-shot sounds
-- ─────────────────────────────────────────────

local OneShotSound = define_class()

OneShotSound.init = function(self, definition, router)
	register_events(self, definition, router)
end

OneShotSound.on_event = function(self, func, wwise_world, event_name, ...)
	if self.audible then
		return func(wwise_world, event_name, ...)
	end
end

-- ─────────────────────────────────────────────
-- Weapon loops
-- ─────────────────────────────────────────────

local function restart_idle_loop(script, attachment)
	if script:_looping_playing_id(attachment) then
		script:_stop_sfx_loop(true, attachment)
	end
end

local function restart_slot_script_loop(script)
	local class_name = script.__class_name

	if SPECIAL_LOOP_CLASSES[class_name] then
		if script._looping_playing_id then
			script._looping_stop_event_name = nil

			script:_stop_sfx_loop()
			script:_start_sfx_loop()
		end
	elseif IDLE_LOOP_CLASSES[class_name] then
		if script._current_looping_playing_ids then
			restart_idle_loop(script, LEFT_ATTACHMENT)
			restart_idle_loop(script, RIGHT_ATTACHMENT)
		else
			restart_idle_loop(script)
		end
	end
end

local function restart_weapon_loops()
	local player_manager = Managers.player
	local alive = rawget(_G, "ALIVE")

	if not player_manager or not alive then
		return
	end

	for _, player in pairs(player_manager:players()) do
		local unit = player.player_unit
		local extension = unit and alive[unit] and ScriptUnit.has_extension(unit, "visual_loadout_system")
		local slot_scripts = extension and extension._wieldable_slot_scripts

		if slot_scripts then
			for _, scripts in pairs(slot_scripts) do
				for i = 1, #scripts do
					restart_slot_script_loop(scripts[i])
				end
			end
		end
	end
end

local WeaponLoopSound = define_class()

WeaponLoopSound.init = function(self, definition, router)
	register_events(self, definition, router)
end

WeaponLoopSound.on_event = function(self, func, wwise_world, event_name, ...)
	if self.audible then
		return func(wwise_world, event_name, ...)
	end

	local playing_id, source_id = func(wwise_world, event_name, ...)

	if playing_id then
		WwiseWorld.stop_event(wwise_world, playing_id)
	end

	return playing_id, source_id
end

WeaponLoopSound.reapply = function(self, batch)
	if batch.weapon_loops_restarted then
		return
	end

	batch.weapon_loops_restarted = true

	restart_weapon_loops()
end

-- ─────────────────────────────────────────────
-- Ability loops
-- ─────────────────────────────────────────────

local AbilityLoopSound = define_class()

AbilityLoopSound.init = function(self, definition, router)
	self.start_event = definition.start_event
	self.stop_event = definition.stop_event
	self.wwise_world = nil
	self.playing = false

	router.events[self.start_event] = self
	router.events[self.stop_event] = self
end

AbilityLoopSound.on_event = function(self, func, wwise_world, event_name, ...)
	if event_name == self.stop_event then
		self.wwise_world = nil
		self.playing = false

		return func(wwise_world, event_name, ...)
	end

	local audible = self.audible

	self.wwise_world = wwise_world
	self.playing = audible

	if audible then
		return func(wwise_world, event_name, ...)
	end
end

AbilityLoopSound.reapply = function(self, batch)
	local wwise_world = self.wwise_world
	local audible = self.audible

	if not wwise_world or self.playing == audible then
		return
	end

	self.playing = audible

	shared.reapplying = true

	WwiseWorld.trigger_resource_event(wwise_world, audible and self.start_event or self.stop_event)

	shared.reapplying = false
end

AbilityLoopSound.forget = function(self)
	self.wwise_world = nil
	self.playing = false
end

-- ─────────────────────────────────────────────
-- Ability state tracker
-- ─────────────────────────────────────────────

local AbilityStateTracker = {}

AbilityStateTracker.__index = AbilityStateTracker

AbilityStateTracker.new = function(group, states, parameters)
	return setmetatable({
		group = group,
		states = states,
		parameters = parameters,
		requested_state = nil,
		applied_state = nil,
		requested_parameters = {},
		applied_parameters = {},
	}, AbilityStateTracker)
end

AbilityStateTracker.state_requested = function(self, state)
	local part = self.states[state]

	self.requested_state = state

	if part and part:silenced() then
		return true
	end

	self.applied_state = state

	return false
end

AbilityStateTracker.parameter_requested = function(self, part, name, value)
	self.requested_parameters[name] = value

	if value ~= 0 and part:silenced() then
		return true
	end

	self.applied_parameters[name] = value

	return false
end

AbilityStateTracker._reapply_state = function(self)
	local requested_state = self.requested_state

	if not requested_state then
		return
	end

	local part = self.states[requested_state]
	local applied_state = self.applied_state
	local target

	if part and part:silenced() then
		if applied_state == requested_state then
			target = NO_STATE
		end
	elseif applied_state ~= requested_state then
		target = requested_state
	end

	if target then
		self.applied_state = target

		shared.reapplying = true

		Wwise.set_state(self.group, target)

		shared.reapplying = false
	end
end

AbilityStateTracker._reapply_parameters = function(self)
	local parameters = self.parameters
	local applied_parameters = self.applied_parameters

	for name, requested_value in pairs(self.requested_parameters) do
		local target = requested_value

		if target ~= 0 and parameters[name]:silenced() then
			target = 0
		end

		if target ~= applied_parameters[name] then
			applied_parameters[name] = target

			shared.reapplying = true

			Wwise.set_parameter(name, target)

			shared.reapplying = false
		end
	end
end

AbilityStateTracker.reapply = function(self)
	self:_reapply_state()
	self:_reapply_parameters()
end

AbilityStateTracker.forget = function(self)
	local requested_parameters = self.requested_parameters
	local applied_parameters = self.applied_parameters

	self.requested_state = nil
	self.applied_state = nil

	for name in pairs(requested_parameters) do
		requested_parameters[name] = nil
		applied_parameters[name] = nil
	end
end

-- ─────────────────────────────────────────────
-- Ability states
-- ─────────────────────────────────────────────

local AbilityStateSound = define_class()

AbilityStateSound.init = function(self, definition, router)
	self.tracker = router.tracker

	router.states[definition.state] = self
end

AbilityStateSound.silenced = function(self)
	return not self.audible
end

AbilityStateSound.reapply = function(self, batch)
	self.tracker:reapply()
end

AbilityStateSound.forget = function(self)
	self.tracker:forget()
end

-- ─────────────────────────────────────────────
-- Class states
-- ─────────────────────────────────────────────

local ClassStateSound = define_class()

ClassStateSound.init = function(self, definition, router)
	local state = definition.state
	local parameter = definition.parameter
	local class_group = class_group_for(router.class_states, state)

	self.tracker = router.tracker
	self.class_group = class_group

	join_class_group(class_group, self, definition)

	if not router.states[state] then
		router.states[state] = self
	end

	if parameter and not router.parameters[parameter] then
		router.parameters[parameter] = self
	end
end

ClassStateSound.silenced = function(self)
	return not local_class_member(self.class_group, self).audible
end

ClassStateSound.reapply = function(self, batch)
	self.tracker:reapply()
end

ClassStateSound.forget = function(self)
	self.tracker:forget()
end

-- ─────────────────────────────────────────────
-- Class loops
-- ─────────────────────────────────────────────

local ClassLoopSound = define_class()

ClassLoopSound.init = function(self, definition, router)
	local start_event = definition.start_event
	local stop_event = definition.stop_event
	local class_group = class_group_for(router.class_loops, start_event)

	self.class_group = class_group

	join_class_group(class_group, self, definition)

	if not class_group.start_event then
		class_group.start_event = start_event
		class_group.stop_event = stop_event
		class_group.wwise_world = nil
		class_group.playing = false

		router.events[start_event] = self
		router.events[stop_event] = self
	end
end

ClassLoopSound.on_event = function(self, func, wwise_world, event_name, ...)
	local class_group = self.class_group

	if event_name == class_group.stop_event then
		class_group.wwise_world = nil
		class_group.playing = false

		return func(wwise_world, event_name, ...)
	end

	local audible = local_class_member(class_group, self).audible

	class_group.wwise_world = wwise_world
	class_group.playing = audible

	if audible then
		return func(wwise_world, event_name, ...)
	end
end

ClassLoopSound.reapply = function(self, batch)
	local class_group = self.class_group
	local wwise_world = class_group.wwise_world
	local audible = local_class_member(class_group, self).audible

	if not wwise_world or class_group.playing == audible then
		return
	end

	class_group.playing = audible

	shared.reapplying = true

	WwiseWorld.trigger_resource_event(wwise_world, audible and class_group.start_event or class_group.stop_event)

	shared.reapplying = false
end

ClassLoopSound.forget = function(self)
	local class_group = self.class_group

	class_group.wwise_world = nil
	class_group.playing = false
end

-- ─────────────────────────────────────────────
-- Companion loops
-- ─────────────────────────────────────────────

local CompanionLoopSound = define_class()

CompanionLoopSound.init = function(self, definition, router)
	self.effect_template = definition.effect_template
	self.sound_alias = definition.sound_alias

	register_events(self, definition, router)
end

CompanionLoopSound.on_event = function(self, func, wwise_world, event_name, ...)
	if self.audible then
		return func(wwise_world, event_name, ...)
	end
end

CompanionLoopSound._reapply_effect = function(self, template_data, alive)
	local source_id = template_data.source_id
	local wwise_world = template_data.wwise_world
	local playing_id = template_data.playing_id

	if not source_id or not wwise_world then
		return
	end

	if self.audible then
		local unit = template_data.unit

		if not playing_id and unit and alive[unit] then
			local CompanionVisualLoadout = require("scripts/utilities/companion_visual_loadout")

			template_data.playing_id = CompanionVisualLoadout.trigger_gear_sound(unit, source_id, self.sound_alias, COMPANION_SWITCH)
		end
	elseif playing_id then
		WwiseWorld.stop_event(wwise_world, playing_id)

		template_data.playing_id = nil
	end
end

CompanionLoopSound.reapply = function(self, batch)
	local state_managers = Managers.state
	local extension_manager = state_managers and state_managers.extension
	local alive = rawget(_G, "ALIVE")

	if not extension_manager or not alive then
		return
	end

	local fx_system = extension_manager:system("fx_system")

	if not fx_system then
		return
	end

	local effect_template = self.effect_template

	for h = 1, #FX_HANDLER_FIELDS do
		local handler = fx_system[FX_HANDLER_FIELDS[h]]
		local running_effects = handler and handler._running_template_effects

		if running_effects then
			for i = 1, #running_effects do
				local effect = running_effects[i]
				local template = effect.template

				if template and template.name == effect_template then
					self:_reapply_effect(effect.template_data, alive)
				end
			end
		end
	end
end

-- ─────────────────────────────────────────────
-- Alias loops
-- ─────────────────────────────────────────────

local AliasLoopSound = define_class()

AliasLoopSound.init = function(self, definition, router)
	router.aliases[definition.alias] = self
end

-- ─────────────────────────────────────────────
-- Router
-- ─────────────────────────────────────────────

local function new_router(state_group)
	local router = {
		events = {},
		states = {},
		parameters = {},
		aliases = {},
		class_states = {},
		class_loops = {},
	}

	router.tracker = AbilityStateTracker.new(state_group, router.states, router.parameters)

	return router
end

return {
	shared = shared,
	new_router = new_router,
	kinds = {
		one_shot       = OneShotSound,
		weapon_loop    = WeaponLoopSound,
		ability_loop   = AbilityLoopSound,
		ability_state  = AbilityStateSound,
		class_state    = ClassStateSound,
		class_loop     = ClassLoopSound,
		companion_loop = CompanionLoopSound,
		alias_loop     = AliasLoopSound,
	},
}
