local Passed = ...
local LoaderEnv = getgenv()

local Url = type(Passed) == "string" and Passed
    or (type(Passed) == "table" and Passed.ScriptUrl)
    or LoaderEnv.NobulemScriptUrl
    or "https://raw.githubusercontent.com/YuoTeAnHub/Open-Source-Hub/15a89ecbc29c165b98ef4fc6db0d7aaec6f69237/scripts/WarTycoon.lua"

if type(Url) ~= "string" or Url == "" then
    error("NobulemScriptUrl is required.", 0)
end

local sourceOk, source = pcall(function()
    return game:HttpGet(Url)
end)
if not sourceOk or type(source) ~= "string" or source == "" then
    error("Could not download script: " .. tostring(source), 0)
end

local chunk, compileErr = loadstring(source)
if not chunk then
    error("Could not compile script: " .. tostring(compileErr), 0)
end

local ok, runErr = pcall(chunk)
if not ok then
    error("Could not run script: " .. tostring(runErr), 0)
end
