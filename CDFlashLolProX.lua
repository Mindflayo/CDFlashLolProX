local C = CDFlashLolProX_Config

local function ConfigColor(value)
    if value > 1 then
        return value / 255
    end
    return value
end

local MAX_ICONS = math.max(1, C.MAX_ICONS or 3)
local ICON_SIZE = C.ICON_SIZE
local ICON_SPACING = C.ICON_SPACING or 8
local FADE_DURATION = C.FADE_DURATION
local CROP_ICON_BORDER = C.CROP_ICON_BORDER
local FONT_NAME = C.FONT_NAME
local TEXT_SCALE = C.TEXT_SCALE
local TEXT_OFFSET_X = C.TEXT_OFFSET_X
local TEXT_OFFSET_Y = C.TEXT_OFFSET_Y
local TEXT_COLOR_R = ConfigColor(C.TEXT_COLOR_R)
local TEXT_COLOR_G = ConfigColor(C.TEXT_COLOR_G)
local TEXT_COLOR_B = ConfigColor(C.TEXT_COLOR_B)
local GCD_TOLERANCE = C.GCD_TOLERANCE

local COOLDOWN_MIN_REMAINING = 0.05

local ADDON_NAME = "CDFlashLolProX"
local container = CreateFrame("Frame", ADDON_NAME .. "Container", UIParent)
container:SetPoint("CENTER")
container:Hide()
container:SetFrameStrata("HIGH")

local pool = {}
local activeByKey = {}
local activeOrder = {}

local function GetGCDDuration()
    if type(GetGCD) == "function" then
        local gcd = GetGCD()
        if gcd and gcd > 0 then
            return gcd
        end
    end
    return 1.5
end

local function IsGCDOnly(start, duration)
    if not duration or duration <= 0 then
        return false
    end
    return duration <= (GetGCDDuration() + GCD_TOLERANCE)
end

local function FormatCooldown(remaining)
    if remaining <= 0 then
        return ""
    end
    if remaining >= 60 then
        return string.format("%dm", math.ceil(remaining / 60))
    end
    if remaining >= 10 then
        return string.format("%d", math.ceil(remaining))
    end
    return string.format("%.1f", remaining)
end

local function GetCooldownFromAction(slot)
    local start, duration = GetActionCooldown(slot)
    if not duration or duration <= 0 or IsGCDOnly(start, duration) then
        return 0
    end
    return (start + duration) - GetTime()
end

local function GetCooldownFromSpell(spellID)
    local start, duration = GetSpellCooldown(spellID)
    if not duration or duration <= 0 or IsGCDOnly(start, duration) then
        return 0
    end
    return (start + duration) - GetTime()
end

local function GetRemaining(source)
    if not source then
        return 0
    end
    if source.kind == "action" then
        return GetCooldownFromAction(source.id)
    end
    if source.kind == "spell" then
        return GetCooldownFromSpell(source.id)
    end
    return 0
end

local function GetCooldownKey(source)
    if source.kind == "spell" then
        return "spell:" .. source.id
    end
    if source.kind == "action" then
        local actionType, id = GetActionInfo(source.id)
        if actionType == "spell" then
            return "spell:" .. id
        end
        if actionType == "item" then
            return "item:" .. id
        end
        return "action:" .. source.id
    end
end

local function CreateIconSlot(index)
    local slot = CreateFrame("Frame", ADDON_NAME .. "Slot" .. index, container)
    slot:SetSize(ICON_SIZE, ICON_SIZE)

    slot.icon = slot:CreateTexture(nil, "ARTWORK")
    slot.icon:SetAllPoints(slot)
    if CROP_ICON_BORDER then
        slot.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end

    slot.cdText = slot:CreateFontString(nil, "OVERLAY", FONT_NAME)
    slot.cdText:SetTextScale(TEXT_SCALE)
    slot.cdText:SetPoint("CENTER", slot, "CENTER", TEXT_OFFSET_X, TEXT_OFFSET_Y)
    slot.cdText:SetTextColor(TEXT_COLOR_R, TEXT_COLOR_G, TEXT_COLOR_B)
    slot:Hide()

    return slot
end

for i = 1, MAX_ICONS do
    pool[i] = CreateIconSlot(i)
end

local function LayoutIcons()
    local count = #activeOrder
    if count == 0 then
        container:SetSize(ICON_SIZE, ICON_SIZE)
        return
    end

    local width = count * ICON_SIZE + (count - 1) * ICON_SPACING
    container:SetSize(width, ICON_SIZE)

    for i, key in ipairs(activeOrder) do
        local entry = activeByKey[key]
        local slot = entry.frame
        slot:ClearAllPoints()
        slot:SetPoint("LEFT", container, "LEFT", (i - 1) * (ICON_SIZE + ICON_SPACING), 0)
        slot:Show()
    end
end

local function UpdateEntryText(entry)
    entry.frame.cdText:SetText(FormatCooldown(GetRemaining(entry.cooldownSource)))
end

local function RemoveEntry(key)
    local entry = activeByKey[key]
    if not entry then
        return
    end

    for i, k in ipairs(activeOrder) do
        if k == key then
            table.remove(activeOrder, i)
            break
        end
    end

    activeByKey[key] = nil
    entry.frame:SetScript("OnUpdate", nil)
    entry.frame:Hide()
    entry.frame:SetAlpha(1)
end

local function FindUnusedPoolFrame()
    local used = {}
    for _, entry in pairs(activeByKey) do
        used[entry.frame] = true
    end
    for _, slot in ipairs(pool) do
        if not used[slot] then
            return slot
        end
    end
end

local function StopContainerUpdate()
    container:SetScript("OnUpdate", nil)
    container:Hide()
end

local function OnContainerUpdate(_, elapsed)
    local removed = false

    for i = #activeOrder, 1, -1 do
        local key = activeOrder[i]
        local entry = activeByKey[key]
        if entry then
            entry.fadeElapsed = entry.fadeElapsed + elapsed

            local rem = GetRemaining(entry.cooldownSource)
            if rem > 0 then
                entry.frame.cdText:SetText(FormatCooldown(rem))
            end

            local alpha = 1 - (entry.fadeElapsed / FADE_DURATION)
            if alpha <= 0 then
                RemoveEntry(key)
                removed = true
            else
                entry.frame:SetAlpha(alpha)
            end
        end
    end

    if removed then
        LayoutIcons()
    end

    if #activeOrder == 0 then
        StopContainerUpdate()
    end
end

local function StartContainerUpdate()
    container:Show()
    container:SetAlpha(1)
    container:SetScript("OnUpdate", OnContainerUpdate)
end

local function ShowFlash(key, texture, source)
    if not texture or not key then
        return
    end

    local existing = activeByKey[key]
    if existing then
        existing.cooldownSource = source
        existing.fadeElapsed = 0
        existing.frame.icon:SetTexture(texture)
        existing.frame:SetAlpha(1)
        existing.frame:Show()
        UpdateEntryText(existing)
        StartContainerUpdate()
        return
    end

    local frame
    if #activeOrder >= MAX_ICONS then
        local oldestKey = activeOrder[1]
        local oldest = activeByKey[oldestKey]
        frame = oldest.frame
        RemoveEntry(oldestKey)
    else
        frame = FindUnusedPoolFrame()
    end

    if not frame then
        return
    end

    activeByKey[key] = {
        frame = frame,
        cooldownSource = source,
        fadeElapsed = 0,
    }
    table.insert(activeOrder, key)

    frame.icon:SetTexture(texture)
    frame:SetAlpha(1)
    frame:Show()
    UpdateEntryText(activeByKey[key])

    LayoutIcons()
    StartContainerUpdate()
end

local function IsActionOnCooldown(slot)
    return GetCooldownFromAction(slot) > COOLDOWN_MIN_REMAINING
end

local function IsSpellOnCooldown(spellID)
    return spellID and GetCooldownFromSpell(spellID) > COOLDOWN_MIN_REMAINING
end

local function ResolveSpellID(spellIndex, bookType)
    if GetSpellBookItemInfo then
        local _, id = GetSpellBookItemInfo(spellIndex, bookType or BOOKTYPE_SPELL)
        return id
    end
    if GetSpellInfo then
        return select(7, GetSpellInfo(spellIndex, bookType or BOOKTYPE_SPELL))
    end
end

local function FlashSource(texture, source)
    local key = GetCooldownKey(source)
    ShowFlash(key, texture, source)
end

local function FlashAction(slot)
    if not IsActionOnCooldown(slot) then
        return
    end
    local texture = GetActionTexture(slot)
    FlashSource(texture, { kind = "action", id = slot })
end

local function FlashSpell(spellID)
    if not IsSpellOnCooldown(spellID) then
        return
    end
    local texture = GetSpellTexture(spellID)
    FlashSource(texture, { kind = "spell", id = spellID })
end

hooksecurefunc("UseAction", function(slot)
    FlashAction(slot)
end)

if CastSpell then
    hooksecurefunc("CastSpell", function(spellIndex, bookType)
        local spellID = ResolveSpellID(spellIndex, bookType)
        if spellID then
            FlashSpell(spellID)
        end
    end)
end

if CastSpellByName then
    hooksecurefunc("CastSpellByName", function(spellName)
        local _, _, spellID = GetSpellInfo(spellName)
        if spellID then
            FlashSpell(spellID)
        end
    end)
end

if CastSpellByID then
    hooksecurefunc("CastSpellByID", function(spellID)
        FlashSpell(spellID)
    end)
end
