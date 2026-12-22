--[[
	Name: Clarity of Sound
	Author: Wobin
	Date: 22/12/2026
]]--

local mod = get_mod("Clarity of Sound")
mod.version = mod.get_metadata and mod:get_metadata("version") or "unknown"

local Wwise = Wwise
local WwiseWorld = WwiseWorld
local pairs = pairs

local MODULE_PATH    = "Clarity of Sound/scripts/mods/Clarity of Sound/"
local PLAYER_ABILITY = "player_ability"

local definitions = mod:io_dofile(MODULE_PATH .. "sound_definitions")
local SoundClasses = mod:io_dofile(MODULE_PATH .. "sound_classes")

local shared = SoundClasses.shared
local kinds = SoundClasses.kinds
local router = SoundClasses.new_router(PLAYER_ABILITY)
local tracker = router.tracker
local events = router.events
local parameters = router.parameters
local aliases = router.aliases

local settings = {}
local settings_by_id = {}
local batch = {}
local mod_active = true

-- ─────────────────────────────────────────────
-- Setting construction
-- ─────────────────────────────────────────────

local function build_setting(setting_definition)
	local part_definitions = setting_definition.parts
	local parts = {}

	for i = 1, #part_definitions do
		local part_definition = part_definitions[i]
		local class = kinds[part_definition.kind]

		if class then
			parts[#parts + 1] = class.new(part_definition, router)
		else
			mod:error("Clarity of Sound: unknown sound kind '" .. tostring(part_definition.kind) .. "' in " .. tostring(setting_definition.id))
		end
	end

	return {
		id = setting_definition.id,
		audible = true,
		changed = false,
		parts = parts,
	}
end

for g = 1, #definitions do
	local setting_definitions = definitions[g].settings

	for s = 1, #setting_definitions do
		local setting = build_setting(setting_definitions[s])

		settings[#settings + 1] = setting
		settings_by_id[setting.id] = setting
	end
end

-- ─────────────────────────────────────────────
-- Setting application
-- ─────────────────────────────────────────────

local function set_audible(setting, audible)
	if setting.audible == audible then
		return false
	end

	local parts = setting.parts

	setting.audible = audible

	for i = 1, #parts do
		parts[i].audible = audible
	end

	return true
end

local function reapply_setting(setting)
	local parts = setting.parts

	for i = 1, #parts do
		parts[i]:reapply(batch)
	end
end

local function begin_batch()
	shared.reapplying = false

	for key in pairs(batch) do
		batch[key] = nil
	end
end

local function reapply_changed_settings()
	begin_batch()

	for i = 1, #settings do
		local setting = settings[i]

		if setting.changed then
			setting.changed = false

			reapply_setting(setting)
		end
	end
end

local function apply_saved_settings()
	for i = 1, #settings do
		local setting = settings[i]

		setting.changed = set_audible(setting, mod:get(setting.id) ~= false)
	end

	reapply_changed_settings()
end

local function apply_all_audible()
	for i = 1, #settings do
		local setting = settings[i]

		setting.changed = set_audible(setting, true)
	end

	reapply_changed_settings()
end

local function forget_ability_tracking()
	for i = 1, #settings do
		local parts = settings[i].parts

		for p = 1, #parts do
			parts[p]:forget()
		end
	end
end

-- ─────────────────────────────────────────────
-- Hooks
-- ─────────────────────────────────────────────

mod:hook(Wwise, "set_state", function(func, group, state, ...)
	if group == PLAYER_ABILITY and not shared.reapplying and tracker:state_requested(state) then
		return
	end

	return func(group, state, ...)
end)

mod:hook(Wwise, "set_parameter", function(func, name, value, ...)
	local part = parameters[name]

	if part and not shared.reapplying and tracker:parameter_requested(part, name, value) then
		return
	end

	return func(name, value, ...)
end)

mod:hook(WwiseWorld, "trigger_resource_event", function(func, wwise_world, event_name, ...)
	local part = events[event_name]

	if not part or shared.reapplying then
		return func(wwise_world, event_name, ...)
	end

	return part:on_event(func, wwise_world, event_name, ...)
end)

mod:hook("PlayerUnitFxExtension", "run_looping_sound", function(func, self, sound_alias, ...)
	local part = aliases[sound_alias]

	if part and not part.audible then
		return
	end

	return func(self, sound_alias, ...)
end)

-- ─────────────────────────────────────────────
-- Lifecycle
-- ─────────────────────────────────────────────

mod.on_all_mods_loaded = function()
	mod_active = mod:is_enabled()

	if mod_active then
		apply_saved_settings()
	end

	mod:info("Clarity of Sound " .. tostring(mod.version) .. " loaded")
end

mod.on_setting_changed = function(setting_id)
	if not mod_active then
		return
	end

	local setting = settings_by_id[setting_id]

	if setting then
		setting.changed = set_audible(setting, mod:get(setting_id) ~= false)

		reapply_changed_settings()
	else
		apply_saved_settings()
	end
end

mod.on_settings_reset = function()
	if mod_active then
		apply_saved_settings()
	end
end

mod.on_enabled = function(initial_call)
	mod_active = true

	if not initial_call then
		apply_saved_settings()
	end
end

mod.on_disabled = function(initial_call)
	mod_active = false

	if not initial_call then
		apply_all_audible()
		forget_ability_tracking()
	end
end

mod.on_game_state_changed = function()
	shared.reapplying = false

	forget_ability_tracking()
end
