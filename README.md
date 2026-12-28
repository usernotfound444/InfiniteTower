# The Infinite Tower

An offline, endless vertical precision platformer by B D Chandan Behera. Climb Everreach Tower, collect relics and outrun the Hollow Mist across six original fantasy realms.

![Title screen](docs/screenshots/menu.png)
![Gameplay](docs/screenshots/gameplay.png)

[Guardian encounter](docs/screenshots/guardian.png) and [Overgrown Sanctum](docs/screenshots/overgrown.png) are captured from the exported game.

## Windows download

[Download version 1.0.0](https://github.com/usernotfound444/InfiniteTower/releases/download/v1.0.0/InfiniteTower_1.0.0_Windows_x64.zip) from the [release page](https://github.com/usernotfound444/InfiniteTower/releases/tag/v1.0.0). The repository is private.

Extract the ZIP into a folder and run InfiniteTower.exe. Gameplay requires no account or internet connection. Verify the archive against SHA256SUMS.txt from the release.

## Controls

| Action | Keyboard | Controller |
| --- | --- | --- |
| Move | A/D or arrows | Left stick or D-pad |
| Jump / hold for height | Space | A / Cross |
| Dash | Shift | B / Circle or right shoulder |
| Climb / inspect | W | D-pad up |
| Drop through | S | D-pad down |
| Inspect | E | X / Square |
| Activate ability | Q | Y / Triangle |
| Pause | Esc | Start |
| Restart after death | R | Select Restart |

Remap keyboard controls in Settings. Menus support mouse, keyboard and controller focus.

## Play

Jump through one-way ledges, kick off walls and dash across gaps. Side routes contain coins, relics, healing and temporary abilities. Inspect marked inscriptions with W or E. The main route uses the selected character's movement settings. Standard and Hardcore have rising mist. Practice has no mist. Records are separate by mode.

The game includes four characters, six biomes, twelve platform types, eight enemy archetypes, three guardian patterns and 34 local achievements. Character and cosmetic unlocks use non-Practice progress. Scores award 10 points per meter, 25 per coin, 150 per relic and 250 per guardian seal. Hardcore awards a 25% bonus.

## Development

Install Godot 4.4.1 stable and its matching Windows export templates. Open project.godot in the editor or run

    godot --headless --editor --path . --import --quit
    godot --headless --path . --script res://tests/run_tests.gd

Export and package with

    godot --headless --path . --export-release "Windows x64" build/InfiniteTower.exe
    python tools/stamp_windows.py --rcedit PATH_TO_RCEDIT
    python tools/package.py

See TESTING.md for verification and BUILD_STATUS.md for limitations. Original art is drawn procedurally. Godot and bundled dependency notices are in licenses/.

## Requirements and credits

Windows 11 x64, a keyboard or compatible controller and an OpenGL 3.3 capable GPU. Performance depends on the machine. Game design and development by B D Chandan Behera. Built with Godot 4.4.1. See THIRD_PARTY_ASSETS.md and LICENSE.txt.
