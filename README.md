# Everyone Hates You

**Press one button. The whole city wants you dead. Survive as long as you can.**

A story mode mod for GTA VI (build 1.0.2.1), written in Luau for [VISE](https://github.com/letilav0/VISE).

> "You put pineapple on the pizza!"
> — a stranger, right before hitting you

## What happens

- **Everyone attacks.** People around you stop what they are doing and come for you. The anger spreads from person to person, street by street.
- **Nobody runs away.** They are told to fight, always.
- **Cars aim at you.** Drivers leave their route, lead your movement and try to run you over. If they get stuck, they get out and finish on foot.
- **Five stars**, a thunderstorm, bigger crowds and more traffic from the first second.
- **They have reasons.** You never returned the shopping cart. You spoiled the ending.
- **A timer and a record.** Beat your best time.

Press the button again and the city forgives you. For now.

## Controls

| | Keyboard | Controller |
|---|---|---|
| Start / stop | `F9` | `L1` + `D-pad left` (`LB` + `D-pad left`) |

PlayStation controllers work: buttons are read through the game.

## Install

1. Install [VISE](https://github.com/letilav0/VISE/releases) 0.8.0 in your runner folder.
2. Copy `scripts/everyone_hates_you.luau` into the `scripts` folder next to your runner's `.exe`.
3. Start the game, load your story and press `F9` in a busy street.

Save your game first, and turn off god mode: you can't lose if you can't die.

## Settings

They are at the top of the file. Save it while the game runs and VISE reloads the mod.

| Setting | Default | |
|---|---|---|
| `language` | `"en"` | `"en"` or `"fr"` |
| `max` | `120` | People after you at once. **Lower it if the game gets slow.** |
| `crowd` / `traffic` | `3` / `2` | How many more people and cars in the streets |
| `cars` | `true` | Drivers try to run you over |
| `carSpeed` | `40` | In metres per second |
| `police` | `true` | Five stars from the start |
| `storm` | `true` | Thunderstorm while it lasts |

## Add your own insults

The lines people shout are in `TEXT`, at the top of the file. Open an issue or a pull request with your best ones. New languages are welcome too.

## Good to know

- Story mode only.
- The game only creates people in the streets around you, so that is how far the anger can go. Keep moving and new people join in.
- Tested with VISE 0.8.0 on VODKA.
- Every 5 seconds the mod writes a line starting with `[EHY]` in `vise.log`. Please include those lines when you report a problem.

## Credits

- [VISE](https://github.com/letilav0/VISE) by letilav0, and its research notes on the game's combat and driving functions.
- [VI-Emotes](https://github.com/skicarver522/VI-Emotes) by skicarver522, whose code showed the way to list nearby people.

Fan-made mod, not affiliated with Rockstar Games or Take-Two. MIT license.
