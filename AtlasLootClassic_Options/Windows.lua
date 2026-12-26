local _G = getfenv(0)
local LibStub = _G.LibStub

local AtlasLoot = _G.AtlasLoot
local Options = AtlasLoot.Options
local AL = AtlasLoot.Locales

-- Windows
local function ColorPicker_Get(db)
	return db.r, db.g, db.b, db.a
end

local function ColorPicker_Set(db, r, g, b, a)
	db.r, db.g, db.b, db.a = r, g, b, a
end

-- Ensure settings added by newer forks exist for profiles created by older versions.
local function GetDropdownStyle()
	AtlasLoot.db.GUI = AtlasLoot.db.GUI or {}
	AtlasLoot.db.GUI.dropdownStyle = AtlasLoot.db.GUI.dropdownStyle or {
		size = 12,
		rowHeight = 19,
		font = "Friz Quadrata TT",
	}
	local style = AtlasLoot.db.GUI.dropdownStyle
	style.size = tonumber(style.size) or 12
	style.rowHeight = tonumber(style.rowHeight) or 19
	style.font = style.font or "Friz Quadrata TT"
	return style
end

Options.orderNumber = Options.orderNumber + 1
Options.config.args.windows = {
	type = "group",
	name = AL["Windows"],
	order = Options.orderNumber,
	args = {
		resetFrames = {
			order = 1,
			type = 'execute',
			name = AL["Reset frame position"],
			desc = format(AL["Reset position of the |cff33ff99\"%s\"|r window."], _G.ALL),
			confirm = true,
			func = function()
				AtlasLoot.SlashCommands:Reset("all")
			end,
		},
	},
}
local orderNum = 0

-- Windows / AtlasLoot
orderNum = orderNum + 1
Options.config.args.windows.args.main = {
	type = "group",
	name = AL["AtlasLoot"],
	childGroups = "tab",
	order = orderNum,
	args = {
		resetFrames = {
			order = 1,
			type = 'execute',
			name = AL["Reset frame position"],
			desc = format(AL["Reset position of the |cff33ff99\"%s\"|r window."], AL["AtlasLoot"]),
			confirm = true,
			func = AtlasLoot.GUI.ResetFrames,
		},
		main = {
			order = 2,
			type = "group",
			name = AL["Main"],
			get = function(info) return AtlasLoot.db.GUI.mainFrame[info[#info]] end,
			set = function(info, value) AtlasLoot.db.GUI.mainFrame[info[#info]] = value end,
			args = {

				bgColor = {
					type = "color",
					order = 2,
					name = AL["Background color/alpha"],
					width = "full",
					hasAlpha = true,
					get = function(info)
						return ColorPicker_Get(AtlasLoot.db.GUI.mainFrame[info[#info]])
					end,
					set = function(info, r, g, b, a)
						ColorPicker_Set(AtlasLoot.db.GUI.mainFrame[info[#info]], r, g, b, a)
						AtlasLoot.GUI.RefreshMainFrame()
					end,
				},
				title = {
					order = 3,
					type = "header",
					name = AL["Text"],
				},
				titleBgColor = {
					type = "color",
					order = 4,
					name = AL["Background color/alpha"],
					width = "full",
					hasAlpha = true,
					get = function(info)
						return ColorPicker_Get(AtlasLoot.db.GUI.mainFrame.title.bgColor)
					end,
					set = function(info, r, g, b, a)
						ColorPicker_Set(AtlasLoot.db.GUI.mainFrame.title.bgColor, r, g, b, a)
						AtlasLoot.GUI.RefreshMainFrame()
					end,
				},
				titleFontColor = {
					type = "color",
					order = 5,
					name = AL["Font color/alpha"],
					width = "full",
					hasAlpha = true,
					get = function(info)
						return ColorPicker_Get(AtlasLoot.db.GUI.mainFrame.title.textColor)
					end,
					set = function(info, r, g, b, a)
						ColorPicker_Set(AtlasLoot.db.GUI.mainFrame.title.textColor, r, g, b, a)
						AtlasLoot.GUI.RefreshFonts("title")
					end,
				},
				titleSize = {
					order = 6,
					type = "range",
					name = AL["Font size"],
					min = 10, max = 20, step = 1,
					get = function(info) return AtlasLoot.db.GUI.mainFrame.title.size end,
					set = function(info, value)
						AtlasLoot.db.GUI.mainFrame.title.size = value
						AtlasLoot.GUI.RefreshFonts("title")
					end
				},
				font = {
					type = "select",
					dialogControl = 'LSM30_Font',
					order = 7,
					name = AL["Font"],
					values = AceGUIWidgetLSMlists.font,
					get = function(info) return AtlasLoot.db.GUI.mainFrame.title.font end,
					set = function(info, value)
						AtlasLoot.db.GUI.mainFrame.title.font = value
						AtlasLoot.GUI.RefreshFonts("title")
					end,
				},
				expansionIconSize = {
					order = 8,
					type = "range",
					name = AL["Expansion logo size"],
					desc = AL["Adjust the size of the expansion selector logo at the top of the AtlasLoot window."],
					min = 24, max = 64, step = 2,
					get = function() return tonumber(AtlasLoot.db.GUI.expansionIconSize) or 58 end,
					set = function(_, value)
						AtlasLoot.db.GUI.expansionIconSize = value
						AtlasLoot.GUI.RefreshExpansionIconSize()
					end,
				},
			},
		},
		contentTopBar = {
			order = 3,
			type = "group",
			name = AL["Content top bar"],
			get = function(info) return AtlasLoot.db.GUI.contentTopBar[info[#info]] end,
			set = function(info, value) AtlasLoot.db.GUI.contentTopBar[info[#info]] = value end,
			args = {
				backgroundH = {
					order = 1,
					type = "header",
					name = AL["Background"],
				},
				useContentColor = {
					order = 2,
					type = "toggle",
					width = "full",
					name = AL["Use content color if available."],
					set = function(info, value) AtlasLoot.db.GUI.contentTopBar.useContentColor = value AtlasLoot.GUI.RefreshContentBackGround() end
				},
				bgColor = {
					type = "color",
					order = 3,
					name = AL["Background color/alpha"],
					width = "full",
					hasAlpha = true,
					get = function(info)
						return ColorPicker_Get(AtlasLoot.db.GUI.contentTopBar[info[#info]])
					end,
					set = function(info, r, g, b, a)
						ColorPicker_Set(AtlasLoot.db.GUI.contentTopBar[info[#info]], r, g, b, a)
						AtlasLoot.GUI.RefreshContentBackGround()
					end,
				},
				text = {
					order = 4,
					type = "header",
					name = AL["Text"],
				},
				textFontColor = {
					type = "color",
					order = 5,
					name = AL["Font color/alpha"],
					width = "full",
					hasAlpha = true,
					get = function(info)
						return ColorPicker_Get(AtlasLoot.db.GUI.contentTopBar.font.color)
					end,
					set = function(info, r, g, b, a)
						ColorPicker_Set(AtlasLoot.db.GUI.contentTopBar.font.color, r, g, b, a)
						AtlasLoot.GUI.RefreshFonts("contentFrame")
					end,
				},
				textSize = {
					order = 6,
					type = "range",
					name = AL["Font size"],
					min = 10, max = 30, step = 1,
					get = function(info) return AtlasLoot.db.GUI.contentTopBar.font.size end,
					set = function(info, value)
						AtlasLoot.db.GUI.contentTopBar.font.size = value
						AtlasLoot.GUI.RefreshFonts("contentFrame")
					end
				},
				font = {
					type = "select",
					dialogControl = 'LSM30_Font',
					order = 7,
					name = AL["Font"],
					values = AceGUIWidgetLSMlists.font,
					get = function(info) return AtlasLoot.db.GUI.contentTopBar.font.font end,
					set = function(info, value)
						AtlasLoot.db.GUI.contentTopBar.font.font = value
						AtlasLoot.GUI.RefreshFonts("contentFrame")
					end,
				},
			},
		},
		itemFont = {
			order = 6,
			type = "group",
			name = AL["Item names"],
			args = {
				size = {
					order = 1,
					type = "range",
					name = AL["Font size"],
					min = 8, max = 24, step = 1,
					get = function() return AtlasLoot.db.GUI.itemFont.size or 15 end,
					set = function(_, value)
						AtlasLoot.db.GUI.itemFont.size = value
						AtlasLoot.GUI.RefreshFonts("items")
					end,
				},
				font = {
					order = 2,
					type = "select",
					dialogControl = "LSM30_Font",
					name = AL["Font"],
					values = AceGUIWidgetLSMlists.font,
					get = function() return AtlasLoot.db.GUI.itemFont.font end,
					set = function(_, value)
						AtlasLoot.db.GUI.itemFont.font = value
						AtlasLoot.GUI.RefreshFonts("items")
					end,
				},
			},
		},
		itemInfoFont = {
			order = 7,
			type = "group",
			name = AL["Item information"],
			args = {
				size = {
					order = 1, type = "range", name = AL["Font size"], min = 7, max = 20, step = 1,
					get = function() return AtlasLoot.db.GUI.itemInfoFont.size end,
					set = function(_, value) AtlasLoot.db.GUI.itemInfoFont.size = value AtlasLoot.GUI.RefreshFonts("items") end,
				},
				font = {
					order = 2, type = "select", dialogControl = "LSM30_Font", name = AL["Font"], values = AceGUIWidgetLSMlists.font,
					get = function() return AtlasLoot.db.GUI.itemInfoFont.font end,
					set = function(_, value) AtlasLoot.db.GUI.itemInfoFont.font = value AtlasLoot.GUI.RefreshFonts("items") end,
				},
			},
		},
		dropdownStyle = {
			order = 8, type = "group", name = AL["Module and subcategory lists"],
			args = {
				size = {
					order = 1, type = "range", name = AL["Font size"], min = 8, max = 22, step = 1,
					get = function() return GetDropdownStyle().size end,
					set = function(_, value) GetDropdownStyle().size = value; AtlasLoot.GUI.RefreshFonts("dropdowns") end,
				},
				rowHeight = {
					order = 2, type = "range", name = AL["List entry height"], min = 15, max = 32, step = 1,
					get = function() return GetDropdownStyle().rowHeight end,
					set = function(_, value) GetDropdownStyle().rowHeight = value; AtlasLoot.GUI.RefreshFonts("dropdowns") end,
				},
				font = {
					order = 3, type = "select", dialogControl = "LSM30_Font", name = AL["Font"], values = AceGUIWidgetLSMlists.font,
					get = function() return GetDropdownStyle().font end,
					set = function(_, value) GetDropdownStyle().font = value; AtlasLoot.GUI.RefreshFonts("dropdowns") end,
				},
			},
		},
		content = {
			order = 4,
			type = "group",
			name = AL["Content"],
			get = function(info) return AtlasLoot.db.GUI.content[info[#info]] end,
			set = function(info, value) AtlasLoot.db.GUI.content[info[#info]] = value end,
			args = {
				showBgImage = {
					order = 1,
					type = "toggle",
					width = "full",
					name = AL["Show background image if available."],
					set = function(info, value) AtlasLoot.db.GUI.content.showBgImage = value AtlasLoot.GUI.RefreshContentBackGround() end
				},
				bgColor = {
					type = "color",
					order = 2,
					name = AL["Background color/alpha"],
					width = "full",
					hasAlpha = true,
					get = function(info)
						return ColorPicker_Get(AtlasLoot.db.GUI.content[info[#info]])
					end,
					set = function(info, r, g, b, a)
						ColorPicker_Set(AtlasLoot.db.GUI.content[info[#info]], r, g, b, a)
						AtlasLoot.GUI.RefreshContentBackGround()
					end,
				},
			},
		},
		contentBottomBar = {
			order = 5,
			type = "group",
			name = AL["Content bottom bar"],
			get = function(info) return AtlasLoot.db.GUI.contentBottomBar[info[#info]] end,
			set = function(info, value) AtlasLoot.db.GUI.contentBottomBar[info[#info]] = value end,
			args = {
				useContentColor = {
					order = 1,
					type = "toggle",
					width = "full",
					name = AL["Use content color if available."],
					set = function(info, value) AtlasLoot.db.GUI.contentBottomBar.useContentColor = value AtlasLoot.GUI.RefreshContentBackGround() end
				},
				bgColor = {
					type = "color",
					order = 2,
					name = AL["Background color/alpha"],
					width = "full",
					hasAlpha = true,
					get = function(info)
						return ColorPicker_Get(AtlasLoot.db.GUI.contentBottomBar[info[#info]])
					end,
					set = function(info, r, g, b, a)
						ColorPicker_Set(AtlasLoot.db.GUI.contentBottomBar[info[#info]], r, g, b, a)
						AtlasLoot.GUI.RefreshContentBackGround()
					end,
				},
			},
		},
	},
}