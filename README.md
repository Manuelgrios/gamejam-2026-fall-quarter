# Fall quarter game jam
# yugger nuts is the prototype name

A acorn in a blue boxing ring. Run the project in Godot 4.7.

- WASD moves the sussy acorn walnut imposter.
- Select Play to start a local 1v1. Player two rolls with IJKL.
- M opens both face canvases, player one on the left and player two on the right. Press M again to save both faces.
- Circle WASD or IJKL twice in either direction for full spin. Taking a hit cuts the spin and speed boost.
- O opens the camera filters, scanlines and beat bop.
- Enter pauses the game and music. Press it again to resume.

## Sources and credits

- The placeholder shell hit uses Kenney’s CC0 wood tap, converted to WAV. [Impact Sounds pack](https://kenney.nl/assets/impact-sounds) · [Exact clip, impactWood_light_000.ogg](https://cc0-sounds.exi.software/sounds/kenney_impactsounds/Audio/impactWood_light_000.ogg)
- The Play transition uses the CC0 [Glass broken falling V2 shader by miwls](https://godotshaders.com/shader/glass-broken-falling-v2/).
- Rolling uses Jolt and the force and torque block from [Terry Hearst's MIT marble controller](https://github.com/thearst3rd/godot4-marble-game/blob/2afdbf6102e56e429d5b50937876d285e825c489/src/objects/marble.gd#L103-L106). Countersteering and speed-dependent imbalance are project-specific.
- The face editor uses the demo canvas and brush. Roblox made the default face. [Canvas reference](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/drawable_textures/main.gd#L8) · [Brush placement](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/drawable_textures/main.gd#L79-L81) · [Default face artwork](https://www.roblox.com/catalog/86487700/Man-Face)
- The 77 BPM camera bop uses Conductor timing and a tween. [Beat duration](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/audio/rhythm_game/game_state/conductor.gd#L159-L160) · [Metronome](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/audio/rhythm_game/game_state/metronome.gd) · [Tween](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/tween/main.gd)
- Pause uses the rhythm demo toggle and a grayscale shader. [Pause toggle](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/audio/rhythm_game/scenes/main/pause_handler.gd#L7) · [Screen sampling](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/screen_space_shaders/shaders/sepia.gdshader#L7)
- The debug menu uses the demo effect selector and screen sampler. [Effect selector](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/screen_space_shaders/screen_shaders.gd) · [Shader sample](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/screen_space_shaders/shaders/sepia.gdshader#L7)
- We modeled the ring and walnut in Blender and got the lighting from these scenes. [2D in 3D scene](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/viewport/2d_in_3d/2d_in_3d.tscn) · [Squash the Creeps scene](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/3d/squash_the_creeps/Main.tscn)

- The knockout adapts the [Dodge the Creeps hit callback](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/dodge_the_creeps/player.gd) and the [3D particles explosion](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/3d/particles/test.tscn#L695-L716).
- The hit-label timer in `battle.gd` follows the start, stop, and timeout pattern from [Dodge the Creeps](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/dodge_the_creeps/main.gd).

The linked Godot demos use the [MIT license](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/LICENSE.md).

## Battle

The faster walnut wins a clash. A slow ram costs half a point. At 2 units per second it costs one. Both players start with 10. At zero, the next hit taken breaks the shell and resets the round. A hit gives the defender a red outline and 0.6 seconds of protection. Press O to see the debug health bars. Red is P1 and blue is P2.
