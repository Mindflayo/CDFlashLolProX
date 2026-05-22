--[[
    CDFlashLolProX — user settings
    Edit the values below, save this file, then type /reload in-game.
]]

CDFlashLolProX_Config = {
    -- Icon flash (center of screen)
    ICON_SIZE = 50,           -- Width/height in pixels
    FADE_DURATION = 0.7,      -- Seconds until fully faded out
    CROP_ICON_BORDER = true,  -- true = tight crop (like action buttons); false = full icon texture

    -- Cooldown text
    FONT_NAME = "NumberFontNormalLarge", -- Blizzard font template name
    TEXT_SCALE = 2.0,         -- Size multiplier (keep FONT_NAME, change this to resize)
    TEXT_OFFSET_X = 0.0,      -- Horizontal offset from icon center
    TEXT_OFFSET_Y = 0.0,      -- Vertical offset from icon center
    TEXT_COLOR_R = 1,         -- Text color (0–1, or 0–255 — both work)
    TEXT_COLOR_G = 1,
    TEXT_COLOR_B = 1,

    -- Cooldown detection
    GCD_TOLERANCE = 0.15,     -- Ignore global cooldown shorter than GCD + this value
}
