# Melon Haul

A small physics driving game for Android made with [Godot 4.8](https://godotengine.org) and GDScript.
Drive to the finish line without losing your cargo: every melon, knight and candy has its own physics.

## Worlds
- **Classic** – a pickup truck full of watermelons
- **Light Fantasy** – a wagon with unicorns, carrying 30 knights
- **Dark Fantasy** – black horses, burning manes, a blood-red sky
- **Candy Land** – a truck full of candies

All models are built in code and all sounds are synthesized by `tools/make_audio.py`.

## Run
Open `project.godot` in Godot 4.8 and press F5.
Controls: W gas, S brake, A/D steering, or the on-screen buttons on a phone.

## Tests
```
godot --headless --path . -s tests/test_menu.gd
godot --headless --fixed-fps 60 --path . -s tests/test_run.gd -- --auto=11 --theme=dark
```

## Privacy
No internet access, ads, analytics or purchases. The only Android permission is vibration.
The game stores one local file with the selected world.
