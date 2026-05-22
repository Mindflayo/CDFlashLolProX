# CDFlashLolProX — agent notes

WoW Interface addon: center-screen cooldown flash on attempted use while on real CD (GCD filtered).

## Files

- `CDFlashLolProX.toc` — load order and metadata
- `CDFlashLolProXConfig.lua` — user configuration (`CDFlashLolProX_Config`)
- `CDFlashLolProX.lua` — implementation

## Cursor rules

Project-specific AI guidance lives in `.cursor/rules/`:

- `cdflashlolprox-project.mdc` — architecture (always on)
- `cdflashlolprox-lua.mdc` — main script patterns
- `cdflashlolprox-config-toc.mdc` — config and TOC

## Quick constraints

1. Never move user settings back into the main lua file.
2. Preserve GCD-vs-spell-cooldown distinction in `IsGCDOnly`.
3. Resolve spellbook index to spell ID before `GetSpellCooldown` in `CastSpell` hooks.
4. Keep changes minimal; no framework unless requested.
