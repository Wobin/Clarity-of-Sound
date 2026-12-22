local STEALTH_STATE     = "zealot_invisible"
local STEALTH_PARAMETER = "player_zealot_invisible_effect"
local STANCE_STATE      = "ogryn_stance"

local RESIST_DEATH_STATE = "zealot_maniac_resist_death"
local RESIST_DEATH_START = "wwise/events/player/play_ability_zealot_maniac_resist_death_on"
local RESIST_DEATH_STOP  = "wwise/events/player/play_ability_zealot_maniac_resist_death_off"

return {
	{
		id = "cos_group_weapons",
		settings = {
			{
				id = "sound_chain_engine",
				parts = {
					{
						kind = "weapon_loop",
						has_husk = true,
						events = {
							"wwise/events/weapon/play_chainaxe",
							"wwise/events/weapon/play_combat_weapon_chainsword",
							"wwise/events/weapon/play_2h_chainsword",
							"wwise/events/weapon/play_dauntless_2h_chainsword",
						},
					},
				},
			},
		},
	},
	{
		id = "cos_group_skitarius",
		settings = {
			{
				id = "sound_shield",
				parts = {
					{ kind = "ability_state", state = "cryptic_shield" },
				},
			},
			{
				id = "sound_acd",
				parts = {
					{ kind = "ability_state", state = "cryptic_mechanical" },
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_ability_active_cryptic_precision_stance",
						stop_event = "wwise/events/player/stop_ability_active_cryptic_precision_stance",
					},
				},
			},
			{
				id = "sound_acd_target",
				parts = {
					{
						kind = "one_shot",
						events = {
							"wwise/events/player/play_ability_cryptic_precision_stance_target",
						},
					},
				},
			},
			{
				id = "sound_transonic_blade",
				parts = {
					{
						kind = "weapon_loop",
						has_husk = true,
						events = {
							"wwise/events/weapon/play_transonic_blades_idle_loop",
						},
					},
				},
			},
			{
				id = "sound_arc_maul",
				parts = {
					{
						kind = "weapon_loop",
						has_husk = true,
						events = {
							"wwise/events/weapon/play_arc_maul_idle_loop",
							"wwise/events/weapon/play_arc_maul_1h_special_loop",
						},
					},
				},
			},
			{
				id = "sound_galvanic_rifle",
				parts = {
					{
						kind = "weapon_loop",
						has_husk = true,
						events = {
							"wwise/events/weapon/play_galvanic_rifle_cylinder_idle_loop",
						},
					},
				},
			},
			{
				id = "sound_chordclaw",
				parts = {
					{ kind = "alias_loop", alias = "melee_charging" },
				},
			},
			{
				id = "sound_servo_skull_hum",
				parts = {
					{
						kind = "companion_loop",
						has_husk = true,
						effect_template = "companion_servo_skull_moving_effect",
						sound_alias = "companion_cryptic_servitor_loop",
						events = {
							"wwise/events/player/play_cryptic_servitor_loop",
						},
					},
				},
			},
			{
				id = "sound_skull_aim",
				parts = {
					{ kind = "alias_loop", alias = "ability_aiming" },
				},
			},
			{
				id = "sound_servo_skull_fire",
				parts = {
					{
						kind = "one_shot",
						has_husk = true,
						events = {
							"wwise/events/weapon/play_servoskull_weapon_lasgun_charge",
							"wwise/events/weapon/play_servoskull_weapon_lasgun_fire",
						},
					},
				},
			},
		},
	},
	{
		id = "cos_group_zealot",
		settings = {
			{
				id = "sound_thunder_hammer",
				parts = {
					{
						kind = "weapon_loop",
						has_husk = true,
						events = {
							"wwise/events/weapon/play_thunder_hammer_powered_loop",
						},
					},
				},
			},
			{
				id = "sound_zealot_resist_death",
				parts = {
					{ kind = "class_state", archetype = "zealot", is_fallback = true, state = RESIST_DEATH_STATE },
					{
						kind = "class_loop",
						archetype = "zealot",
						is_fallback = true,
						start_event = RESIST_DEATH_START,
						stop_event = RESIST_DEATH_STOP,
					},
				},
			},
			{
				id = "sound_zealot_stealth",
				parts = {
					{
						kind = "class_state",
						archetype = "zealot",
						is_fallback = true,
						state = STEALTH_STATE,
						parameter = STEALTH_PARAMETER,
					},
				},
			},
			{
				id = "sound_zealot_stealth_hum",
				parts = {
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_zealot_ability_invisible_on",
						stop_event = "wwise/events/player/play_zealot_ability_invisible_off",
					},
				},
			},
		},
	},
	{
		id = "cos_group_veteran",
		settings = {
			{
				id = "sound_veteran_stance",
				parts = {
					{ kind = "ability_state", state = "veteran_stance" },
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_player_ability_veteran_killshot_stance_on",
						stop_event = "wwise/events/player/play_player_ability_veteran_killshot_stance_off",
					},
				},
			},
			{
				id = "sound_veteran_stealth",
				parts = {
					{
						kind = "class_state",
						archetype = "veteran",
						state = STEALTH_STATE,
						parameter = STEALTH_PARAMETER,
					},
				},
			},
			{
				id = "sound_veteran_stealth_hum",
				parts = {
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_veteran_ability_stealth_on",
						stop_event = "wwise/events/player/play_veteran_ability_stealth_off",
					},
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_veteran_ability_stealth_and_stance_on",
						stop_event = "wwise/events/player/play_veteran_ability_stealth_and_stance_off",
					},
				},
			},
		},
	},
	{
		id = "cos_group_ogryn",
		settings = {
			{
				id = "sound_barrage",
				parts = {
					{ kind = "class_state", archetype = "ogryn", is_fallback = true, state = STANCE_STATE },
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_ability_ogryn_speshul_ammo",
						stop_event = "wwise/events/player/stop_ability_ogryn_speshul_ammo",
					},
				},
			},
		},
	},
	{
		id = "cos_group_psyker",
		settings = {
			{
				id = "sound_scriers_gaze",
				parts = {
					{ kind = "ability_state", state = "psyker_gunslinger_ability" },
				},
			},
			{
				id = "sound_scriers_hum",
				parts = {
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_ability_gunslinger_on",
						stop_event = "wwise/events/player/play_ability_gunslinger_off",
					},
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_ability_gunslinger_second_buff_on",
						stop_event = "wwise/events/player/play_ability_gunslinger_second_buff_off",
					},
				},
			},
		},
	},
	{
		id = "cos_group_hive_scum",
		settings = {
			{
				id = "sound_rampage",
				parts = {
					{ kind = "ability_state", state = "broker_punkrage" },
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_player_ability_broker_rage_start",
						stop_event = "wwise/events/player/play_player_ability_broker_rage_stop",
					},
				},
			},
			{
				id = "sound_desperado",
				parts = {
					{ kind = "ability_state", state = "broker_focus" },
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_player_ability_broker_focus_start",
						stop_event = "wwise/events/player/play_player_ability_broker_focus_stop",
					},
				},
			},
		},
	},
	{
		id = "cos_group_sister_novitiate",
		settings = {
			{
				id = "sound_novitiate_resist_death",
				parts = {
					{ kind = "class_state", archetype = "dauntless", state = RESIST_DEATH_STATE },
					{
						kind = "class_loop",
						archetype = "dauntless",
						start_event = RESIST_DEATH_START,
						stop_event = RESIST_DEATH_STOP,
					},
				},
			},
		},
	},
	{
		id = "cos_group_arbitrator",
		settings = {
			{
				id = "sound_castigators_stance",
				parts = {
					{ kind = "class_state", archetype = "adamant", state = STANCE_STATE },
					{
						kind = "ability_loop",
						start_event = "wwise/events/player/play_player_ability_adamant_damage_on",
						stop_event = "wwise/events/player/play_player_ability_adamant_damage_off",
					},
				},
			},
		},
	},
}
