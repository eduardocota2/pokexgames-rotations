# Garde Rotation NW Script

This AutoHotkey script automates Pokémon rotations in the game PokeXGames by using image recognition to detect specific Pokémon on screen and executing predefined key combos.

## Requirements

- AutoHotkey v2.0 (download from [autohotkey.com](https://www.autohotkey.com/))
- Windows OS

## Installation

1. Download and install AutoHotkey v2.0.
2. Place the script files (`GardeRotationNw.ahk`, `config.ini`, and the `Pokes/` folder) in a directory of your choice.
3. Run `GardeRotationNw.ahk` to start the script.

## Configuration

The script uses `config.ini` for configuration. Below is an explanation of each section.

### [SearchRegion]

This section defines the screen coordinates for the search area where the script looks for Pokémon images.

- `x1`, `y1`: Top-left corner coordinates.
- `x2`, `y2`: Bottom-right corner coordinates.

**Default values:**
```
x1=2359
y1=309
x2=2555
y2=410
```

To calibrate the search region:
1. Run the script.
2. Press `Alt + Shift + S` to enter calibration mode.
3. Follow the on-screen instructions: Place the mouse at the top-left corner and press F1, then bottom-right and press F2.
4. The area will be saved to `config.ini` and previewed.

To preview the current search area, press `Alt + Shift + P`.

### [Hotkeys]

This section defines the hotkeys used by the script.

- `TriggerCombo`: The hotkey to trigger the combo for the detected Pokémon (default: `!|` which is Alt + |).
- `Poke1` to `Poke6`: Hotkeys for individual Pokémon combos (e.g., `^F1` is Ctrl + F1).

### [Combos]

This section defines the key sequences for each Pokémon. The keys correspond to in-game actions.

Examples:
- `lopunny=F8,F7,F5,F6`: Sequence for Lopunny.
- `sawk=F8,F7,F5`: Sequence for Sawk.

The script matches the Pokémon using images in the `Pokes/` folder.

## Usage

1. Ensure the game window is titled "PokeXGames" (or modify `WinTitle` in the script if different).
2. Run the script.
3. In the game, when a supported Pokémon appears in the search region, press the `TriggerCombo` hotkey (default Alt + |) to execute the corresponding combo.
4. Alternatively, use the individual hotkeys (Poke1 to Poke6) for specific combos.

## Pokémon Images
![alt text](image.png)
The `Pokes/` folder contains PNG images used for image recognition. Each image corresponds to a Pokémon listed in the `[Combos]` section.

Examples:
- `lopunny.png`: Image of Lopunny used to detect this Pokémon on screen.
- `sawk.png`: Image of Sawk.
- `elite_hitmontop.png`: Image of Elite Hitmontop.

To add support for a new Pokémon:
1. Take a screenshot of the Pokémon in the game. The screenshot must be 34x34 pixels to match the window size and increase precision. Ensure the Pokémon is out of its Pokéball.
2. Save it as a PNG in the `Pokes/` folder with an appropriate name (e.g., `newpokemon.png`).
3. Add a line in `[Combos]` like `newpokemon=F1,F2,F3`.

Ensure the images are clear and match the in-game appearance for accurate detection.

## Troubleshooting

- If the script doesn't detect Pokémon, recalibrate the search region.
- Check that the game window is active and matches the title.
- Verify AutoHotkey v2.0 is installed.
- **Warning**: If there are dead Pokémon in the backpack, the script may have conflicts as it could detect them incorrectly.

## License

This script is provided as-is. Use at your own risk.