# Water Transition Shader (Godot 4)
A simple water transition post processing effect.

    NOTE: This is a quick port for Godot 4. You may run into visual glitches within the editor and/or while running the game.

![Water Transition Shader - Preview](images/preview.png)

## Plugin Setup
* Copy folder **bifractal-water-transition-shader** from **addons/** to your project's addon folder.
* Enable plugin **Water Transition Shader** via project settings.
* Add node **WaterTransitionShader** to the main scene root via **Add Child Node**.
* Adjust properties (water level etc.) or use the default values.
* Click on **Instance Child Scene** and search for **WaterPlane.tscn** from the addon folder to add a basic water shader plane mesh.

Make sure to match the water plane's y-translation with the water level property!

If the post processing effect is on top of your control nodes, try to move the water transition shader node up inside your scene node hierarchy. If you make use of cull masks or layer masks at bit 15 (layer 16) anywhere else in your game, try another mask value.

## Parameter Description
* **Cull Mask Bit** The cull mask value for the post-process viewport camera + render mesh.
* **Water Level** Must match the y-position of the water plane.
* **Water Level Cam Threshold** The activation y-offset from the water level and the camera. If the camera is above this threshold, the script processing is skipped and the post process overlay is hidden.
* **Water Line Color** The color of the water line at sea level.
* **Water Line Edge Offset** An extra offset for the water line to adjust in the y-position.
* **Underwater Color** The underwater color.
* **Underwater Blur LOD** Sets the internal screen texture LOD (blur effect) for underwater vision.
