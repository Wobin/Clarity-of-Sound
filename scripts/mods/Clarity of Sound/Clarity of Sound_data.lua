local mod = get_mod("Clarity of Sound")

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = {
			{
				setting_id = "cos_group_skitarius",
				type = "group",
				sub_widgets = {
					{ setting_id = "sound_shield",          type = "checkbox", default_value = true, title = "sound_shield",          tooltip = "sound_shield_tooltip" },
					{ setting_id = "sound_acd",             type = "checkbox", default_value = true, title = "sound_acd",             tooltip = "sound_acd_tooltip" },
					{ setting_id = "sound_acd_target",      type = "checkbox", default_value = true, title = "sound_acd_target",      tooltip = "sound_acd_target_tooltip" },
					{ setting_id = "sound_transonic_blade", type = "checkbox", default_value = true, title = "sound_transonic_blade", tooltip = "sound_transonic_blade_tooltip" },
					{ setting_id = "sound_arc_maul",        type = "checkbox", default_value = true, title = "sound_arc_maul",        tooltip = "sound_arc_maul_tooltip" },
					{ setting_id = "sound_galvanic_rifle",  type = "checkbox", default_value = true, title = "sound_galvanic_rifle",  tooltip = "sound_galvanic_rifle_tooltip" },
					{ setting_id = "sound_chordclaw",       type = "checkbox", default_value = true, title = "sound_chordclaw",       tooltip = "sound_chordclaw_tooltip" },
					{ setting_id = "sound_servo_skull_hum",  type = "checkbox", default_value = true, title = "sound_servo_skull_hum",  tooltip = "sound_servo_skull_hum_tooltip" },
					{ setting_id = "sound_skull_aim",        type = "checkbox", default_value = true, title = "sound_skull_aim",        tooltip = "sound_skull_aim_tooltip" },
					{ setting_id = "sound_servo_skull_fire", type = "checkbox", default_value = true, title = "sound_servo_skull_fire", tooltip = "sound_servo_skull_fire_tooltip" },
				},
			},
			{
				setting_id = "cos_group_zealot",
				type = "group",
				sub_widgets = {
					{ setting_id = "sound_thunder_hammer", type = "checkbox", default_value = true, title = "sound_thunder_hammer", tooltip = "sound_thunder_hammer_tooltip" },
				},
			},
			{
				setting_id = "cos_group_ogryn",
				type = "group",
				sub_widgets = {
					{ setting_id = "sound_barrage", type = "checkbox", default_value = true, title = "sound_barrage", tooltip = "sound_barrage_tooltip" },
				},
			},
			{
				setting_id = "cos_group_psyker",
				type = "group",
				sub_widgets = {
					{ setting_id = "sound_scriers_gaze", type = "checkbox", default_value = true, title = "sound_scriers_gaze", tooltip = "sound_scriers_gaze_tooltip" },
					{ setting_id = "sound_scriers_hum",  type = "checkbox", default_value = true, title = "sound_scriers_hum",  tooltip = "sound_scriers_hum_tooltip" },
				},
			},
			{
				setting_id = "cos_group_hive_scum",
				type = "group",
				sub_widgets = {
					{ setting_id = "sound_rampage", type = "checkbox", default_value = true, title = "sound_rampage", tooltip = "sound_rampage_tooltip" },
				},
			},
		},
	},
}
