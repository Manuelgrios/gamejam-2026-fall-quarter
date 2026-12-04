# Fall quarter game jam
# yugger nuts is the prototype name

A acorn in a blue boxing ring. Run the project in Godot 4.7.

- WASD moves the sussy acorn walnut imposter.
- K opens the face editor. Draw in black, reset to Man Face, or press K again to save.
- O opens the camera filters, scanlines and beat bop.
- Enter pauses the game and music. Press it again to resume.

## Credits

- Movement uses the Voxel input and the Dodge the Creeps clamp. [Voxel player](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/3d/voxel/player/player.gd#L90-L91) · [Dodge the Creeps](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/dodge_the_creeps/player.gd)
- The face editor uses the demo canvas and brush. Roblox made the default face. [Canvas reference](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/drawable_textures/main.gd#L8) · [Brush placement](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/drawable_textures/main.gd#L79-L81) · [Default face artwork](https://www.roblox.com/catalog/86487700/Man-Face)
- The 77 BPM camera bop uses Conductor timing and a tween. [Beat duration](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/audio/rhythm_game/game_state/conductor.gd#L159-L160) · [Metronome](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/audio/rhythm_game/game_state/metronome.gd) · [Tween](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/tween/main.gd)
- Pause uses the rhythm demo toggle and a grayscale shader. [Pause toggle](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/audio/rhythm_game/scenes/main/pause_handler.gd#L7) · [Screen sampling](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/screen_space_shaders/shaders/sepia.gdshader#L7)
- The debug menu uses the demo effect selector and screen sampler. [Effect selector](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/screen_space_shaders/screen_shaders.gd) · [Shader sample](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/2d/screen_space_shaders/shaders/sepia.gdshader#L7)
- We modeled the ring and walnut in Blender and got the lighting from these scenes. [2D in 3D scene](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/viewport/2d_in_3d/2d_in_3d.tscn) · [Squash the Creeps scene](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/3d/squash_the_creeps/Main.tscn)

The linked Godot demos use the [MIT license](https://github.com/godotengine/godot-demo-projects/blob/281a99f02178db944bcddef39aa694e3bfbe354a/LICENSE.md).
