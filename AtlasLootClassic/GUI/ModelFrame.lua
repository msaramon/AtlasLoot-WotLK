local AtlasLoot = _G.AtlasLoot
local GUI = AtlasLoot.GUI
local ModelFrame = {}
AtlasLoot.GUI.ModelFrame = ModelFrame
local AL = AtlasLoot.Locales

local next = next
local tonumber = tonumber
local type = type
local pcall = pcall

if not HasAlternateForm then
	function HasAlternateForm()
		return false
	end
end

local MAX_CREATURES_PER_ENCOUNTER = 9
local BUTTON_COUNT = 0

ModelFrame.SelectedCreature = nil
ModelFrame.creatureDisplayID = nil
local Creatures = {}
local cache = {}
local buttons = {}
local dragging = false
local dragX, dragY = 0, 0
local dragButton = nil
local currentFacing = 0
local currentPitch = 0
local currentVerticalOffset = 0
local currentZoom = 1.0
local currentBaseScale = 1.0
local cameraBase = nil
local cameraTarget = nil
local pendingCreatureRetry = nil
local currentIsDragon = false

-- Dragon-only camera profile. Uses the model's authored full-body camera
-- (camera 1, the same class of view used by dressing-room style previews)
-- instead of guessing camera coordinates from APIs not exposed on every 3.3.5 client.
local DRAGON_CAMERA = {
    cameraIndex = 1,
    baseScale = 0.30,
    hugeScale = 0.22,
    pitchLimit = 0.65,
    rotateSpeed = 0.010,
    pitchSpeed = 0.006,
    panSpeed = 0.010,
    minZoom = 0.65,
    maxZoom = 2.00,
}

local function IsDragonModel(info, name)
    local key = (tostring(name or "") .. " " .. tostring(info or "")):lower()
    if type(info) == "table" then
        key = key .. " " .. tostring(info[3] or "")
    end
    return key:find("dragon", 1, true) or key:find("drake", 1, true)
        or key:find("wyrm", 1, true) or key:find("frostwurm", 1, true)
        or key:find("sapphiron", 1, true) or key:find("sindragosa", 1, true)
        or key:find("valithria", 1, true)
end

local function ApplyDragonCamera(m)
    if not m then return end
    -- Camera 1 is the authored full-body camera; camera 0 is the tight portrait.
    if m.SetCamera then pcall(m.SetCamera, m, DRAGON_CAMERA.cameraIndex) end
    if m.SetFacing then pcall(m.SetFacing, m, currentFacing) end
    if m.SetPitch then pcall(m.SetPitch, m, currentPitch) end
end

local function ApplyModelScale(m)
    if m and m.SetModelScale then
        pcall(m.SetModelScale, m, currentBaseScale * currentZoom)
    end
end

-- Per-boss position overrides only. Model scale is left to the existing
-- model-family logic and is not changed for these encounters.
local BOSS_POSITION_OVERRIDES = {
    amanitar = { x = 0, y = 0, z = 0.14 },
    trollgore = { x = 0, y = 0, z = 0.12 },
    theprophettharonja = { x = 0, y = 0, z = 0.14 },
    tharonja = { x = 0, y = 0, z = 0.14 },
    krystallus = { x = 0, y = 0, z = 0.18 },
    meathook = { x = 0, y = 0, z = 0.12 },
}

local function GetBossPositionOverride(name)
    local bossKey = tostring(name or ""):lower():gsub("[^%a]", "")
    return BOSS_POSITION_OVERRIDES[bossKey]
end

local function GetModelBaseScale(info, name)
    local key = (tostring(info or "") .. " " .. tostring(name or "")):lower()
    -- WoW 3.3.5a does not expose an M2 model's bounding box to Lua.
    -- Use model-family framing defaults as an automatic first fit; user zoom
    -- remains a multiplier and is deliberately not reset by mouse interaction.
    if key:find("frostwurm", 1, true) or key:find("sapphiron", 1, true) then return DRAGON_CAMERA.hugeScale end
    if key:find("sindragosa", 1, true) or key:find("valithria", 1, true) then return 0.25 end
    if key:find("dragon", 1, true) or key:find("wyrm", 1, true) or key:find("drake", 1, true) then return DRAGON_CAMERA.baseScale end
    if key:find("iron giant", 1, true) or key:find("irongiant", 1, true) then return 0.32 end
    if key:find("giant", 1, true) or key:find("titan", 1, true) or key:find("kraken", 1, true) then return 0.34 end
    if key:find("marrowgar", 1, true) or key:find("festergut", 1, true) or key:find("rotface", 1, true) then return 0.46 end
    -- Humanoid and ordinary-sized creatures receive a conservative margin.
    return 0.64
end

local function CaptureCamera(m)
    cameraBase, cameraTarget = nil, nil
    if m and m.GetCameraPosition and m.GetCameraTarget then
        local ok1, x, y, z = pcall(m.GetCameraPosition, m)
        local ok2, tx, ty, tz = pcall(m.GetCameraTarget, m)
        if ok1 and ok2 and type(x) == "number" and type(y) == "number" and type(z) == "number"
            and type(tx) == "number" and type(ty) == "number" and type(tz) == "number" then
            local dx, dy, dz = x - tx, y - ty, z - tz
            local radius = math.sqrt(dx * dx + dy * dy + dz * dz)
            if radius > 0.001 then
                cameraBase = { x = x, y = y, z = z, radius = radius,
                    yaw = math.atan2(dy, dx), pitch = math.atan2(dz, math.sqrt(dx * dx + dy * dy)) }
                cameraTarget = { x = tx, y = ty, z = tz }
                if m.MakeCurrentCameraCustom then pcall(m.MakeCurrentCameraCustom, m) end
            end
        end
    end
end

local function ApplyCameraPitch(m)
    if cameraBase and cameraTarget and m.SetCameraPosition and m.SetCameraTarget then
        local c, t = cameraBase, cameraTarget
        local pitch = c.pitch + currentPitch
        local horizontal = c.radius * math.cos(pitch)
        local x = t.x + horizontal * math.cos(c.yaw)
        local y = t.y + horizontal * math.sin(c.yaw)
        local z = t.z + c.radius * math.sin(pitch)
        pcall(m.SetCameraTarget, m, t.x, t.y, t.z)
        pcall(m.SetCameraPosition, m, x, y, z)
    elseif m.SetPitch then
        pcall(m.SetPitch, m, currentPitch)
    end
end

local function GetButtonFromCache()
	local frame = next(cache)
	if frame then
		cache[frame] = nil
	end
	return frame
end

local function ClearButtonList()
	for i = 1, #buttons do
		local button = buttons[i]
		cache[button] = true
		button.info = nil
        if button.preview and button.preview.ClearModel then pcall(button.preview.ClearModel, button.preview) end
		button:Hide()
		buttons[i] = nil
	end
end

local function NormalizeModel(m, name)
    ApplyModelScale(m)
    local bossPosition = GetBossPositionOverride(name)
    local positionX = bossPosition and bossPosition.x or 0
    local positionY = bossPosition and bossPosition.y or 0
    currentVerticalOffset = bossPosition and bossPosition.z or 0
    if m.SetPosition then pcall(m.SetPosition, m, positionX, positionY, currentVerticalOffset) end
    if m.SetFacing then currentFacing = 0; pcall(m.SetFacing, m, currentFacing) end
    currentPitch = 0
    if m.SetPitch then pcall(m.SetPitch, m, currentPitch) end
    if m.SetRotation then pcall(m.SetRotation, m, 0) end
    if currentIsDragon then
        -- Do not use the generic/custom-camera path for dragons. Their M2
        -- camera 1 is the reliable full-body view on the 3.3.5 PlayerModel.
        ApplyDragonCamera(m)
        cameraBase, cameraTarget = nil, nil
    else
        CaptureCamera(m)
    end
end

local function ClearModel(m)
	if not m then return end
	if m.ClearModel then pcall(m.ClearModel, m) end
	if m.SetModel then pcall(m.SetModel, m, "") end
end

local function NormalizeModelPath(path)
    if type(path) ~= "string" then return path end
    local lower = path:lower()
    if lower:match("%.mdx$") or lower:match("%.mdl$") then
        path = path:sub(1, -5) .. ".m2"
    end
    return path
end

local function LoadModelPath(m, path)
    if type(path) ~= "string" or type(m.SetModel) ~= "function" then return false end
    path = NormalizeModelPath(path)
    local ok = pcall(m.SetModel, m, path)
    if not ok then return false end
    if type(m.GetModel) == "function" then
        local gotModel, currentModel = pcall(m.GetModel, m)
        if gotModel and type(currentModel) == "string" and currentModel ~= "" then
            return true
        end
    end
    -- On 3.3.5 the model can finish loading after this call; a successful
    -- SetModel call is therefore treated as accepted even if GetModel is blank.
    return true
end

local function TryLoadModel(m, info)
    if type(info) == "table" then
        local creatureID = tonumber(info[1])
        local displayID = tonumber(info[2])
        local fallbackPath = info[3]
        -- DisplayID is the client-side visual record and does not depend on CreatureCache.wdb.
        -- It also applies the correct texture variations, unlike a bare SetModel(path).
        if displayID and type(m.SetDisplayInfo) == "function" then
            local ok = pcall(m.SetDisplayInfo, m, displayID)
            if ok then
                if type(m.GetModel) ~= "function" then return true end
                local gotModel, currentModel = pcall(m.GetModel, m)
                if gotModel and type(currentModel) == "string" and currentModel ~= "" then
                    return true
                end
            end
        end
        if displayID and type(m.SetCreature) == "function" then
            -- Prefer the real NPC entry first: it gives the 3.3.5 client the
            -- best chance to select the correct CreatureDisplayInfo texture
            -- variations. A zero-entry lookup can resolve geometry while
            -- losing the NPC-specific skin on some client/cache combinations.
            if creatureID and creatureID > 0 then
                pcall(m.SetCreature, m, creatureID, displayID)
                if type(m.GetModel) == "function" then
                    local ok, currentModel = pcall(m.GetModel, m)
                    if ok and type(currentModel) == "string" and currentModel ~= "" then
                        return true
                    end
                end
            end
            -- Fallback: resolve the DisplayID without an NPC cache entry.
            pcall(m.SetCreature, m, 0, displayID)
            if type(m.GetModel) == "function" then
                local ok, currentModel = pcall(m.GetModel, m)
                if ok and type(currentModel) == "string" and currentModel ~= "" then
                    return true
                end
            end
        end
        -- In WotLK 3.3.5a ModelFrame has no SetDisplayInfo API. If the NPC is
        -- absent from CreatureCache.wdb, resolve DisplayID -> ModelID -> ModelName
        -- from the client DBC table and load the real model path directly.
        if type(fallbackPath) ~= "string" and displayID and AtlasLootBossDisplayPathDB then
            fallbackPath = AtlasLootBossDisplayPathDB[displayID]
        end
        if type(fallbackPath) == "string" then
            return LoadModelPath(m, fallbackPath)
        end
        return false
    end
	if type(info) == "string" and (info:lower():find(".m2", 1, true) or info:lower():find(".mdx", 1, true) or info:lower():find(".mdl", 1, true)) then
		return LoadModelPath(m, info)
	end

	local id = tonumber(info)
	if not id then return false end

	-- WotLK 3.3.5a uses SetCreature(creatureID, displayID) for textured creature models.
	if ModelFrame.DisplayType == "display" then
		if type(m.SetDisplayInfo) == "function" then
			local ok = pcall(m.SetDisplayInfo, m, id)
			if ok then return true end
		end
		-- WotLK 3.3.5 has no SetDisplayInfo API. Resolve the DisplayID to
		-- its .m2 asset path instead of clearing the preview as WeakAuras does.
		local path = AtlasLootBossDisplayPathDB and AtlasLootBossDisplayPathDB[id]
		if path then return LoadModelPath(m, path) end
		return false
	end

	if type(m.SetCreature) == "function" then
		local ok = pcall(m.SetCreature, m, id)
		if ok then return true end
	end
	-- Last-resort compatibility for data sets that actually contain display IDs.
	if type(m.SetDisplayInfo) == "function" then
		local ok = pcall(m.SetDisplayInfo, m, id)
		if ok then return true end
	end
	return false
end

-- A creature query can populate CreatureCache.wdb only after the client has
-- received its full NPC query response. Retry SetCreature once after the model
-- path has had time to load; if the cache is now available this replaces a
-- bare/untextured SetModel preview with the proper DBC texture variation.
local function RetryCreatureWithCache(m, info, buttonName)
    if type(info) ~= "table" or not m or type(m.SetCreature) ~= "function" then return false end
    local creatureID, displayID = tonumber(info[1]), tonumber(info[2])
    if not creatureID or not displayID then return false end
    local path = type(info[3]) == "string" and info[3] or (AtlasLootBossDisplayPathDB and AtlasLootBossDisplayPathDB[displayID])
    -- Re-issue the NPC-aware lookup after the client has had time to populate
    -- CreatureCache.wdb. This can replace an unskinned direct model fallback.
    pcall(m.SetCreature, m, creatureID, displayID)
    local hasModel = false
    if type(m.GetModel) == "function" then
        local got, current = pcall(m.GetModel, m)
        hasModel = got and type(current) == "string" and current ~= ""
    end
    if hasModel then
        currentBaseScale = GetModelBaseScale(info, buttonName)
        NormalizeModel(m, buttonName)
        return true
    end
    if type(path) == "string" then LoadModelPath(m, path) end
    return false
end

function ModelFrame.ButtonOnClick(self)
	if ModelFrame.SelectedCreature then
		ModelFrame.SelectedCreature:Enable()
	end

	local model = ModelFrame.frame
	local info = self.displayInfo
	if model and info ~= nil then
        currentZoom = 1.0
        currentFacing, currentPitch, currentVerticalOffset = 0, 0, 0
        currentIsDragon = IsDragonModel(info, self.name) and true or false
        dragging, dragButton = false, nil
		ClearModel(model)
		local loaded = TryLoadModel(model, info)
		if loaded then
			currentZoom = 1.0
			currentBaseScale = GetModelBaseScale(info, self.name)
			NormalizeModel(model, self.name)
            pendingCreatureRetry = type(info) == "table" and { info = info, name = self.name, elapsed = 0 } or nil
			ModelFrame.creatureDisplayID = info
		else
			ModelFrame.creatureDisplayID = nil
			ClearModel(model)
		end
	end

	ModelFrame.SelectedCreature = self
	self:Disable()
end

local function GetSelectorPath(info)
    if type(info) == "string" then return NormalizeModelPath(info) end
    if type(info) == "table" then
        local path = info[3]
        local displayID = tonumber(info[2])
        if type(path) ~= "string" and displayID and AtlasLootBossDisplayPathDB then
            path = AtlasLootBossDisplayPathDB[displayID]
        end
        return type(path) == "string" and NormalizeModelPath(path) or nil
    end
    local id = tonumber(info)
    return id and AtlasLootBossDisplayPathDB and AtlasLootBossDisplayPathDB[id] or nil
end

local function UpdateSelectorPreview(button, info)
    if not button.preview then
        button.preview = CreateFrame("PlayerModel", nil, button)
        button.preview:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -2)
        button.preview:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)
        button.preview:SetFrameLevel(button:GetFrameLevel() + 1)
        button.preview:EnableMouse(false)
    end
    local preview = button.preview
    if preview.ClearModel then pcall(preview.ClearModel, preview) end
    local loaded = false
    if type(info) == "table" then
        local npcID, displayID = tonumber(info[1]), tonumber(info[2])
        if npcID and displayID and preview.SetCreature then
            local ok = pcall(preview.SetCreature, preview, npcID, displayID)
            if ok and preview.GetModel then
                local got, model = pcall(preview.GetModel, preview)
                loaded = got and type(model) == "string" and model ~= ""
            end
        end
    end
    if not loaded then
        local path = GetSelectorPath(info)
        if path and preview.SetModel then pcall(preview.SetModel, preview, path) end
    end
    if preview.SetModelScale then pcall(preview.SetModelScale, preview, 0.42) end
    if preview.SetFacing then pcall(preview.SetFacing, preview, 0.35) end
    preview:Show()
end

function ModelFrame:AddButton(name, desc, displayInfo)
    local button = GetButtonFromCache()
    if not button then
        BUTTON_COUNT = BUTTON_COUNT + 1
        local frameName = "AtlasLoot-GUI-ModelFrame-Button" .. BUTTON_COUNT
        button = CreateFrame("Button", frameName, ModelFrame.frame, "AtlasLootCreatureButtonTemplate")
    end
    button:Show()
    buttons[#buttons + 1] = button
    button.displayInfo = displayInfo
    button.name = name
    button.description = desc
    button:ClearAllPoints()

    -- One boss needs no selector. Multi-creature encounters use a compact
    -- two-column grid of live 3D portrait previews in the viewport's upper-right.
    if button.creature then button.creature:Hide() end
    if button.SetNormalTexture then button:SetNormalTexture("Interface\\Buttons\\UI-Quickslot2") end
    if button.SetHighlightTexture then button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD") end
    if button.SetPushedTexture then button:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress") end
    if #buttons == 1 then
        button:SetSize(1, 1)
        button:SetPoint("TOPLEFT", ModelFrame.frame, "TOPLEFT", 0, -10)
        button:Hide()
        ModelFrame.ButtonOnClick(button)
    else
        -- Reveal the first tile as soon as a second model exists.
        if #buttons == 2 then
            local first = buttons[1]
            first:Show()
            first:SetSize(54, 54)
            first:ClearAllPoints()
            first:SetPoint("TOPRIGHT", ModelFrame.frame, "TOPRIGHT", -8, -8)
            UpdateSelectorPreview(first, first.displayInfo)
        end
        button:SetSize(54, 54)
        local selectorIndex = #buttons - 1
        local selectorColumn = selectorIndex % 2
        local selectorRow = math.floor(selectorIndex / 2)
        button:SetPoint("TOPRIGHT", ModelFrame.frame, "TOPRIGHT", -8 - (selectorColumn * 58), -8 - (selectorRow * 58))
        UpdateSelectorPreview(button, displayInfo)
    end
    return button
end

function ModelFrame:Create()
	if self.frame then return end
	local frameName = "AtlasLoot_GUI-ModelFrame"

	-- Match the upstream AtlasLoot architecture: the model widget itself is
	-- the displayed frame (not a PlayerModel nested inside a plain Frame).
	-- This also avoids the invisible-child/layout issue in the previous port.
	self.frame = CreateFrame("PlayerModel", frameName, GUI.frame)
	local frame = self.frame
	frame:ClearAllPoints()
	frame:SetParent(GUI.frame)
	-- Use the actual AtlasLoot preview viewport. The old fixed 560x450 region
	-- extended beyond the visible item panel on many UI scales and clipped models.
	frame:SetAllPoints(GUI.frame.contentFrame.itemBG)
	frame.minZoom = 0.0
	frame.maxZoom = 1.0
	if frame.SetModelScale then pcall(frame.SetModelScale, frame, currentZoom) end
	frame:EnableMouse(true)
	frame:EnableMouseWheel(true)
	frame:SetScript("OnMouseWheel", function(self, delta)
        local minZoom = currentIsDragon and DRAGON_CAMERA.minZoom or 0.35
        local maxZoom = currentIsDragon and DRAGON_CAMERA.maxZoom or 3.0
        currentZoom = math.max(minZoom, math.min(maxZoom, currentZoom + delta * 0.10))
		ApplyModelScale(self)
	end)
	-- Dressing-Room style 3D controls:
	-- Left drag = orbit horizontally and vertically; right drag = move model up/down.
	frame:SetScript("OnMouseDown", function(self, button)
		if button == "LeftButton" or button == "RightButton" then
            if not currentIsDragon and not cameraBase then CaptureCamera(self) end
			dragging = true
			dragButton = button
			dragX, dragY = GetCursorPosition()
		end
	end)
	frame:SetScript("OnMouseUp", function()
		dragging = false
		dragButton = nil
	end)
	frame:SetScript("OnHide", function()
		dragging = false
		dragButton = nil
	end)
	frame:SetScript("OnUpdate", function(self, elapsed)
        if pendingCreatureRetry then
            local retry = pendingCreatureRetry
            retry.elapsed = retry.elapsed + (elapsed or 0)
            if retry.elapsed >= (retry.nextAt or 0.45) then
                retry.attempts = (retry.attempts or 0) + 1
                if RetryCreatureWithCache(self, retry.info, retry.name) or retry.attempts >= 4 then
                    pendingCreatureRetry = nil
                else
                    local retryDelays = { 0.45, 1.0, 2.0, 3.5 }
                    retry.nextAt = retryDelays[retry.attempts + 1] or 3.5
                end
            end
        end
		if not dragging then return end
		if dragButton ~= "LeftButton" and dragButton ~= "RightButton" then
			dragging = false
			dragButton = nil
			return
		end
		if not IsMouseButtonDown(dragButton) then
			dragging = false
			dragButton = nil
			return
		end
		local x, y = GetCursorPosition()
		local scale = self:GetEffectiveScale() or 1
		local dx, dy = (x - dragX) / scale, (y - dragY) / scale
		dragX, dragY = x, y
		if dragButton == "LeftButton" then
            if currentIsDragon then
                currentFacing = currentFacing + dx * DRAGON_CAMERA.rotateSpeed
                currentPitch = math.max(-DRAGON_CAMERA.pitchLimit,
                    math.min(DRAGON_CAMERA.pitchLimit, currentPitch + dy * DRAGON_CAMERA.pitchSpeed))
                ApplyDragonCamera(self)
            else
                currentFacing = currentFacing + dx * 0.01
                currentPitch = math.max(-1.35, math.min(1.35, currentPitch + dy * 0.008))
                if self.SetFacing then pcall(self.SetFacing, self, currentFacing) end
                if cameraBase and cameraTarget then
                    ApplyCameraPitch(self)
                elseif self.SetPitch then
                    pcall(self.SetPitch, self, currentPitch)
                end
            end
		elseif dragButton == "RightButton" then
            currentVerticalOffset = currentVerticalOffset + dy * (currentIsDragon and DRAGON_CAMERA.panSpeed or 0.01)
            if self.SetPosition then pcall(self.SetPosition, self, 0, 0, currentVerticalOffset) end
		end
	end)
	frame.Refresh = ModelFrame.Refresh
	frame.Clear = ModelFrame.Clear
	frame:Hide()
	ModelFrame.creatureDisplayID = nil
end

function ModelFrame:Show()
	if not ModelFrame.frame then ModelFrame:Create() end
	if not ModelFrame.frame:IsShown() or GUI.frame.contentFrame.shownFrame ~= ModelFrame.frame then
		GUI:HideContentFrame()
		ModelFrame.frame:Show()
		GUI.frame.contentFrame.shownFrame = ModelFrame.frame
	end
	if self.DisplayIDs then
		self:SetDisplayID(self.DisplayIDs)
	else
		return GUI.ItemFrame:Show()
	end
end

function ModelFrame:Refresh()
	if not ModelFrame.frame then ModelFrame:Create() end
	ModelFrame:Show()
end

function ModelFrame:SetDisplayID(displayID)
    if not self.frame then ModelFrame:Create() end
    ClearButtonList()
    wipe(Creatures)
    ModelFrame.SelectedCreature = nil
    pendingCreatureRetry = nil
    if not displayID then
        ModelFrame.frame:Hide()
        return
    end
    local count = #displayID
    if not ModelFrame.ShowModelSelector and count > 1 then count = 1 end
    for k = 1, count do
        local v = displayID[k]
        ModelFrame:AddButton(v[2], v[3], v[1])
    end
end

function ModelFrame.Clear()
	ClearButtonList()
	if ModelFrame.frame then
		ClearModel(ModelFrame.frame)
		ModelFrame.creatureDisplayID = nil
        pendingCreatureRetry = nil
		ModelFrame.frame:Hide()
	end
end
