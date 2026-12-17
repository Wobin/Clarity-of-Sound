--[[
	Name: Clarity of Sound
	Author: Wobin
	Date: 17/12/2026
]]--

local mod = get_mod("Clarity of Sound")
mod.version = mod.get_metadata and mod:get_metadata("version") or "unknown"

local Wwise = Wwise
local WwiseWorld = WwiseWorld

local PLAYER_ABILITY  = "player_ability"
local SHIELD_STATE    = "cryptic_shield"
local ACD_STATE       = "cryptic_mechanical"
local SCRIER_STATE    = "psyker_gunslinger_ability"
local ACD_LOOP_EVENT   = "wwise/events/player/play_ability_active_cryptic_precision_stance"
local ACD_TARGET_EVENT = "wwise/events/player/play_ability_cryptic_precision_stance_target"
local BLADE_LOOP_EVENT      = "wwise/events/weapon/play_transonic_blades_idle_loop"
local BLADE_HUSK_LOOP_EVENT = "wwise/events/weapon/play_transonic_blades_idle_loop_husk"
local CHORDCLAW_ALIAS = "melee_charging"
local SKULL_AIM_ALIAS = "ability_aiming"

local HAMMER_LOOP_EVENT      = "wwise/events/weapon/play_thunder_hammer_powered_loop"
local HAMMER_HUSK_LOOP_EVENT = "wwise/events/weapon/play_thunder_hammer_powered_loop_husk"
local BARRAGE_LOOP_EVENT     = "wwise/events/player/play_ability_ogryn_speshul_ammo"
local RAMPAGE_LOOP_EVENT     = "wwise/events/player/play_player_ability_broker_rage_start"

local SCRIER_HUM_EVENT     = "wwise/events/player/play_ability_gunslinger_on"
local SCRIER_HUM_2ND_EVENT = "wwise/events/player/play_ability_gunslinger_second_buff_on"

local SKULL_HUM_EVENT      = "wwise/events/player/play_cryptic_servitor_loop"
local SKULL_HUM_HUSK_EVENT = "wwise/events/player/play_cryptic_servitor_loop_husk"

local SKULL_CHARGE_EVENT      = "wwise/events/weapon/play_servoskull_weapon_lasgun_charge"
local SKULL_CHARGE_HUSK_EVENT = "wwise/events/weapon/play_servoskull_weapon_lasgun_charge_husk"
local SKULL_FIRE_EVENT        = "wwise/events/weapon/play_servoskull_weapon_lasgun_fire"
local SKULL_FIRE_HUSK_EVENT   = "wwise/events/weapon/play_servoskull_weapon_lasgun_fire_husk"

local ARC_MAUL_IDLE_EVENT         = "wwise/events/weapon/play_arc_maul_idle_loop"
local ARC_MAUL_IDLE_HUSK_EVENT    = "wwise/events/weapon/play_arc_maul_idle_loop_husk"
local ARC_MAUL_SPECIAL_EVENT      = "wwise/events/weapon/play_arc_maul_1h_special_loop"
local ARC_MAUL_SPECIAL_HUSK_EVENT = "wwise/events/weapon/play_arc_maul_1h_special_loop_husk"

local GALVANIC_IDLE_EVENT      = "wwise/events/weapon/play_galvanic_rifle_cylinder_idle_loop"
local GALVANIC_IDLE_HUSK_EVENT = "wwise/events/weapon/play_galvanic_rifle_cylinder_idle_loop_husk"

local sound_shield          = true
local sound_acd             = true
local sound_acd_target      = true
local sound_transonic_blade = true
local sound_arc_maul        = true
local sound_galvanic_rifle  = true
local sound_chordclaw       = true
local sound_servo_skull_hum = true
local sound_skull_aim       = true
local sound_servo_skull_fire = true
local sound_thunder_hammer  = true
local sound_barrage         = true
local sound_scriers_gaze    = true
local sound_scriers_hum     = true
local sound_rampage         = true

local function refresh_settings()
	sound_shield          = mod:get("sound_shield")
	sound_acd             = mod:get("sound_acd")
	sound_acd_target      = mod:get("sound_acd_target")
	sound_transonic_blade = mod:get("sound_transonic_blade")
	sound_arc_maul        = mod:get("sound_arc_maul")
	sound_galvanic_rifle  = mod:get("sound_galvanic_rifle")
	sound_chordclaw       = mod:get("sound_chordclaw")
	sound_servo_skull_hum = mod:get("sound_servo_skull_hum")
	sound_skull_aim       = mod:get("sound_skull_aim")
	sound_servo_skull_fire = mod:get("sound_servo_skull_fire")
	sound_thunder_hammer  = mod:get("sound_thunder_hammer")
	sound_barrage         = mod:get("sound_barrage")
	sound_scriers_gaze    = mod:get("sound_scriers_gaze")
	sound_scriers_hum     = mod:get("sound_scriers_hum")
	sound_rampage         = mod:get("sound_rampage")
end

mod:hook(Wwise, "set_state", function(func, group, state, ...)
	if group == PLAYER_ABILITY then
		if not sound_shield and state == SHIELD_STATE then
			return
		end

		if not sound_acd and state == ACD_STATE then
			return
		end

		if not sound_scriers_gaze and state == SCRIER_STATE then
			return
		end
	end

	return func(group, state, ...)
end)

local function start_silenced(func, wwise_world, event_name, ...)
	local playing_id = func(wwise_world, event_name, ...)

	if playing_id then
		WwiseWorld.stop_event(wwise_world, playing_id)
	end

	return playing_id
end

mod:hook(WwiseWorld, "trigger_resource_event", function(func, wwise_world, event_name, ...)
	if not sound_acd and event_name == ACD_LOOP_EVENT then
		return
	end

	if not sound_acd_target and event_name == ACD_TARGET_EVENT then
		return
	end

	if not sound_transonic_blade and (event_name == BLADE_LOOP_EVENT or event_name == BLADE_HUSK_LOOP_EVENT) then
		return
	end

	if not sound_arc_maul then
		if event_name == ARC_MAUL_IDLE_EVENT or event_name == ARC_MAUL_IDLE_HUSK_EVENT then
			return
		end

		if event_name == ARC_MAUL_SPECIAL_EVENT or event_name == ARC_MAUL_SPECIAL_HUSK_EVENT then
			return start_silenced(func, wwise_world, event_name, ...)
		end
	end

	if not sound_galvanic_rifle and (event_name == GALVANIC_IDLE_EVENT or event_name == GALVANIC_IDLE_HUSK_EVENT) then
		return
	end

	if not sound_servo_skull_hum and (event_name == SKULL_HUM_EVENT or event_name == SKULL_HUM_HUSK_EVENT) then
		return
	end

	if not sound_servo_skull_fire and (event_name == SKULL_FIRE_EVENT or event_name == SKULL_FIRE_HUSK_EVENT
		or event_name == SKULL_CHARGE_EVENT or event_name == SKULL_CHARGE_HUSK_EVENT) then
		return
	end

	if not sound_thunder_hammer and (event_name == HAMMER_LOOP_EVENT or event_name == HAMMER_HUSK_LOOP_EVENT) then
		return start_silenced(func, wwise_world, event_name, ...)
	end

	if not sound_barrage and event_name == BARRAGE_LOOP_EVENT then
		return
	end

	if not sound_rampage and event_name == RAMPAGE_LOOP_EVENT then
		return
	end

	if not sound_scriers_hum and (event_name == SCRIER_HUM_EVENT or event_name == SCRIER_HUM_2ND_EVENT) then
		return
	end

	return func(wwise_world, event_name, ...)
end)

mod:hook("PlayerUnitFxExtension", "run_looping_sound", function(func, self, sound_alias, ...)
	if not sound_chordclaw and sound_alias == CHORDCLAW_ALIAS then
		return
	end

	if not sound_skull_aim and sound_alias == SKULL_AIM_ALIAS then
		return
	end

	return func(self, sound_alias, ...)
end)

mod.on_all_mods_loaded = function()
	refresh_settings()
	mod:info("Clarity of Sound " .. tostring(mod.version) .. " loaded")
end

mod.on_setting_changed = function()
	refresh_settings()
end


mod.on_settings_reset = function()
	mod.on_setting_changed()
end
