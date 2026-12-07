# Lari Kucing

![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux%20%7C%20macOS%20%7C%20Web-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

A tiny endless runner made with Godot 4 - every visual is drawn in code, with no image assets.

A pink cat runs through a pastel meadow: jump over the green obstacles, survive as long as you can and beat your best score. The longer you survive, the faster it gets.

## Features

- Opening menu and restart after game over
- Best score saved between sessions (`user://lari_kucing.cfg`)
- Procedural SFX (`AudioStreamWAV` generated from sine waves) - no audio files
- Speed keeps increasing, with a sound at every 100-point milestone
- Screen shake on collision
- Procedural art: sky, clouds, sun, ground and the cat are all drawn with `_draw()`

## Requirements

- Godot 4.7 or newer (GL Compatibility renderer)

## Run

Open this folder with Godot 4.7+ (Import -> `project.godot`) and press F5.

## Controls

- **Space / click / touch** - jump
- On game over, press again to restart
- The score increases automatically and the game speeds up over time

## Project layout

| File | Purpose |
| --- | --- |
| `project.godot` | project configuration (GL Compatibility - friendly to low-end devices) |
| `main.tscn` | main scene (a single node + script) |
| `game.gd` | all logic: menu, physics, obstacles, score, procedural SFX, drawing |

## Export to web / mobile

1. Godot: **Editor -> Manage Export Templates** (download the templates matching your version).
2. **Project -> Export -> Add... -> Web**, then *Export Project* to `build/web`.
3. Serve the exported folder locally, e.g.:
   `python -m http.server 8080` then open `http://localhost:8080`.

## Notes

- The script is validated with `godot --check-only` (syntax OK).
- Tweak `GRAVITY`, `JUMP_VELOCITY` and `SPAWN` in `game.gd` to change the feel.

## License

MIT - see [LICENSE](LICENSE).

## Gameplay extras

- **Levels** - every 300 points the sky/ground palette shifts and the level counter goes up.
- **Top-5 leaderboard** - saved between runs in `user://lari_kucing.cfg`.
- **Pause** - press `P` while playing.

## Online leaderboard

Set `SCORE_SERVER` in `game.gd` to your Arcade Scores server
(`https://github.com/ReffkiAndreaPratama/arcade-scores`) - the game posts your score on
game over and shows the online top 5 on the menu. Leave `""` for offline play.
