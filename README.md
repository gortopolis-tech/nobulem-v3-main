# Nobulem keyless loader

This repository contains a direct Lua loader without Luarmor key checks.

## Usage

Run the included `script.lua` directly:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/stakerzena-collab/-nobulem-v3-main/master/loader.lua"))()
```

To load another raw `.lua` file, set its URL:

```lua
getgenv().NobulemScriptUrl = "https://raw.githubusercontent.com/USER/REPO/main/script.lua"
loadstring(readfile("loader.lua"))()
```

The URL must return Lua source directly. GitHub repository pages and ZIP links are not supported.
