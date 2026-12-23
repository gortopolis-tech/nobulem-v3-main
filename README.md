# Nobulem loader

This repository contains the original Nobulem loader and key system.

## Usage

Run the universal keyless analog:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gortopolis-tech/nobulem-v3-main/178da4e7d6b3e820987a0509bb33a114b16c85af/nobulem-universal.lua"))()
```

It includes player, visuals, world and misc features. Press `Insert` to open or close it.

Run the keyless awesome UI:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gortopolis-tech/nobulem-v3-main/main/awesome.lua"))()
```

It includes speed, jump, noclip, infinite jump and fullbright toggles. Press `RightControl` to open or close it.

For your own Luarmor script, use `own-luarmor-loader.lua`:

```lua
getgenv().MyLuarmorScriptId = "YOUR_32_CHARACTER_SCRIPT_ID"
getgenv().MyLuarmorKey = "YOUR_KEY"
loadstring(game:HttpGet("https://raw.githubusercontent.com/gortopolis-tech/nobulem-v3-main/main/own-luarmor-loader.lua"))()
```

The script ID must be the ID of your own Luarmor project.

Run the included `script.lua`:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/gortopolis-tech/nobulem-v3-main/42f302841f2f4c418969371348f3acc4a758da14/loader.lua"))()
```

The loader downloads `script.lua`, which then downloads `key-system.lua` from this repository.
