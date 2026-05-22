# CDFlashLolProX

When you press a spell that is **still on cooldown**, a picture of that spell and the time left appear in the **middle of your screen**, then slowly fade away.

If you press several spells on cooldown one after another, you can see **more than one icon at a time** (up to a limit you can change in settings).

---

## Install

1. Download this addon (green **Code** button → **Download ZIP** on GitHub).
2. Unzip it. You should get a folder named **`CDFlashLolProX`**.
3. Put that folder here (create the folders if they don’t exist):

   `World of Warcraft` → `_anniversary_` → `Interface` → `AddOns`

   Full path example:

   `World of Warcraft/_anniversary_/Interface/AddOns/CDFlashLolProX`

   > On some installs the middle folder may be `_classic_` or similar instead of `_anniversary_`. Use the one your game already has, with an `AddOns` folder inside.

4. Open WoW. On the character screen, click **AddOns** and turn on **CDFlashLolProX**.
5. Enter the game.

---

## Change settings (optional)

1. Open the addon folder on your computer.
2. Open **`CDFlashLolProXConfig.lua`** with Notepad (or any text editor).
3. Change the numbers you care about (see below).
4. Save the file.
5. In WoW, type **`/reload`** and press Enter.

### Settings you might want to change

| Setting | What it does | Default |
|---------|----------------|---------|
| `MAX_ICONS` | How many icons can show at once | `3` |
| `ICON_SIZE` | How big each icon is | `50` |
| `ICON_SPACING` | Space between icons (0 = touching) | `0` |
| `FADE_DURATION` | How long until the icon fades away (seconds) | `0.7` |
| `TEXT_SCALE` | How big the cooldown numbers are | `2.0` |

**Only show one icon at a time?** Set:

```lua
MAX_ICONS = 1,
```

**Bigger icons and slower fade?** For example:

```lua
ICON_SIZE = 70,
FADE_DURATION = 1.2,
```

Leave everything else as-is if you’re not sure.

---

## Problems?

- Addon not in the list → folder name must be exactly **`CDFlashLolProX`** and it must sit inside **`Interface/AddOns`**.
- No effect in game → make sure the addon is **enabled** on the character screen, then `/reload`.
- After editing settings → always **`/reload`** in game.

---

## Version

Current version: **1.0.1**
