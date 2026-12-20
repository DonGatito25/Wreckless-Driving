# Endless Runner

A simple highway survival game built with **Godot 4.5.1**.

Navigate six lanes of traffic, dodge civilian vehicles and police cruisers, and survive as long as possible. Earn **150 points every 0.5 seconds** while playing. Crashing ends the run!

### Features?

- **Six-lane highway** with continuous traffic.
- **Three vehicle types:** Sedans, semi-trucks, and police cruisers.
- **Dynamic traffic:** Some sedans signal and change lanes.
- **Brake checks:** Some sedans directly ahead in the player's lane brighten both rear lights, then ramp to twice their downward speed. Semis and cruisers stay in their lanes at their original speed.
- **Police encounters:** Cruisers approach from behind, with advance lane warnings.
- **Two modes:** Highway mixes civilian traffic and occasional police. Police Rush sends groups of 1–3 cruisers with individual speeds through all six lanes with a longer approach warning.
- **Scoring system:** Earn points for surviving.
- **Pause and restart:** Pause anytime or restart after crashing.

## Getting Started

**Requirements:** Godot 4.5.1 (Standard Edition)

1. Download or extract the complete project folder.
2. Open Godot and select **Import**.
3. Select the project's `project.godot` file.
4. Allow the assets to import, then press **Run Project (F5)** and choose **Highway** or **Police Rush**.

The project uses GDScript and the Compatibility renderer. No external packages or .NET installation are required.

### Controls

A, Left Arrow - Move Left
D, Right Arrow - Move Right
Esc - Pause / Resume

Use **Retry** after a collision to start another run in the same mode. **Choose Mode** returns to the start screen from the pause or game-over panel.

## Design Patterns

The project demonstrates three software design patterns:

- **Simple Factory** - Creates and configures different vehicle types.
- **Observer** - Uses signals to communicate collisions, scoring, and UI actions.
- **State** - Manages the mode selector, Playing, Paused, and Game Over behaviors.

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

The Difficulty node exposes the sedan brake-check chance, red-light warning duration (0.5 seconds), speed ramp (0.2 seconds), and speed multiplier (2×). Each sedan can perform one special maneuver per pass. Police Rush has its own spawn interval, group size, speed variation (±20%), and warning duration. Each cruiser receives the full warning time at its assigned speed, and groups shrink when lanes are occupied.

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
