local Themes = {
	Names = {
		"Forest",
		"Dark",
		"Darker",
		"Light",
		"Aqua",
		"Amethyst",
		"Rose",
	},
}

local Required

Required = require(script.Forest)
Themes[Required.Name] = Required

Required = require(script.Dark)
Themes[Required.Name] = Required

Required = require(script.Darker)
Themes[Required.Name] = Required

Required = require(script.Light)
Themes[Required.Name] = Required

Required = require(script.Aqua)
Themes[Required.Name] = Required

Required = require(script.Amethyst)
Themes[Required.Name] = Required

Required = require(script.Rose)
Themes[Required.Name] = Required

return Themes
