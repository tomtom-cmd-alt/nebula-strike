# Nebula Strike

A complete arcade vertical space shooter built with **Godot 4.8**. Dodge falling asteroids, blast alien fighters, grab spread-shot power-ups, and chase a new high score.

![Gameplay](docs/gameplay.png)

## Play

- **Web (GitHub Pages):** https://crazyk9.github.io/nebula-strike/ - runs in the browser, no install (desktop: keyboard; mobile: drag to steer)
- **Windows:** download `NebulaStrike-Windows.zip` from [Releases](../../releases), unzip, run `NebulaStrike.exe`
- **Web offline:** download `NebulaStrike-Web.zip` from [Releases](../../releases), unzip, serve the `web/` folder with any static file server (e.g. `python -m http.server`) and open the page

## Features

- Endless arcade action with ramping difficulty (asteroids split when destroyed, fighters appear after ~20 s and aim at you)
- Spread-shot power-up (15 s triple fire), dropped by fighters and rarely by small asteroids
- Screen shake, explosion FX, auto-fire, pause menu, high score saved between sessions
- Keyboard + mouse/touch controls; works on desktop and mobile browsers (WebAssembly, non-threaded build)

## Controls

| Action | Input |
| --- | --- |
| Move | WASD / Arrow keys, or hold left mouse button / touch-drag |
| Fire | Automatic |
| Pause / Resume | ESC (or click while paused) |
| Restart | R (from game or pause) |
| Start / Retry | SPACE / ENTER / click |

## Building from source

1. Install [Godot 4.8](https://godotengine.org/download) (standard build) plus the 4.8 export templates
2. Open the project folder in Godot
3. Project > Export: presets for **Windows** and **Web** are included in `export_presets.cfg`
4. Export from the editor, or from a terminal:

```sh
godot --headless --path . --export-release "Windows" build/NebulaStrike.exe
godot --headless --path . --export-release "Web" build/web/index.html
```

## Credits & licenses

- **Code:** MIT (see [LICENSE.md](LICENSE.md))
- **Art (ships, asteroids, bullets, power-up, explosion, nebula background):** AI-generated for this project
- **Sound effects:** "50 CC0 Sci-Fi SFX" by [rubberduck](https://opengameart.org/content/50-cc0-sci-fi-sfx) - CC0
- **Music:** "Retro Game Music Pack" by [Juhani Junkala (SubspaceAudio)](https://opengameart.org/content/5-chiptunes-action) - CC0
- **Font:** [Press Start 2P](https://fonts.google.com/specimen/Press+Start+2P) by CodeMan38 - SIL Open Font License 1.1
