-- Validate the 300 layered .aseprite files.
-- Run from the project root:
--   aseprite -b --script tools/validate_avatars.lua
local dir = os.getenv("AVATAR_ASE_DIR") or "assets/ui/profile/avatars/aseprite"
local expected = {"background","hair_back","body","head","face","hair_front","accessory"}
local f = assert(io.popen('ls "' .. dir .. '"'))
local files = {}
for line in f:lines() do
  if line:match("%.aseprite$") then table.insert(files, line) end
end
f:close()
print("checking " .. #files .. " aseprite files")
local errors = 0
for i, name in ipairs(files) do
  local path = dir .. "/" .. name
  local ok, spr = pcall(app.open, path)
  if not ok or not spr then
    print("OPEN FAIL " .. name); errors = errors + 1
  else
    if spr.width ~= 64 or spr.height ~= 64 then
      print("SIZE FAIL " .. name .. " " .. spr.width .. "x" .. spr.height); errors = errors + 1
    end
    if #spr.layers ~= #expected then
      print("LAYER COUNT FAIL " .. name .. " " .. #spr.layers); errors = errors + 1
    else
      for li, lname in ipairs(expected) do
        local layer = spr.layers[li]
        if not layer or layer.name ~= lname then
          print("LAYER NAME FAIL " .. name .. " " .. li .. " " .. tostring(layer and layer.name)); errors = errors + 1
        else
          local cel = layer:cel(1)
          if not cel then
            print("CEL FAIL " .. name .. " " .. lname); errors = errors + 1
          elseif cel.image.width ~= 64 or cel.image.height ~= 64 then
            print("CEL SIZE FAIL " .. name .. " " .. lname); errors = errors + 1
          end
        end
      end
    end
    spr:close()
  end
  if i % 50 == 0 then print("checked " .. i) end
end
print("errors: " .. errors)
if errors > 0 then app.exit(1) end
