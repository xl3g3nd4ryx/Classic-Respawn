# Classic Respawn

**Brings the respawn system from the older GTA games to GTA 6 story mode.**

Version 1.0

Die, and you wake up outside the nearest hospital with a bill to pay. Get arrested, and you walk out of the nearest police station with a lighter wallet and no weapons.

## Features

- **32 hand-placed respawn points** across the map: 15 medical (hospitals, clinics and fire stations) and 17 police (stations, sheriff, highway patrol, Coast Guard and the state prison).
- **Death:** $1,000 in medical fees. You keep your weapons.
- **Arrest:** $2,500 bribe for each wanted star, and your weapons are confiscated.
- **Only takes cash you're carrying.** Your bank balance is never touched, and the rest of your cash stays with you.
- **Messages in the style of the game's own cash popup:** small red text on the right side of the screen, with no box.
- **Missions are left alone.** The game's own respawn and retry work as normal.

What you'll see on screen:

| Death | Arrest (two stars) |
| --- | --- |
| Port Gellhorn Hospital | Port Gellhorn Police |
| Medical fees -$1,000 | Weapons confiscated |
| | Bribe -$5,000 |

![Message after an arrest: Vice-Dale Police (Crosstown), Weapons confiscated, Bribe -$2,500](arrest-message.png)

## Requirements

- GTA 6 build 1.0.2.1, offline story mode
- VISE script loader (made and tested with 1.2.5)

Built and tested on Vodka Continued v1.1.5. Other setups are untested.

## Installation

1. Back up your save.
2. Put `classic_respawn.luau` directly in your `scripts` folder, not in a subfolder.
3. Start the game. There's no on-screen message, but `vise.log` will show "Classic Respawn 1.0 loaded, 32 places".

**To update,** replace the file with the new one. Keep only one copy in `scripts`, because VISE runs every `.luau` file in there, whatever its name. Any settings you changed need to be set again.

**To uninstall,** delete the file.

## Settings

Open `classic_respawn.luau` in a text editor and change the values at the top. Saving the file reloads the mod, so you don't need to restart the game.

### Penalties

| Setting | Default | What it does |
| --- | --- | --- |
| `hospital_fee` | `1000` | Cost of dying |
| `arrest_bribe` | `2500` | Cost per wanted star when arrested |
| `death_lose_weapons` | `false` | Also lose your weapons when you die |
| `arrest_lose_weapons` | `true` | Lose your weapons when arrested |
| `keep_other_cash` | `true` | Give back any other wallet cash the game takes |

### Screen and messages

| Setting | Default | What it does |
| --- | --- | --- |
| `extra_black` | `0.5` | Seconds of extra black screen after the area loads. Raise it if you see scenery popping in |
| `hide_game_respawn` | `false` | Hide the game's own respawn scene behind a longer black screen, about 20 seconds |
| `quiet_cash_popups` | `true` | Keep the game's own cash popups away, so you only see the mod's message |
| `message_size` | `26` | Size of the message. `26` matches the game's own cash popup |
| `message_top` | `0.396` | How far down the first line is: `0` is the top of the screen, `1` the bottom |
| `message_right` | `0.067` | Space between the text and the right edge, as a part of the screen height |
| `message_bold` | `false` | `true` makes the letters thicker |

### Testing and troubleshooting

Leave these off for normal play.

| Setting | Default | What it does |
| --- | --- | --- |
| `preview_message` | `false` | Keep showing example messages, to try out the size and position of the text |
| `detailed_log` | `false` | Write every step to `vise.log` |
| `test_spawns` | `false` | Page Down starts or stops a tour that tests every respawn point, free of charge. Delete marks the current one as bad |
| `setup` | `false` | Page Down takes you to each respawn point in turn. Delete moves that point to where you're standing |

## Good to know

- You'll briefly see the game's own respawn scene before you're moved.
- **Don't save or quit after dying or during an arrest.** Your cash is set aside until you reach the hospital or station, so your wallet shows $0 for a while.
- Don't run it alongside other mods that change where you respawn, such as RealDeath.
- Game or VISE updates may break it until the mod is updated.

## Something not working?

- **Not loading:** check that the file is directly in `scripts` and still ends in `.luau`, then look for "Classic Respawn" in `vise.log`.
- **Nothing happens after you die or get arrested:** during missions, that's how it's meant to work.
- **Still running after you removed it:** look for another copy in `scripts`, even under a different name.
- **Reporting a problem:** set `detailed_log = true`, make the problem happen again, and include the "classic-respawn" lines from `vise.log`.

## Credits

- **Idea, spawn points and in-game testing:** xl3g3nd4ryx
- **Script** written with Claude
- **Weapon names and IDs** come from [VISE](https://github.com/letilav0/VISE) by letilav0 (MIT license)
- **Some locations** were found using GTA VI Landmarks Data ([map.gtadb.org](https://map.gtadb.org), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)) and gta6streets.com. The respawn points themselves were recorded in the game.

## License

The mod is released under the [MIT License](LICENSE), copyright (c) 2027 xl3g3nd4ryx. Material from others keeps its own license:

- **Weapon names and IDs from VISE:** MIT license, copyright (c) 2026 letilav0
- **GTA VI Landmarks Data:** CC BY 4.0, copyright (c) 2025-2026 GTADB.ORG and contributors

See `credits.txt` for all sources and licenses. Keep `LICENSE` and `credits.txt` with the mod when you share it.

Unofficial, non-commercial fan mod. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.
