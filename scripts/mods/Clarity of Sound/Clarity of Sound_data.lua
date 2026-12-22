local mod = get_mod("Clarity of Sound")

local definitions = mod:io_dofile("Clarity of Sound/scripts/mods/Clarity of Sound/sound_definitions")

local widgets = {}

for g = 1, #definitions do
	local group = definitions[g]
	local setting_definitions = group.settings
	local sub_widgets = {}

	for s = 1, #setting_definitions do
		local setting_id = setting_definitions[s].id

		sub_widgets[s] = {
			setting_id = setting_id,
			type = "checkbox",
			default_value = true,
			title = setting_id,
			tooltip = setting_id .. "_tooltip",
		}
	end

	widgets[g] = {
		setting_id = group.id,
		type = "group",
		sub_widgets = sub_widgets,
	}
end

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = widgets,
	},
}
