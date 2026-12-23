local Passed = ...
local LoaderEnv = getgenv()

local Url = type(Passed) == "string" and Passed
    or (type(Passed) == "table" and Passed.ScriptUrl)
    or LoaderEnv.NobulemScriptUrl
    or "https://raw.githubusercontent.com/gortopolis-tech/nobulem-v3-main/4a2a45e83e1b7dcbd6c90e01781a2cfc42354bb4/script.lua"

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
