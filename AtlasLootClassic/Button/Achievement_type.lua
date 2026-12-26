local ALName, ALPrivate = ...
local AtlasLoot = _G.AtlasLoot
if AtlasLoot:GameVersion_LT(AtlasLoot.WRATH_VERSION_NUM) then return end

local AC = AtlasLoot.Button:AddType("Achievement", "ac")
local AL = AtlasLoot.Locales
local ClickHandler = AtlasLoot.ClickHandler

local GetAlTooltip = AtlasLoot.Tooltip.GetTooltip

-- lua
local format, str_match = string.format, _G.string.match

-- WoW
local ACHIEVEMENT_SCALE = 1

local GetAchievementLink = GetAchievementLink
local GetItemInfo = _G.GetItemInfo
local IsAddOnLoaded, LoadAddOn = _G.IsAddOnLoaded, _G.LoadAddOn
local rewardItemButtons = {}

local rewardEvent = CreateFrame("Frame")
rewardEvent:RegisterEvent("GET_ITEM_INFO_RECEIVED")
rewardEvent:SetScript("OnEvent", function(_, _, itemID)
    local pending = rewardItemButtons[itemID]
    if not pending or not GetItemInfo(itemID) then return end
    rewardItemButtons[itemID] = nil
    for i = 1, #pending do
        local button = pending[i]
        if button and button.IsShown and button:IsShown() then
            AC.Refresh(button)
        end
    end
end)

-- AC
local AC_COLOR = "|cffffff00"


local ACClickHandler = ClickHandler:Add(
	"Achievement",
	{
		WoWHeadLink = { "RightButton", "Shift" },
		ChatLink = { "LeftButton", "Shift" },
		GoTo = { "LeftButton", "None" },
		types = {
			ChatLink = true,
			WoWHeadLink = true,
		},
	},
	{
		{ "ChatLink", 	    AL["Chat Link"], 	        	AL["Add achievement into chat"] },
		{ "WoWHeadLink", 	AL["Show WowHead link"], 		AL["Shows a copyable link for WoWHead"] },
		{ "GoTo",			AL["Open Achievement frame"],	AL["Open Achievement frame"] },
	}
)

function AC.OnSet(button, second)
	if not button then return end

	if second and button.__atlaslootinfo.secType then
        button.secButton.AcID = button.__atlaslootinfo.secType[2]
		AC.Refresh(button.secButton)
	else
        button.AcID = button.__atlaslootinfo.type[2]
		AC.Refresh(button)
	end
end

function AC.OnMouseAction(button, mouseButton)
	if not mouseButton then return end
	mouseButton = ACClickHandler:Get(mouseButton)
	if mouseButton == "WoWHeadLink" then
		AtlasLoot.Button:OpenWoWHeadLink(button, "achievement", button.AcID)
    elseif mouseButton == "ChatLink" then
		local link = GetAchievementLink(button.AcID) or ("achievement:"..tostring(button.AcID))
		if _G.ChatEdit_InsertLink then
			_G.ChatEdit_InsertLink(link)
		end
	elseif mouseButton == "GoTo" then
		if not IsAddOnLoaded("Blizzard_AchievementUI") then
			LoadAddOn("Blizzard_AchievementUI")
		end
		ShowUIPanel(_G.AchievementFrame)
		_G.AchievementFrame_SelectAchievement(button.AcID)
	end
end

function AC.OnEnter(button, owner)
	if not button.AcID then return end
	local tooltip = GetAlTooltip()
	tooltip:ClearLines()
	if owner and type(owner) == "table" then
		tooltip:SetOwner(owner[1], owner[2], owner[3], owner[4])
	else
		tooltip:SetOwner(button, "ANCHOR_RIGHT", -(button:GetWidth() * 0.5), 5)
	end
    local rewardItemID = button.__atlaslootinfo and tonumber(button.__atlaslootinfo.Name)
    if rewardItemID and GetItemInfo(rewardItemID) then
        tooltip:SetHyperlink("item:" .. rewardItemID)
        local _, achievementName = GetAchievementInfo(button.AcID)
        if achievementName then tooltip:AddLine("Achievement: " .. achievementName, 1, 0.82, 0) end
    else
	    tooltip:SetHyperlink(GetAchievementLink(button.AcID))
    end
	tooltip:Show()
end

function AC.OnLeave(button)
	GetAlTooltip():Hide()
end

function AC.OnClear(button)
	button.AcID = nil
	if button.overlay then
		button.overlay:SetAchievementBorder(false)
	end

	button.secButton.AcID = nil
	button.secButton.overlay:SetAchievementBorder(false)

	if button.icon then
		button.icon:SetDesaturated(false)
	end
	button.secButton.icon:SetDesaturated(false)
end

function AC.GetStringContent(str)
    return tonumber(str)
end

-- UI-Achievement-IconFrame


function AC.Refresh(button)
	if not button.AcID then return end

	local _, name, _, completed, _, _, _, _, _, icon, rewardText, isGuild = GetAchievementInfo(button.AcID)
	if not icon then
		icon = "Interface\\Icons\\Achievement_General"
	end
	if not rewardText then
		rewardText = ""
	end

    -- Some achievement rows carry their reward item ID in the Name column.
    -- Render that reward as the visible item and retain the achievement as subtext.
    local rewardItemID = button.__atlaslootinfo and tonumber(button.__atlaslootinfo.Name)
    local rewardName, rewardIcon
    if rewardItemID then
        local rewardInfo = { GetItemInfo(rewardItemID) }
        rewardName, rewardIcon = rewardInfo[1], rewardInfo[10]
        if not rewardName then
            rewardItemButtons[rewardItemID] = rewardItemButtons[rewardItemID] or {}
            local found = false
            for i = 1, #rewardItemButtons[rewardItemID] do
                if rewardItemButtons[rewardItemID][i] == button then found = true; break end
            end
            if not found then rewardItemButtons[rewardItemID][#rewardItemButtons[rewardItemID] + 1] = button end
            local queryTip = _G.AtlasLootAchievementItemQueryTooltip
            if not queryTip then
                queryTip = CreateFrame("GameTooltip", "AtlasLootAchievementItemQueryTooltip", UIParent, "GameTooltipTemplate")
                queryTip:SetOwner(UIParent, "ANCHOR_NONE")
                _G.AtlasLootAchievementItemQueryTooltip = queryTip
            end
            queryTip:ClearLines()
            queryTip:SetHyperlink("item:" .. rewardItemID)
        end
    end

	if button.type ~= "secButton" then
        if rewardName then
            button.name:SetText(rewardName)
            button.extra:SetText(name or rewardText)
        else
		    button.name:SetText(AC_COLOR..name)
		    button.extra:SetText(rewardText)
        end
	end

	if not completed then
		button.icon:SetDesaturated(true)
		button.overlay:SetDesaturated(true)
	end

	button.icon:SetTexture(rewardIcon or icon)
	button.overlay:SetAchievementBorder(true, isGuild)

	
	if button.secButton then
		button.secButton:SetScale(ACHIEVEMENT_SCALE)
	end
return true
end

function AC.ShowToolTipFrame(button)

end
