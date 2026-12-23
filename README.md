# Nobulem keyless loader

This repository contains a direct Lua loader without Luarmor key checks.

## Usage

Set a direct URL to a raw `.lua` file:

```lua
getgenv().NobulemScriptUrl = "https://raw.githubusercontent.com/USER/REPO/main/script.lua"
loadstring(readfile("loader.lua"))()
```

The URL must return Lua source directly. GitHub repository pages and ZIP links are not supported.
