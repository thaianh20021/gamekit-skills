# Traps of Godot 4 and GDScript that cost real time

**Contents:** Code that never runs · Types and lambdas · Screens · Files and export · Scenes and life · Pictures · Tests

## Code that never runs
- `x = func(): a(); b()` : the function takes the whole rest of the line. Inside a call it ends at the comma or bracket: `f(func(): return 1); b()` is fine.
- `if a: x; if b: y` followed by `else:` / `elif` : belongs to `if b`. Same with `for` before it. `tools/gd_traps.py` finds both kinds.
- `if a: x; return` : the `return` is inside the `if` (usually wanted). `if a: x` + new line `return` is not.
- A `match` without `_` does nothing for a word you mistyped. The parser never complains about a string.
- Signal connected to a method of an object that is gone: silently nothing. Events told in `_init` before the listener exists: nobody hears them.

## Types and lambdas
- `var x := something_untyped` does not parse: `var x: Object = ...`.
- A lambda copies local numbers and strings when it is made: `n += 1` inside changes only its copy. Use an Array or a member.
- `%` with an Array on the right takes the array apart: `"%s" % [list]`.
- JSON gives floats: `d.count` is `3.0`, `match` and dictionary keys with ints miss it. Say `int(d.count)`.
- Integer division: `5 / 2 == 2`. Write `t / float(n)`.
- A dictionary or array from a shared table is the table itself: `duplicate(true)` before changing one foe's numbers, or all of them change.
- `sort_custom` must answer strictly less, never less or equal.

## Screens
- `set_anchors_preset(PRESET_FULL_RECT)` in code keeps the present (zero) size: use `set_anchors_and_offsets_preset`.
- A Control over the whole window swallows every click behind it: `mouse_filter = MOUSE_FILTER_IGNORE`.
- `ui_accept` has no gamepad A by itself: add the event at the start.
- `_draw` things: `draw_circle`, `draw_arc`, `draw_polygon` are slow, see performance.
- `get_global_rect()` of a container is right only one or two frames after it was filled.
- `grab_focus()` before the node is in the tree does nothing.

## Files and export
- JSON and other plain files are NOT exported by themselves: `include_filter="data/*.json, ..."`. Everything works in the editor and nothing in the exe.
- A `.gdignore` in a folder keeps it out of the export as well. Good for `out/`, deadly for `data/`.
- Scripts are packed as `.gdc`: code that reads its own source finds nothing in the packed game. Listing a folder gives `x.png.import`, not `x.png`: `ResourceLoader.list_directory`.
- `load()` of a picture made while the game runs needs an import first; for such files `Image.load_from_file`.
- Writing to `res://` works in the editor only. `user://` is the place, fix its name with `config/use_custom_user_dir` before anybody has a save.
- Windows: `res://` paths care for big and small letters in the packed game, the disk does not.

## Scenes and life
- `queue_free()` works at the end of the frame: a loop over children still meets it. `remove_child` first when you fill the list again.
- After `await` the world may be another one: ask `is_instance_valid` or, better, do not wait in rules but count steps.
- `reload_current_scene()` keeps static variables. Good for "how does the scene begin", bad for forgotten lists.
- A static object that holds engine things (translations, textures) can make the program fall over while closing: free it in `_exit_tree`. Exit code 0xC0000005 is this.

## Pictures
- Pixel pictures: import without mipmaps and filter for screens; for figures in the world the filter belongs into the shader (`filter_nearest`).
- Real light on cards: give the card a normal that leans to the camera, or it is black from above.
- More than a few lamps with shadow in view cost a lot: mark which may throw one.
- Transparent cards sort by their middle: two big ones through each other flicker. `ALPHA_SCISSOR` for figures.
- Some Intel chips lose the D3D12 device in Godot 4.6+; Vulkan runs there. Test on one, offer the switch.

## Tests
- `--script` runs without autoloads and with the size of the window from the project; a headless window may be square.
- `--fixed-fps 60` lets time pass as fast as the computer can; without it `delta` is real time.
- A test that broke off with a script error still ends with exit code 0 when `quit()` is reached: look for `SCRIPT ERROR` (`run_all.sh` does).
- `push_input(event, true)` for real mouse tests; a click is press AND release.
