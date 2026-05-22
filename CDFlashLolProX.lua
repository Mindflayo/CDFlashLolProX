local C = CDFlashLolProX_Config

local function ConfigColor(value)
    if value > 1 then
        return value / 255
    end
    return value
end

local ICON_SIZE = C.ICON_SIZE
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

local ADDON_NAME = "CDFlashLolProX"
local flash = CreateFrame("Frame", ADDON_NAME .. "Flash", UIParent)
flash:SetSize(ICON_SIZE, ICON_SIZE)
flash:SetPoint("CENTER")
flash:Hide()
flash:SetFrameStrata("HIGH")

local icon = flash:CreateTexture(nil, "ARTWORK")
icon:SetAllPoints(flash)

if CROP_ICON_BORDER then
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end

local cdText = flash:CreateFontString(nil, "OVERLAY", FONT_NAME)
cdText:SetTextScale(TEXT_SCALE)
cdText:SetPoint("CENTER", flash, "CENTER", TEXT_OFFSET_X, TEXT_OFFSET_Y)
cdText:SetTextColor(TEXT_COLOR_R, TEXT_COLOR_G, TEXT_COLOR_B)

local fadeElapsed = 0
local cooldownSource = nil -- "action" + slot, or "spell" + spellID

local function GetGCDDuration()
    if type(GetGCD) == "function" then
        local gcd = GetGCD()
        if gcd and gcd > 0 then
            return gcd
        end
    end
    return 1.5
end

-- WoW reports the GCD on abilities that have no spell cooldown of their own.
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

local function GetRemaining()
    if not cooldownSource then
        return 0
    end
    if cooldownSource.kind == "action" then
        return GetCooldownFromAction(cooldownSource.id)
    end
    if cooldownSource.kind == "spell" then
        return GetCooldownFromSpell(cooldownSource.id)
    end
    return 0
end

local function StopFade()
    flash:SetScript("OnUpdate", nil)
    flash:Hide()
    cooldownSource = nil
end

local function ShowFlash(texture, source)
    if not texture then
        return
    end

    icon:SetTexture(texture)
    cooldownSource = source

    local remaining = GetRemaining()
    cdText:SetText(FormatCooldown(remaining))

    fadeElapsed = 0
    flash:SetAlpha(1)
    flash:Show()

    flash:SetScript("OnUpdate", function(_, elapsed)
        fadeElapsed = fadeElapsed + elapsed

        local rem = GetRemaining()
        if rem > 0 then
            cdText:SetText(FormatCooldown(rem))
        end

        local alpha = 1 - (fadeElapsed / FADE_DURATION)
        if alpha <= 0 then
            StopFade()
            return
        end
        flash:SetAlpha(alpha)
    end)
end

local function IsActionOnCooldown(slot)
    return GetCooldownFromAction(slot) > 0.05
end

local function IsSpellOnCooldown(spellID)
    return spellID and GetCooldownFromSpell(spellID) > 0.05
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

local function FlashAction(slot)
    if not IsActionOnCooldown(slot) then
        return
    end
    local texture = GetActionTexture(slot)
    ShowFlash(texture, { kind = "action", id = slot })
end

local function FlashSpell(spellID)
    if not IsSpellOnCooldown(spellID) then
        return
    end
    local texture = GetSpellTexture(spellID)
    ShowFlash(texture, { kind = "spell", id = spellID })
end

-- Action bar clicks (most common path)
hooksecurefunc("UseAction", function(slot)
    FlashAction(slot)
end)

-- Spellbook / macro CastSpell paths (TBC / Classic)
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
