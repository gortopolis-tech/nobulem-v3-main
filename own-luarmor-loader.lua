repeat task.wait() until game:IsLoaded()

local Passed = ...
local LoaderEnv = getgenv()

local ScriptId = type(Passed) == "string" and Passed
    or (type(Passed) == "table" and Passed.ScriptId)
    or LoaderEnv.MyLuarmorScriptId

local ScriptKey = type(Passed) == "table" and Passed.ScriptKey
    or LoaderEnv.MyLuarmorKey

if type(ScriptId) ~= "string" or not ScriptId:match("^%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x$") then
    error("MyLuarmorScriptId must be a 32-character hexadecimal string.", 0)
end

if type(ScriptKey) ~= "string" or ScriptKey == "" then
    error("MyLuarmorKey is required.", 0)
end

local sourceOk, source = pcall(function()
    return game:HttpGet("https://sdkapi-public.luarmor.net/library.lua")
end)
if not sourceOk or type(source) ~= "string" or source == "" then
    error("Could not download Luarmor SDK: " .. tostring(source), 0)
end

local chunk, compileErr = loadstring(source)
if not chunk then
    error("Could not compile Luarmor SDK: " .. tostring(compileErr), 0)
end

local sdkOk, sdk = pcall(chunk)
if not sdkOk then
    error("Could not initialize Luarmor SDK: " .. tostring(sdk), 0)
end

if type(sdk) ~= "table"
    or type(sdk.check_key) ~= "function"
    or type(sdk.load_script) ~= "function" then
    error("Luarmor SDK returned an invalid value.", 0)
end

sdk.script_id = ScriptId

local checkOk, result = pcall(sdk.check_key, ScriptKey)
if not checkOk or type(result) ~= "table" or result.code == nil then
    error("Luarmor key check failed.", 0)
end

if tostring(result.code) ~= "KEY_VALID" then
    error("Luarmor key rejected: " .. tostring(result.code), 0)
end

local loadOk, loadErr = pcall(sdk.load_script)
if not loadOk then
    error("Could not start Luarmor script: " .. tostring(loadErr), 0)
end
