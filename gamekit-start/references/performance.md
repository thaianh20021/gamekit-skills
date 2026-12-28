# When it stutters

Measure first, on the slowest machine you want to reach, in the fullest place: `Engine.get_frames_per_second()` hides spikes; take the time of every frame and look at the worst in a hundred.
Ask which side is slow: make the window tiny. Faster now = the graphics card (light, fog, blur). The same = the processor (scripts, drawing calls).

**Processor, usual culprits, in order**
1. The hud drawn anew in every frame with `draw_circle`, `draw_arc`, `draw_polyline`: 40 to 160 millionths of a second each. A small texture costs one. Draw rounds and rings from a texture made once; draw words again only when they change.
2. Way finding for every foe in every step. Every tenth step is enough, not all in the same one.
3. Hundreds of single nodes (grass, stones): `MultiMeshInstance3D`.
4. Effects that are made and freed all the time: keep a list of free ones (see `vfx.gd`).
5. `get_nodes_in_group`, `find_child`, string building in `_process`.

**Graphics card**
1. Volumetric fog, SSAO, depth of field: three switches in the settings, the first two halve the time of weak chips.
2. Shadows of lamps: only the two or three nearest.
3. Size of the picture: `scaling_3d_scale` 0.67 with FSR. Godot 4 has FSR 1 and 2; no DLSS and no generated frames in the ordinary engine, so do not offer them.

Offer levels (weak, low, middle, high) and an "auto" that measures while one plays. Keep "high" exactly as the look was agreed with the owner, and take all pictures and tests on it.
A figure that moves in steps of 1/60 s on a 144 Hz screen looks jerky although the frame rate is high: draw between the steps (`figure.gd` does).
