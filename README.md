# Endless Runner

A simple highway survival game built with **Godot 4.5.1**.

Navigate six lanes of traffic, dodge civilian vehicles and police cruisers, and survive as long as possible. Earn **150 points every 0.5 seconds** while playing. Crashing ends the run!

### Features?

- **Six-lane highway** with continuous traffic.
- **Three vehicle types:** Sedans, semi-trucks, and police cruisers.
- **Dynamic traffic:** Some sedans signal and change lanes.
- **Police encounters:** Cruisers approach from behind, with advance lane warnings.
- **Scoring system:** Earn points for surviving.
- **Pause and restart:** Pause anytime or restart after crashing.

## Getting Started

**Requirements:** Godot 4.5.1 (Standard Edition)

1. Download or extract the complete project folder.
2. Open Godot and select **Import**.
3. Select the project's `project.godot` file.
4. Allow the assets to import, then press **Run Project (F5)**.

The project uses GDScript and the Compatibility renderer. No external packages or .NET installation are required.

### Controls

A, Left Arrow - Move Left
D, Right Arrow - Move Right
Esc - Pause / Resume

Use **Restart** after a collision to begin a new run.

## Design Patterns

The project demonstrates three software design patterns:

- **Simple Factory** - Creates and configures different vehicle types.
- **Observer** - Uses signals to communicate collisions, scoring, and UI actions.
- **State** - Manages Playing, Paused, and Game Over behaviors.

These patterns separate responsibilities and make the game's systems easier to maintain and extend.

## Project Structure

```text
assets/       Vehicle textures
scenes/       Game world and reusable scenes
scripts/      Game logic, traffic, and design patterns
ui/           HUD and game menus
project.godot Godot project configuration
```

# Other Stuffs

Traffic behavior, vehicle properties, and scoring can be adjusted through exported properties in the main scene.

## Additional Information

- **Platform:** Desktop (keyboard controls)
- **Engine:** Godot 4.5.1
- **Language:** GDScript
- **Renderer:** Compatibility
- **Resolution:** 720 × 900 (logical)
- **Main Scene:** `scenes/main.tscn`

## References

- [Godot Signals](https://docs.godotengine.org/en/4.5/getting_started/step_by_step/signals.html)
- [Scene Instantiation](https://docs.godotengine.org/en/4.5/classes/class_packedscene.html)
- [Pausing Games](https://docs.godotengine.org/en/4.5/tutorials/scripting/pausing_games.html)