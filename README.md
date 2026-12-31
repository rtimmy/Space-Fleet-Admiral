# Space Fleet Admiral

A 4X game where you are not the emperor. Built with Godot 4.8 and GDScript.

**Play:** double-click `play.cmd`, or open `project.godot` in Godot and press F5.

| Folder | What's in it |
| --- | --- |
| `sim/` | The game's rules. No screen code, and the same seed and orders always give the same result. The game itself then varies the luck (`Simulation.vary_luck`), so a replayed seed keeps its sector but not its accidents. `save_game.gd` saves whatever these classes hold, new variables included; its first lines say what it can't hold, and a test fails if something is added that it can't. |
| `ui/` | The screen: map, panels and theme. Reads the simulation and sends it orders; holds no rules. |
| `art/` | Portraits for officers and councillors, emblems for the rival states and the government, and the council's rooms, made with Leonardo.Ai. `ui/portrait.gd` says who can get which face; emblems are named by the rival's tag or the government. |
| `sound/` | The console's sounds, all made by `tools/make_sounds.gd`. `ui/sounds.gd` plays them. |
| `tests/` | Automated tests, including a comparison with the original web prototype. |
| `tools/` | `balance.gd` plays 20 years with scripted commanders and prints how home fares; use it after changing numbers in `sim/economy.gd`, `sim/government.gd` or `sim/roster.gd`. It also prints the council's grades. `capture.gd` plays a scripted session and saves screenshots. `make_reference.mjs` regenerates the prototype's results (needs Node). |
| `reference/` | The original web prototype and design notes. Godot ignores this folder. |

## Commands

Run these from this folder, where `godot` is Godot's `_console.exe`:

```
godot --headless --path . --import                  # once after cloning or adding a class
godot --headless --path . -s tests/run_tests.gd     # run the tests
godot --path . -- --show-truth                      # play with a box that shows true positions
godot --path . -s tools/capture.gd -- <folder>      # save screenshots
godot --headless --path . -s tools/balance.gd       # check the economy's balance
```
