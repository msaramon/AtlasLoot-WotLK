AtlasLoot.AtlasLootDBDefaults = {
	profile = {
		-- tooltip
		showTooltipInfoGlobal = false,
		showIDsInTT = false,
		showItemLvlInTT = true,
		showCompanionLearnedInfo = true,
		showLvlRange = true,
		enableBossLevel = false,
		showMinEnterLvl = false,
		enableWoWHeadIntegration = true,
		useEnglishWoWHead = false,
		enableAutoSelect = true,
		enableAutoSelectBoss = true,
		showDropRate = true,
		enableColorsInNames = true,
		ContentPhases = {
			enableOnLootTable = true,
			enableOnItems = true,
			enableOnCrafting = true,
			enableOnSets = true,
			enableTT = false,
			activePhase = { [1] = 1, [2] = 1, [3] = 1 },
		},
		Tooltip = {	-- Core\Tooltip.lua
			tooltip = "AtlasLootTooltip",
			useGameTooltip = true,
		},
		GUI = {		-- GUI\GUI.lua
			point = {"CENTER"},
			DefaultFrameLocked = false,
			selected = {"AtlasLootClassic_DungeonsAndRaids", "UtgardeKeep", 1, 0},
			selectedGameVersion = AtlasLoot:GetGameVersion(),
			classFilter = false,
			autoselect = true,
			ExpansionIcon = true,
			expansionIconSize = 58,
			dropdownStyle = {
				size = 12,
				rowHeight = 19,
				font = "Friz Quadrata TT",
			},
			itemInfoFont = {
				size = 11,
				font = "Friz Quadrata TT",
			},
			itemFont = {
				size = 15,
				font = "Friz Quadrata TT",
			},
			mainFrame = {
				bgColor = {r = 0.10, g = 0.10, b = 0.10, a = 1},
				scale = 1.0,
				title = {
					bgColor = { r = 0.05, g = 0.05, b = 0.05, a = 1 },
					textColor = {r = 1, g = 1, b = 1, a = 1},
					size = 12,
					font = "Friz Quadrata TT",
				},
			},
			contentTopBar = {
				bgColor = {r = 0.035, g = 0.035, b = 0.035, a = 1},
				useContentColor = true,
				font = {
					color = {r = 1, g = 1, b = 1, a = 1},
					size = 16,
					font = "Friz Quadrata TT",
				},
			},
			content = {
				showBgImage = false,
				bgColor = {r = 0.025, g = 0.025, b = 0.025, a = 1},
			},
			contentBottomBar = {
				bgColor = {r = 0.035, g = 0.035, b = 0.035, a = 1},
				useContentColor = false,
			},
		},
		OptionsFrame = {
			point = { "CENTER", nil, "CENTER", 0, 0 },
		},
		minimap = {
			shown = true,
			locked = false,
			minimapPos = 218,
		},
		Button = {	-- Button / ClickHandler
			["*"] = {
				types = {
					["*"] = false
				}
			}
		},
		Addons = {},
	},
	global = {
		Addons = {},
		VendorPrice = {},
		HideUntilUpdate = true,
	}
}
