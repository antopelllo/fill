-- Fill Family avatar generator
-- Requires Aseprite 1.3.x (tested with 1.3.18.6).
-- Run from the project root:
--   aseprite -b --script tools/generate_avatars.lua
-- Optional: AVATAR_OUT=/some/path aseprite -b --script tools/generate_avatars.lua
-- Produces 300 PNGs, 300 layered .aseprite files and manifest.json.
-- All coordinates are integer pixels on a 64x64 grid; no anti-aliasing.

-- Pixel-perfect avatar generator for "Fill Family"
-- Runs inside Aseprite 1.3.x: aseprite -b --script gen.lua
-- All art is drawn on a 64x64 grid with integer pixels, no anti-aliasing.

local W, H = 64, 64
local OUT = "/tmp/opencode/avatars_v2/preview"

local colcache = {}
local function hx(hex)
  if colcache[hex] then return colcache[hex] end
  hex = hex:gsub("#", "")
  local c = app.pixelColor.rgba(
    tonumber(hex:sub(1, 2), 16),
    tonumber(hex:sub(3, 4), 16),
    tonumber(hex:sub(5, 6), 16), 255)
  colcache[hex] = c
  return c
end

local function alphaOf(c) return app.pixelColor.rgbaA(c) end

local INK = hx("#2a2230")

local SKINS = {
  { name = "porcelain", base = "#f8d9c0", shadow = "#e2b294", light = "#fff1e3", blush = "#f2a6a6", lip = "#d98186" },
  { name = "fair",      base = "#f2c9a8", shadow = "#d9a17c", light = "#ffe4cc", blush = "#ec9f9f", lip = "#cd737d" },
  { name = "light",     base = "#e8b48c", shadow = "#c98f68", light = "#f8cba8", blush = "#e28d8d", lip = "#bd666f" },
  { name = "tan",       base = "#d69a6e", shadow = "#b2764f", light = "#eab88a", blush = "#d98080", lip = "#b06066" },
  { name = "olive",     base = "#b97b52", shadow = "#945c3a", light = "#d09a70", blush = "#c97575", lip = "#a45a5e" },
  { name = "brown",     base = "#945c3b", shadow = "#714029", light = "#b07a52", blush = "#bc6868", lip = "#a85d60" },
  { name = "deep",      base = "#6e3f2a", shadow = "#502a1a", light = "#8c563c", blush = "#a75c5c", lip = "#a86a6a" },
  { name = "rich",      base = "#4a2a1e", shadow = "#33180f", light = "#673e2c", blush = "#8f4c4c", lip = "#b87472" },
}

local HAIRS = {
  { name = "black",    base = "#3a2f46", shadow = "#241c2e", light = "#5c4b68" },
  { name = "darkbrown",base = "#4a3024", shadow = "#312016", light = "#6c4836" },
  { name = "brown",    base = "#7a4a2e", shadow = "#57331e", light = "#a3663f" },
  { name = "auburn",   base = "#a34a2a", shadow = "#73301a", light = "#c96b42" },
  { name = "blonde",   base = "#e8c16a", shadow = "#c29a45", light = "#f8de9a" },
  { name = "platinum", base = "#e9e2d0", shadow = "#c3bca8", light = "#fff9ec" },
  { name = "ginger",   base = "#c85a2e", shadow = "#963d1d", light = "#ec8350" },
  { name = "teal",     base = "#2f8f8a", shadow = "#1e6663", light = "#4cb8af" },
  { name = "lavender", base = "#8a6bb5", shadow = "#654b8c", light = "#ab8fd4" },
  { name = "pink",     base = "#d56a8c", shadow = "#a84a68", light = "#ee92ad" },
}

local EYES = {
  { name = "brown", iris = "#8a5a38" },
  { name = "hazel", iris = "#a38a4a" },
  { name = "green", iris = "#4f8f65" },
  { name = "blue",  iris = "#4f7fa8" },
  { name = "gray",  iris = "#7a8490" },
}

local OUTFlTS = {
  { name = "coral",  kind = "tee",      base = "#e8694f", shadow = "#bd4834", light = "#f49a83", trim = "#f6c4b6" },
  { name = "teal",   kind = "hoodie",   base = "#2f9e9a", shadow = "#1f7a77", light = "#5fc4bd", trim = "#d8efe4" },
  { name = "mustard",kind = "sweater",  base = "#e0ad42", shadow = "#b8862a", light = "#f2cf7a", trim = "#fff0c8" },
  { name = "denim",  kind = "overalls", base = "#4a7fc1", shadow = "#35609a", light = "#77a4dd", trim = "#f2e6cb" },
  { name = "leaf",   kind = "polo",     base = "#5a9e5a", shadow = "#3f7a3f", light = "#82c07c", trim = "#d8efd0" },
  { name = "grape",  kind = "cardigan", base = "#8a6bb5", shadow = "#654b8c", light = "#b099d6", trim = "#ede0f7" },
  { name = "rose",   kind = "varsity",  base = "#d77a9a", shadow = "#b25a78", light = "#f0a8be", trim = "#ffe1ea" },
  { name = "navy",   kind = "tunic",    base = "#3b4a6b", shadow = "#28334d", light = "#6478a0", trim = "#f2e6cb" },
}

local BGS = {
  { name = "cream", base = "#f6ead8", rim = "#e8d7bd" },
  { name = "mint",  base = "#d8efe4", rim = "#c2ddcf" },
  { name = "sky",   base = "#d8e8f6", rim = "#c1d7ea" },
  { name = "peach", base = "#f6ddd0", rim = "#e8c5b2" },
}

local function newImg() return Image(W, H, ColorMode.RGBA) end
local function inside(x, y) return x >= 0 and x < W and y >= 0 and y < H end
local function px(img, x, y, c)
  if inside(x, y) and alphaOf(c) > 0 then img:drawPixel(x, y, c) end
end
local function opaque(img, x, y)
  if not inside(x, y) then return false end
  return alphaOf(img:getPixel(x, y)) > 0
end
local function copy(img) return img:clone() end

local function rect(img, x0, y0, x1, y1, c)
  for y = y0, y1 do
    for x = x0, x1 do px(img, x, y, c) end
  end
end

local function ellipse(img, cx, cy, rx, ry, c)
  for y = math.floor(cy - ry), math.ceil(cy + ry) do
    for x = math.floor(cx - rx), math.ceil(cx + rx) do
      local dx, dy = (x - cx) / rx, (y - cy) / ry
      if dx * dx + dy * dy <= 1.0 then px(img, x, y, c) end
    end
  end
end

local function poly(img, pts, c)
  local miny, maxy = 999, -999
  for _, p in ipairs(pts) do
    miny = math.min(miny, p[2]); maxy = math.max(maxy, p[2])
  end
  for y = math.floor(miny), math.ceil(maxy) do
    local nodes = {}
    for i = 1, #pts do
      local a, b = pts[i], pts[i % #pts + 1]
      if (a[2] <= y and b[2] > y) or (b[2] <= y and a[2] > y) then
        table.insert(nodes, a[1] + (y - a[2]) * (b[1] - a[1]) / (b[2] - a[2]))
      end
    end
    table.sort(nodes)
    for i = 1, #nodes - 1, 2 do
      local xa, xb = math.ceil(nodes[i]), math.floor(nodes[i + 1])
      for x = xa, xb do px(img, x, y, c) end
    end
  end
end

local function line(img, x0, y0, x1, y1, c)
  local dx, dy = math.abs(x1 - x0), math.abs(y1 - y0)
  local sx = x0 < x1 and 1 or -1
  local sy = y0 < y1 and 1 or -1
  local err = dx - dy
  while true do
    px(img, x0, y0, c)
    if x0 == x1 and y0 == y1 then break end
    local e2 = 2 * err
    if e2 > -dy then err = err - dy; x0 = x0 + sx end
    if e2 < dx then err = err + dx; y0 = y0 + sy end
  end
end

local function outlined(img, c)
  local out = copy(img)
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if not opaque(img, x, y) then
        if opaque(img, x - 1, y) or opaque(img, x + 1, y)
          or opaque(img, x, y - 1) or opaque(img, x, y + 1) then
          out:drawPixel(x, y, c)
        end
      end
    end
  end
  return out
end

local function rimShade(img, shadow, light)
  local src = copy(img)
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if opaque(src, x, y) then
        local top = not opaque(src, x, y - 1)
        local bot = not opaque(src, x, y + 1)
        if top then px(img, x, y, light) end
        if bot then px(img, x, y, shadow) end
      end
    end
  end
end

-- ---------------------------------------------------------------------------
-- Anatomy
-- ---------------------------------------------------------------------------

local HEAD_M = {
  {14,27,37},{15,25,39},{16,23,41},{17,22,42},{18,21,43},{19,21,43},
  {20,20,44},{21,20,44},{22,20,44},{23,20,44},{24,20,44},{25,20,44},
  {26,20,44},{27,20,44},{28,20,44},{29,20,44},{30,20,44},{31,20,44},
  {32,21,43},{33,21,43},{34,22,42},{35,22,42},{36,23,41},{37,23,41},
  {38,24,40},{39,26,38},{40,28,36},{41,30,34},
}
local HEAD_F = {
  {14,27,37},{15,25,39},{16,23,41},{17,22,42},{18,21,43},{19,21,43},
  {20,20,44},{21,20,44},{22,20,44},{23,20,44},{24,20,44},{25,20,44},
  {26,20,44},{27,20,44},{28,20,44},{29,20,44},{30,20,44},{31,20,44},
  {32,21,43},{33,21,43},{34,22,42},{35,23,41},{36,24,40},{37,25,39},
  {38,26,38},{39,28,36},{40,30,34},{41,31,33},
}

local BODY = {
  {38,29,35},{39,29,35},{40,29,35},{41,29,35},{42,29,35},{43,29,35},
  {44,29,35},{45,28,36},{46,25,39},{47,22,42},{48,19,45},{49,17,47},
  {50,15,49},{51,13,51},{52,12,52},{53,11,53},{54,10,54},{55,10,54},
  {56,10,54},{57,10,54},{58,10,54},{59,10,54},{60,10,54},{61,10,54},
  {62,10,54},{63,10,54},
}

local function findSpan(tbl, y)
  for _, s in ipairs(tbl) do
    if s[1] == y then return s[2], s[3] end
  end
  return nil
end

local function drawBackground(img, bg)
  ellipse(img, 32, 32, 30.4, 30.4, hx(bg.base))
  -- subtle 1px inner rim, cleaner against white UI panels
  local rim = hx(bg.rim)
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if opaque(img, x, y) then
        if not inside(x - 1, y) or not inside(x + 1, y) or not inside(x, y - 1) or not inside(x, y + 1)
          or not opaque(img, x - 1, y) or not opaque(img, x + 1, y) or not opaque(img, x, y - 1) or not opaque(img, x, y + 1) then
          px(img, x, y, rim)
        end
      end
    end
  end
end

local function drawEar(img, cx, skin)
  local e = newImg()
  ellipse(e, cx, 31, 2.0, 3.6, hx(skin.base))
  px(e, math.floor(cx), 32, hx(skin.shadow))
  px(e, math.floor(cx), 33, hx(skin.shadow))
  e = outlined(e, INK)
  return e
end

local function drawHead(img, skin, female)
  local rows = female and HEAD_F or HEAD_M
  for _, row in ipairs(rows) do
    local y, x0, x1 = row[1], row[2], row[3]
    rect(img, x0, y, x1, y, hx(skin.base))
  end
  -- right-side form shadow + chin shadow
  for _, row in ipairs(rows) do
    local y, x0, x1 = row[1], row[2], row[3]
    px(img, x1, y, hx(skin.shadow))
    if y >= 39 then px(img, x1 - 1, y, hx(skin.shadow)) end
  end
  -- cheek lights, nose bridge, chin
  px(img, 22, 31, hx(skin.light)); px(img, 41, 31, hx(skin.light))
  px(img, 31, 30, hx(skin.light)); px(img, 32, 30, hx(skin.light))
  px(img, 31, 39, hx(skin.light)); px(img, 32, 39, hx(skin.light))
  return outlined(img, INK)
end

local function drawNeckBody(img, skin, outfit)
  for _, row in ipairs(BODY) do
    local y, x0, x1 = row[1], row[2], row[3]
    rect(img, x0, y, x1, y, hx(skin.base))
  end
  -- neck shadow under chin
  rect(img, 30, 42, 34, 42, hx(skin.shadow))
  px(img, 29, 43, hx(skin.shadow)); px(img, 35, 43, hx(skin.shadow))
  px(img, 31, 44, hx(skin.light)); px(img, 33, 44, hx(skin.light))
  -- collarbones
  px(img, 28, 45, hx(skin.shadow)); px(img, 29, 45, hx(skin.shadow))
  px(img, 35, 45, hx(skin.shadow)); px(img, 36, 45, hx(skin.shadow))
  px(img, 31, 44, hx(skin.light)); px(img, 32, 44, hx(skin.light))
  return outlined(img, INK)
end

-- ---------------------------------------------------------------------------
-- Faces
-- ---------------------------------------------------------------------------

local function drawEyes(img, eye, female)
  local function eye_one(x0)
    local white = hx("#fff8f2")
    local top = 26
    -- upper lash, almond-shaped
    for x = x0 + 2, x0 + 5 do px(img, x, top, INK) end
    px(img, x0, top + 1, INK); px(img, x0 + 6, top + 1, INK)
    -- sclera + 3x3 iris
    for yy = top + 1, top + 3 do
      px(img, x0 + 1, yy, white)
      px(img, x0 + 2, yy, hx(eye.iris)); px(img, x0 + 3, yy, hx(eye.iris)); px(img, x0 + 4, yy, hx(eye.iris))
      px(img, x0 + 5, yy, white)
    end
    px(img, x0 + 2, top + 1, white)
    px(img, x0 + 4, top + 3, INK)
    if female then
      local outer = (x0 < 32) and x0 or (x0 + 6)
      px(img, outer, top - 1, INK)
    end
  end
  eye_one(23)
  eye_one(35)
end


local function drawBrows(img, hair, female, variant)
  local brow = hx(hair.base)
  local browLight = hx(hair.light)
  local leftBrow = {{23,23},{24,23},{25,22},{26,22},{27,23},{28,23}}
  local rightBrow = {{35,23},{36,23},{37,22},{38,22},{39,23},{40,23}}
  for _, p in ipairs(leftBrow) do px(img, p[1], p[2], brow) end
  for _, p in ipairs(rightBrow) do px(img, p[1], p[2], brow) end
  -- one lighter pixel at each arch keeps the brows readable on deep skin
  px(img, 25, 22, browLight); px(img, 37, 22, browLight)
  if not female and variant ~= "soft" then
    for x = 23, 25 do px(img, x, 24, brow) end
    for x = 38, 40 do px(img, x, 24, brow) end
  end
end


local function drawFaceBase(img, skin, female, variant)
  -- eyelid shadows sit on the skin, not on the eye sprite
  px(img, 24, 26, hx(skin.shadow)); px(img, 36, 26, hx(skin.shadow))
  for x = 24, 28 do px(img, x, 30, hx(skin.shadow)) end
  for x = 36, 40 do px(img, x, 30, hx(skin.shadow)) end
  -- nose: one soft shadow, one light plane
  px(img, 31, 31, hx(skin.light))
  px(img, 32, 32, hx(skin.shadow))
  if not female then px(img, 31, 32, hx(skin.shadow)) end
  px(img, 32, 33, hx(skin.light))
  -- mouth
  local lip = hx(skin.lip)
  local my = 36
  if variant == "open" then
    for x = 30, 34 do px(img, x, my, INK) end
    px(img, 30, my + 1, INK); px(img, 34, my + 1, INK)
    for x = 31, 33 do px(img, x, my + 1, hx("#7d3b44")) end
    for x = 31, 33 do px(img, x, my + 2, hx("#c96b72")) end
    px(img, 32, my + 2, lip)
  elseif variant == "neutral" then
    for x = 30, 34 do px(img, x, my + 1, INK) end
    px(img, 30, my, INK); px(img, 34, my, INK)
    px(img, 32, my + 2, lip)
  else
    px(img, 29, my, INK); px(img, 35, my, INK)
    for x = 30, 34 do px(img, x, my + 1, INK) end
    px(img, 30, my + 1, hx(skin.light)); px(img, 34, my + 1, hx(skin.light))
    if female then
      px(img, 31, my + 2, lip); px(img, 32, my + 2, lip); px(img, 33, my + 2, lip)
    else
      px(img, 32, my + 2, lip)
      px(img, 31, my + 2, hx(skin.light)); px(img, 33, my + 2, hx(skin.light))
    end
  end
  -- blush and freckles
  if variant ~= "plain" then
    px(img, 21, 32, hx(skin.blush)); px(img, 22, 32, hx(skin.blush))
    px(img, 42, 32, hx(skin.blush)); px(img, 43, 32, hx(skin.blush))
  end
  if variant == "freckles" then
    px(img, 27, 33, hx(skin.shadow)); px(img, 28, 34, hx(skin.shadow))
    px(img, 36, 33, hx(skin.shadow)); px(img, 37, 34, hx(skin.shadow))
    px(img, 30, 34, hx(skin.shadow)); px(img, 34, 34, hx(skin.shadow))
  end
end


local function drawFace(img, skin, hair, eye, female, variant)
  drawFaceBase(img, skin, female, variant)
  drawBrows(img, hair, female, variant)
  drawEyes(img, eye, female)
end

-- ---------------------------------------------------------------------------
-- Hair
-- ---------------------------------------------------------------------------

local function cap(img, extra)
  ellipse(img, 32, 18.5, 15.8, 8.7, extra)
  ellipse(img, 27, 13.5, 7.5, 4.2, extra)
end

local function hairShade(img, hair)
  rimShade(img, hx(hair.shadow), hx(hair.light))
end

local function hairFinish(img, hair)
  hairShade(img, hair)
  local src = copy(img)
  -- right-hand inner shadow gives the hair volume instead of a flat fill
  for y = 0, H - 1 do
    local maxx = -1
    for x = 0, W - 1 do if opaque(src, x, y) then maxx = x end end
    if maxx >= 0 then px(img, maxx, y, hx(hair.shadow)) end
  end
  -- soft crown shine band
  for y = 9, 14 do
    local minx, maxx = -1, -1
    for x = 0, W - 1 do
      if opaque(src, x, y) then
        if minx < 0 then minx = x end
        maxx = x
      end
    end
    if minx >= 0 then
      local w = maxx - minx
      for x = minx + math.floor(w * 0.22), minx + math.floor(w * 0.58) do
        if opaque(src, x, y) then px(img, x, y, hx(hair.light)) end
      end
    end
  end
  -- a few readable strands
  for _, p in ipairs({{26,16},{27,15},{34,17},{35,16},{30,13}}) do
    if opaque(src, p[1], p[2]) then px(img, p[1], p[2], hx(hair.light)) end
  end
  for _, p in ipairs({{37,18},{36,19},{24,18},{23,19}}) do
    if opaque(src, p[1], p[2]) then px(img, p[1], p[2], hx(hair.shadow)) end
  end
  return outlined(img, INK)
end

local function topBand(img, hair)
  local rows = {
    {13,22,42},{14,20,44},{15,19,45},{16,18,46},{17,18,46},
  }
  for _, r in ipairs(rows) do
    rect(img, r[2], r[1], r[3], r[1], hx(hair.base))
  end
end

local function fringeStraight(img, hair, drop)
  topBand(img, hair)
  rect(img, 18, 18, 46, 18, hx(hair.base))
  rect(img, 20, 19, 44, 19, hx(hair.base))
  rect(img, 24, 20, 40, 20, hx(hair.base))
  -- tiny strand tips break the straight bar, but stay above the brows
  for x = 28, 36, 4 do px(img, x, 20, hx(hair.base)) end
  for x = 29, 35, 6 do px(img, x, 19, hx(hair.shadow)) end
  if drop == "bob" then
    -- side panels curve inward toward the jaw
    for y = 20, 34 do
      local inset = (y <= 27) and 0 or math.floor((y - 27) * 0.55)
      rect(img, 17 + inset, y, 20 + inset, y, hx(hair.base))
      rect(img, 44 - inset, y, 47 - inset, y, hx(hair.base))
    end
    ellipse(img, 21, 34, 3.2, 3.6, hx(hair.base))
    ellipse(img, 43, 34, 3.2, 3.6, hx(hair.base))
  end
end

local function fringeCrop(img, hair)
  topBand(img, hair)
  rect(img, 18, 18, 45, 18, hx(hair.base))
  rect(img, 19, 19, 43, 19, hx(hair.base))
  rect(img, 22, 20, 39, 20, hx(hair.base))
  -- sideburn tips
  rect(img, 18, 18, 20, 23, hx(hair.base))
  rect(img, 44, 18, 46, 23, hx(hair.base))
  px(img, 19, 24, hx(hair.base)); px(img, 45, 24, hx(hair.base))
  -- a lifted quiff on one side
  ellipse(img, 26, 14, 6, 3.5, hx(hair.base))
end

local function fringeSide(img, hair)
  topBand(img, hair)
  rect(img, 17, 18, 46, 18, hx(hair.base))
  rect(img, 17, 19, 44, 19, hx(hair.base))
  rect(img, 18, 20, 41, 20, hx(hair.base))
  rect(img, 20, 21, 37, 21, hx(hair.base))
  rect(img, 17, 18, 20, 26, hx(hair.base))
  ellipse(img, 23, 15, 7, 4.5, hx(hair.base))
  -- part line
  for y = 14, 20 do px(img, 31, y, hx(hair.shadow)) end
  px(img, 32, 18, hx(hair.light)); px(img, 33, 17, hx(hair.light))
end

local function fringePulled(img, hair, longSide)
  topBand(img, hair)
  rect(img, 19, 18, 45, 18, hx(hair.base))
  rect(img, 21, 19, 43, 19, hx(hair.base))
  rect(img, 24, 20, 40, 20, hx(hair.base))
  -- center hairline peak
  rect(img, 30, 21, 34, 21, hx(hair.base))
  px(img, 31, 22, hx(hair.base)); px(img, 33, 22, hx(hair.base))
  -- baby hairs
  px(img, 21, 21, hx(hair.base)); px(img, 22, 22, hx(hair.base))
  px(img, 42, 21, hx(hair.base)); px(img, 41, 22, hx(hair.base))
  if longSide then
    rect(img, 18, 18, 21, 25, hx(hair.base))
    rect(img, 43, 18, 46, 25, hx(hair.base))
  end
  -- pull lines
  for y = 14, 19, 2 do px(img, 29, y, hx(hair.shadow)) end
  for y = 15, 19, 2 do px(img, 36, y, hx(hair.shadow)) end
end

local function curtainBangs(img, hair, wavy)
  topBand(img, hair)
  -- left lobe
  poly(img, {{32,15},{21,20},{18,26},{21,28},{24,26},{29,20}}, hx(hair.base))
  -- right lobe
  poly(img, {{32,15},{43,20},{46,26},{43,28},{40,26},{35,20}}, hx(hair.base))
  if wavy then
    ellipse(img, 19, 24, 3, 4, hx(hair.base))
    ellipse(img, 45, 24, 3, 4, hx(hair.base))
    ellipse(img, 22, 27, 2.5, 3, hx(hair.base))
    ellipse(img, 42, 27, 2.5, 3, hx(hair.base))
  end
  -- part
  for y = 14, 18 do px(img, 32, y, hx(hair.shadow)) end
end

local function styleCrop(skin, hair, female)
  local back = newImg(); cap(back, hx(hair.base)); ellipse(back, 32, 17, 15, 6, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg(); fringeCrop(front, hair)
  front = hairFinish(front, hair)
  return back, front
end

local function styleSide(skin, hair, female)
  local back = newImg(); cap(back, hx(hair.base)); ellipse(back, 26, 15, 10, 6, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg(); fringeSide(front, hair)
  -- strand details
  px(front, 26, 17, hx(hair.light)); px(front, 27, 16, hx(hair.light))
  for y = 18, 22 do px(front, 25, y, hx(hair.shadow)) end
  front = hairFinish(front, hair)
  return back, front
end

local function styleBob(skin, hair, female)
  local back = newImg()
  ellipse(back, 32, 20, 16, 10, hx(hair.base))
  rect(back, 17, 18, 47, 33, hx(hair.base))
  ellipse(back, 18, 32, 4, 5, hx(hair.base))
  ellipse(back, 46, 32, 4, 5, hx(hair.base))
  -- inward bob tips
  rect(back, 17, 34, 20, 36, hx(hair.base))
  rect(back, 44, 34, 47, 36, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg(); fringeStraight(front, hair, "bob")
  -- center part and two soft side strands
  for y = 14, 19 do px(front, 32, y, hx(hair.shadow)) end
  px(front, 30, 16, hx(hair.light)); px(front, 31, 15, hx(hair.light))
  px(front, 33, 16, hx(hair.light)); px(front, 34, 17, hx(hair.light))
  for y = 22, 33 do
    if opaque(front, 20, y) then px(front, 20, y, hx(hair.shadow)) end
    if opaque(front, 44, y) then px(front, 44, y, hx(hair.shadow)) end
    if opaque(front, 19, y) then px(front, 19, y, hx(hair.light)) end
    if opaque(front, 45, y) then px(front, 45, y, hx(hair.light)) end
  end
  front = hairFinish(front, hair)
  return back, front
end

local function styleLong(skin, hair, female)
  local back = newImg()
  ellipse(back, 32, 20, 16, 10, hx(hair.base))
  rect(back, 15, 18, 49, 52, hx(hair.base))
  ellipse(back, 16, 51, 5, 5, hx(hair.base))
  ellipse(back, 48, 51, 5, 5, hx(hair.base))
  -- soft widening
  poly(back, {{15,40},{13,50},{15,56},{22,53},{21,40}}, hx(hair.base))
  poly(back, {{49,40},{51,50},{49,56},{42,53},{43,40}}, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg(); curtainBangs(front, hair, false)
  for y = 20, 54 do
    local left0, left1, right0, right1
    if y <= 29 then
      left0, left1 = 16, 20; right0, right1 = 44, 48
    elseif y <= 42 then
      left0, left1 = 14, 19; right0, right1 = 45, 50
    else
      left0, left1 = 15, 20; right0, right1 = 44, 49
    end
    rect(front, left0, y, left1, y, hx(hair.base))
    rect(front, right0, y, right1, y, hx(hair.base))
  end
  ellipse(front, 17, 53, 3.5, 4, hx(hair.base))
  ellipse(front, 47, 53, 3.5, 4, hx(hair.base))
  -- long vertical strands give the curtain hair structure
  for y = 22, 52 do
    if opaque(front, 17, y) then px(front, 17, y, hx(hair.shadow)) end
    if opaque(front, 19, y) then px(front, 19, y, hx(hair.light)) end
    if opaque(front, 47, y) then px(front, 47, y, hx(hair.shadow)) end
    if opaque(front, 45, y) then px(front, 45, y, hx(hair.light)) end
  end
  front = hairFinish(front, hair)
  return back, front
end

local function styleWavy(skin, hair, female)
  local back = newImg()
  ellipse(back, 32, 20, 16, 10, hx(hair.base))
  rect(back, 15, 18, 49, 46, hx(hair.base))
  for _, p in ipairs({{15,30},{14,38},{15,46},{18,52},{24,54},{32,55},{40,54},{46,52},{49,46},{50,38},{49,30}}) do
    ellipse(back, p[1], p[2], 4, 5, hx(hair.base))
  end
  back = hairFinish(back, hair)
  local front = newImg(); curtainBangs(front, hair, true)
  rect(front, 15, 21, 20, 47, hx(hair.base))
  rect(front, 44, 21, 49, 47, hx(hair.base))
  for _, p in ipairs({{16,28},{15,36},{16,44},{20,50},{45,50},{48,44},{49,36},{48,28}}) do
    ellipse(front, p[1], p[2], 3, 4, hx(hair.base))
  end
  -- wave shadows
  for y = 24, 44, 6 do px(front, 18, y, hx(hair.shadow)); px(front, 46, y, hx(hair.shadow)) end
  front = hairFinish(front, hair)
  return back, front
end

local function stylePonytailHigh(skin, hair, female)
  local back = newImg()
  ellipse(back, 32, 20, 16, 9.5, hx(hair.base))
  -- ponytail behind, upper right
  ellipse(back, 47, 20, 7, 9, hx(hair.base))
  ellipse(back, 50, 28, 6, 8, hx(hair.base))
  ellipse(back, 51, 36, 4.5, 6, hx(hair.base))
  poly(back, {{45,13},{51,15},{55,26},{53,38},{48,34},{47,24}}, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg(); fringePulled(front, hair, false)
  -- hair tie
  rect(front, 44, 16, 47, 19, hx("#e8c16a"))
  px(front, 45, 17, hx("#a3762a")); px(front, 46, 18, hx("#a3762a"))
  front = hairFinish(front, hair)
  return back, front
end

local function stylePonytailLow(skin, hair, female)
  local back = newImg()
  ellipse(back, 32, 20, 16, 9.5, hx(hair.base))
  -- low side tail: rounded at the tie, tapering toward the shoulder
  ellipse(back, 45, 32, 4.8, 3.8, hx(hair.base))
  poly(back, {{43,30},{50,31},{54,40},{52,49},{47,50},{44,42}}, hx(hair.base))
  ellipse(back, 49, 48, 4.6, 4.8, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg()
  fringePulled(front, hair, true)
  -- gold hair tie
  rect(front, 43, 30, 47, 32, hx("#c9a15a"))
  rect(front, 44, 30, 46, 30, hx("#e8c16a"))
  px(front, 45, 31, hx("#a97c24"))
  front = hairFinish(front, hair)
  return back, front
end

local function styleBraids(skin, hair, female)
  local back = newImg()
  ellipse(back, 32, 20, 16, 9.5, hx(hair.base))
  rect(back, 18, 18, 46, 30, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg(); curtainBangs(front, hair, false)
  -- braids in front of shoulders
  for side = -1, 1, 2 do
    local x0 = side < 0 and 19 or 45
    for i = 0, 5 do
      local bx = x0 + side * math.floor(i * 0.8)
      local by = 26 + i * 4
      ellipse(front, bx, by, 2.7, 2.6, hx(i % 2 == 0 and hair.base or hair.light))
      px(front, bx - side, by + 1, hx(hair.shadow))
    end
    rect(front, x0 + side * 4, 50, x0 + side * 4 + 1, 51, hx("#e8c16a"))
    ellipse(front, x0 + side * 4, 53, 1.8, 2, hx(hair.base))
  end
  front = hairFinish(front, hair)
  return back, front
end

local function styleBun(skin, hair, female)
  local back = newImg(); ellipse(back, 32, 20, 16, 9.5, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg()
  -- top bun: one round mass with a clean highlight arc
  ellipse(front, 32, 8, 6, 6, hx(hair.base))
  for x = 28, 35 do
    if opaque(front, x, 4) then px(front, x, 4, hx(hair.light)) end
  end
  px(front, 27, 6, hx(hair.light)); px(front, 27, 7, hx(hair.light))
  for x = 29, 35 do
    if opaque(front, x, 13) then px(front, x, 13, hx(hair.shadow)) end
  end
  -- narrow tie under the bun
  rect(front, 28, 12, 36, 13, hx(hair.shadow))
  rect(front, 29, 12, 35, 12, hx("#e8c16a"))
  fringePulled(front, hair, true)
  front = hairFinish(front, hair)
  return back, front
end

local function styleSpaceBuns(skin, hair, female)
  local back = newImg(); cap(back, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg()
  ellipse(front, 19, 9, 5.5, 5.5, hx(hair.base))
  ellipse(front, 45, 9, 5.5, 5.5, hx(hair.base))
  ellipse(front, 19, 9, 2.5, 2.5, hx(hair.light))
  ellipse(front, 45, 9, 2.5, 2.5, hx(hair.light))
  rect(front, 16, 13, 22, 14, hx("#e8c16a"))
  rect(front, 42, 13, 48, 14, hx("#e8c16a"))
  fringeStraight(front, hair, nil)
  front = hairFinish(front, hair)
  return back, front
end

local function styleAfro(skin, hair, female)
  local back = newImg()
  for _, p in ipairs({{32,19,10},{22,18,7},{42,18,7},{17,22,5},{47,22,5},{20,13,5},{44,13,5},{27,11,5},{37,11,5},{32,27,9},{16,28,4},{48,28,4}}) do
    ellipse(back, p[1], p[2], p[3], p[3], hx(hair.base))
  end
  back = hairFinish(back, hair)
  local front = newImg()
  -- curly hairline
  for _, p in ipairs({{21,21,3},{26,20,3},{32,19,3},{38,20,3},{43,21,3},{18,25,3},{46,25,3},{19,29,2.5},{45,29,2.5}}) do
    ellipse(front, p[1], p[2], p[3], p[3], hx(hair.base))
  end
  -- texture dots
  for _, p in ipairs({{20,15},{25,12},{31,10},{37,12},{43,15},{18,24},{46,24},{24,17},{40,17}}) do
    px(front, p[1], p[2], hx(hair.light))
  end
  front = hairFinish(front, hair)
  return back, front
end

local function stylePixie(skin, hair, female)
  local back = newImg(); cap(back, hx(hair.base)); ellipse(back, 32, 16, 15, 5, hx(hair.base))
  back = hairFinish(back, hair)
  local front = newImg()
  topBand(front, hair)
  rect(front, 18, 18, 44, 18, hx(hair.base))
  rect(front, 18, 19, 42, 19, hx(hair.base))
  rect(front, 19, 20, 39, 20, hx(hair.base))
  -- asymmetric sweep: short at the left, longer at the right
  poly(front, {{30,17},{45,18},{44,22},{38,21},{33,20}}, hx(hair.base))
  rect(front, 18, 18, 20, 23, hx(hair.base))
  rect(front, 43, 18, 45, 25, hx(hair.base))
  px(front, 44, 26, hx(hair.base))
  -- choppy points above the brows
  px(front, 24, 21, hx(hair.base)); px(front, 30, 21, hx(hair.base))
  px(front, 36, 22, hx(hair.base)); px(front, 40, 22, hx(hair.base))
  -- part and shine
  for y = 14, 19 do px(front, 30, y, hx(hair.shadow)) end
  px(front, 27, 15, hx(hair.light)); px(front, 28, 14, hx(hair.light))
  px(front, 35, 17, hx(hair.light)); px(front, 36, 18, hx(hair.light))
  front = hairFinish(front, hair)
  return back, front
end

local STYLES = {
  { name = "crop",       fn = styleCrop },
  { name = "sidepart",   fn = styleSide },
  { name = "bob",        fn = styleBob },
  { name = "long",       fn = styleLong },
  { name = "wavy",       fn = styleWavy },
  { name = "ponytail",   fn = stylePonytailHigh },
  { name = "lowpony",    fn = stylePonytailLow },
  { name = "braids",     fn = styleBraids },
  { name = "bun",        fn = styleBun },
  { name = "spacebuns",  fn = styleSpaceBuns },
  { name = "afro",      fn = styleAfro },
  { name = "pixie",      fn = stylePixie },
}

-- ---------------------------------------------------------------------------
-- Outfits
-- ---------------------------------------------------------------------------

local function bodySpan(y)
  return findSpan(BODY, y)
end

local function clearEllipse(img, cx, cy, rx, ry)
  for y = math.floor(cy - ry), math.ceil(cy + ry) do
    for x = math.floor(cx - rx), math.ceil(cx + rx) do
      local dx, dy = (x - cx) / rx, (y - cy) / ry
      if dx * dx + dy * dy <= 1.0 and inside(x, y) then
        img:drawPixel(x, y, 0)
      end
    end
  end
end

local function shirtBase(img, outfit, neckRX, neckRY)
  local cy = 47
  for y = 46, 63 do
    local x0, x1 = bodySpan(y)
    if x0 then rect(img, x0, y, x1, y, hx(outfit.base)) end
  end
  clearEllipse(img, 32, cy, neckRX, neckRY)
  -- ribbed crew collar: one trim pixel, one shadow pixel just outside it
  for y = math.floor(cy - neckRY), math.ceil(cy + neckRY) do
    if y >= 46 then
      local dy = (y - cy) / neckRY
      if math.abs(dy) <= 1 then
        local dx = neckRX * math.sqrt(1 - dy * dy)
        local xa, xb = math.floor(32 - dx), math.ceil(32 + dx)
        if opaque(img, xa - 1, y) then px(img, xa - 1, y, hx(outfit.light)) end
        if opaque(img, xb + 1, y) then px(img, xb + 1, y, hx(outfit.light)) end
        if opaque(img, xa - 2, y) then px(img, xa - 2, y, hx(outfit.shadow)) end
        if opaque(img, xb + 2, y) then px(img, xb + 2, y, hx(outfit.shadow)) end
        if y >= 49 then
          if opaque(img, xa - 3, y) then px(img, xa - 3, y, hx(outfit.base)) end
          if opaque(img, xb + 3, y) then px(img, xb + 3, y, hx(outfit.base)) end
        end
      end
    end
  end
  -- inner shadow at the bottom of the opening
  for x = 30, 34 do
    if opaque(img, x, 50) then px(img, x, 50, hx(outfit.shadow)) end
  end
  -- right-side form shadow and a clean left rim light
  for y = 46, 63 do
    local x0, x1 = bodySpan(y)
    if x0 then
      px(img, x1, y, hx(outfit.shadow))
      if y >= 60 then px(img, x1 - 1, y, hx(outfit.shadow)) end
      px(img, x0, y, hx(outfit.light))
    end
  end
  -- bottom edge shade
  for x = 10, 54 do
    if opaque(img, x, 63) then px(img, x, 63, hx(outfit.shadow)) end
  end
end

local function drawOutfit(img, skin, outfit, kind)
  local o = outfit
  if kind == "hoodie" or kind == "navyhoodie" then
    shirtBase(img, o, 4.4, 3.2)
    -- hood folds sitting on both shoulders
    for side = -1, 1, 2 do
      local cx = 32 + side * 9
      ellipse(img, cx, 47, 4.6, 4.4, hx(o.shadow))
      ellipse(img, cx, 47, 3.2, 3.1, hx(o.base))
      px(img, cx - 2, 44, hx(o.light)); px(img, cx - 3, 45, hx(o.light))
      px(img, cx + 2, 50, hx(o.shadow))
    end
    -- drawstrings
    for y = 49, 55 do px(img, 28, y, hx(o.trim)); px(img, 36, y, hx(o.trim)) end
    rect(img, 27, 55, 28, 56, hx("#c9a15a")); rect(img, 36, 55, 37, 56, hx("#c9a15a"))
    -- collar shadow seats the hood
    for x = 29, 35 do
      if opaque(img, x, 51) then px(img, x, 51, hx(o.shadow)) end
    end
  elseif kind == "sweater" then
    shirtBase(img, o, 5.0, 3.4)
    -- collar seat and side ribbing, no polka dots
    for x = 29, 35 do
      if opaque(img, x, 51) then px(img, x, 51, hx(o.shadow)) end
    end
    for y = 54, 62, 4 do
      if opaque(img, 17, y) then px(img, 17, y, hx(o.shadow)) end
      if opaque(img, 46, y) then px(img, 46, y, hx(o.shadow)) end
      if opaque(img, 18, y) then px(img, 18, y, hx(o.shadow)) end
      if opaque(img, 45, y) then px(img, 45, y, hx(o.shadow)) end
    end
  elseif kind == "overalls" then
    local cream = { base = "#f2e6cb", shadow = "#d8c6a4", light = "#fff6e4", trim = "#ffffff" }
    shirtBase(img, cream, 5.0, 3.4)
    -- straps over the shoulders, slanting into the bib
    for y = 47, 51 do
      local lx = 21 + (y - 47)
      local rx = 42 - (y - 47)
      rect(img, lx, y, lx + 1, y, hx(o.base)); px(img, lx, y, hx(o.light))
      rect(img, rx - 1, y, rx, y, hx(o.base)); px(img, rx, y, hx(o.light))
    end
    -- denim bib
    rect(img, 25, 51, 39, 63, hx(o.base))
    rect(img, 25, 51, 39, 51, hx(o.light))
    rect(img, 25, 52, 26, 63, hx(o.shadow))
    rect(img, 38, 52, 39, 63, hx(o.shadow))
    px(img, 27, 52, hx("#e8c16a")); px(img, 37, 52, hx("#e8c16a"))
    -- pocket
    rect(img, 29, 56, 35, 56, hx(o.shadow))
    px(img, 30, 57, hx(o.shadow)); px(img, 34, 57, hx(o.shadow))
    px(img, 31, 53, hx(o.light)); px(img, 32, 53, hx(o.light))
  elseif kind == "polo" then
    shirtBase(img, o, 4.4, 3.0)
    -- collar leaves
    poly(img, {{27,46},{31,46},{32,50},{28,49}}, hx(o.trim))
    poly(img, {{37,46},{33,46},{32,50},{36,49}}, hx(o.trim))
    px(img, 28, 47, hx(o.shadow)); px(img, 36, 47, hx(o.shadow))
    -- placket and buttons
    rect(img, 31, 49, 33, 56, hx(o.light))
    px(img, 32, 50, hx(o.shadow)); px(img, 32, 53, hx(o.shadow))
    px(img, 31, 51, hx("#f2e6cb")); px(img, 33, 54, hx("#f2e6cb"))
  elseif kind == "cardigan" then
    local inner = { base = "#f2e6cb", shadow = "#d8c6a4", light = "#fff6e4", trim = "#ffffff" }
    shirtBase(img, inner, 5.2, 3.6)
    -- front panels leave a clean V of inner shirt
    for y = 47, 63 do
      local x0, x1 = bodySpan(y)
      if x0 then
        local left = 32 - math.floor((y - 45) * 0.7)
        local right = 32 + math.floor((y - 45) * 0.7)
        if left - 1 >= x0 then rect(img, x0, y, left - 1, y, hx(o.base)) end
        if right + 1 <= x1 then rect(img, right + 1, y, x1, y, hx(o.base)) end
        px(img, left - 1, y, hx(o.light)); px(img, right + 1, y, hx(o.light))
        px(img, left - 2, y, hx(o.shadow)); px(img, right + 2, y, hx(o.shadow))
      end
    end
    -- buttons along the left panel edge
    for y = 52, 61, 4 do
      local left = 32 - math.floor((y - 45) * 0.7) - 2
      px(img, left, y, hx("#e8c16a"))
    end
  elseif kind == "varsity" then
    shirtBase(img, o, 4.7, 3.2)
    -- cream sleeves
    local cream = hx(o.trim)
    for y = 52, 63 do
      local x0, x1 = bodySpan(y)
      if x0 then
        rect(img, x0, y, x0 + 3, y, cream)
        rect(img, x1 - 3, y, x1, y, cream)
        px(img, x0 + 4, y, hx(o.shadow)); px(img, x1 - 4, y, hx(o.shadow))
      end
    end
    -- ribbed collar
    for x = 26, 38 do
      if opaque(img, x, 48) then
        px(img, x, 48, (x % 2 == 0) and hx(o.light) or hx(o.shadow))
      end
    end
    -- zip
    rect(img, 32, 49, 32, 58, hx(o.light))
    rect(img, 31, 50, 31, 58, hx(o.shadow))
    -- snaps
    px(img, 29, 52, hx("#e8c16a")); px(img, 35, 52, hx("#e8c16a"))
    px(img, 29, 56, hx("#e8c16a")); px(img, 35, 56, hx("#e8c16a"))
  elseif kind == "tunic" then
    shirtBase(img, o, 5.8, 4.0)
    -- neat bow at the neckline
    rect(img, 30, 50, 31, 51, hx("#e8c16a")); rect(img, 33, 50, 34, 51, hx("#e8c16a"))
    px(img, 32, 50, hx("#c9a15a")); px(img, 32, 51, hx("#c9a15a"))
    px(img, 31, 52, hx("#c9a15a")); px(img, 33, 52, hx("#c9a15a"))
    -- soft folds
    px(img, 20, 56, hx(o.shadow)); px(img, 21, 57, hx(o.shadow))
    px(img, 43, 56, hx(o.shadow)); px(img, 42, 57, hx(o.shadow))
    px(img, 26, 59, hx(o.light)); px(img, 38, 59, hx(o.light))
  else
    -- tee
    shirtBase(img, o, 5.0, 3.4)
    -- collar seat shadow and two soft folds
    for x = 29, 35 do
      if opaque(img, x, 51) then px(img, x, 51, hx(o.shadow)) end
    end
    px(img, 23, 58, hx(o.shadow)); px(img, 24, 58, hx(o.shadow))
    px(img, 40, 59, hx(o.shadow)); px(img, 41, 59, hx(o.shadow))
  end
end

-- ---------------------------------------------------------------------------
-- Accessories (first pass: none; added below)
-- ---------------------------------------------------------------------------

local function ringEllipse(img, cx, cy, rx, ry, col)
  for y = math.floor(cy - ry), math.ceil(cy + ry) do
    for x = math.floor(cx - rx), math.ceil(cx + rx) do
      local dx, dy = (x - cx) / rx, (y - cy) / ry
      local d = dx * dx + dy * dy
      if d <= 1.0 then
        local ix, iy = (x - cx) / (rx - 1), (y - cy) / (ry - 1)
        if ix * ix + iy * iy > 1.0 then px(img, x, y, col) end
      end
    end
  end
end

local function star(img, cx, cy, size, col, shadow)
  local pts = {}
  for i = 0, 9 do
    local ang = -math.pi / 2 + i * math.pi / 5
    local r = (i % 2 == 0) and size or (size * 0.42)
    table.insert(pts, {cx + math.cos(ang) * r, cy + math.sin(ang) * r})
  end
  poly(img, pts, col)
  if shadow then
    for _, p in ipairs({{cx, cy + size - 1}, {cx + 1, cy - 1}, {cx - 1, cy - 1}}) do
      if opaque(img, p[1], p[2]) then px(img, p[1], p[2], shadow) end
    end
  end
end

local function drawAccessory(img, acc, hair, outfit, skin, seed)
  if acc == "none" then return end
  local variant = seed % 3
  local frame = hx("#4a2f26")
  local gold = hx("#e8c16a")
  local goldDark = hx("#b08a3a")

  if acc == "glasses_round" or acc == "glasses_square" then
    if acc == "glasses_round" then
      ringEllipse(img, 26, 28, 4.0, 3.2, frame)
      ringEllipse(img, 38, 28, 4.0, 3.2, frame)
      -- bridge and temples
      px(img, 30, 28, frame); px(img, 31, 28, frame); px(img, 33, 28, frame); px(img, 34, 28, frame)
      px(img, 21, 27, frame); px(img, 20, 27, frame)
      px(img, 42, 27, frame); px(img, 43, 27, frame)
      -- lens glint
      px(img, 23, 26, hx("#fff8f2")); px(img, 35, 26, hx("#fff8f2"))
      px(img, 28, 30, hx("#3a241e")); px(img, 40, 30, hx("#3a241e"))
    else
      -- square frames: top, bottom, sides
      rect(img, 22, 25, 30, 25, frame); rect(img, 22, 31, 30, 31, frame)
      rect(img, 22, 25, 22, 31, frame); rect(img, 30, 25, 30, 31, frame)
      rect(img, 34, 25, 42, 25, frame); rect(img, 34, 31, 42, 31, frame)
      rect(img, 34, 25, 34, 31, frame); rect(img, 42, 25, 42, 31, frame)
      px(img, 31, 28, frame); px(img, 33, 28, frame)
      px(img, 21, 27, frame); px(img, 20, 27, frame)
      px(img, 42, 27, frame); px(img, 43, 27, frame)
      px(img, 23, 26, hx("#fff8f2")); px(img, 35, 26, hx("#fff8f2"))
    end
  elseif acc == "beanie" then
    local cols = {
      { base = "#2f9e9a", shadow = "#1f6f6d", light = "#5fc4bd", cuff = "#f2e6cb", cuffSh = "#d8c6a4" },
      { base = "#d77a9a", shadow = "#a84f6d", light = "#f0a8be", cuff = "#f2e6cb", cuffSh = "#d8c6a4" },
      { base = "#e0ad42", shadow = "#a97c24", light = "#f2cf7a", cuff = "#7a4a2e", cuffSh = "#55301e" },
    }
    local c = cols[variant + 1]
    -- rounded dome, clipped above the cuff
    for y = 6, 17 do
      local dy = (y - 13.5) / 8.0
      if math.abs(dy) <= 1 then
        local dx = 13.2 * math.sqrt(1 - dy * dy)
        rect(img, math.floor(32 - dx), y, math.ceil(32 + dx), y, hx(c.base))
      end
    end
    -- folded cuff
    rect(img, 17, 17, 47, 20, hx(c.cuff))
    rect(img, 17, 21, 47, 21, hx(c.cuffSh))
    px(img, 17, 17, hx(c.cuffSh)); px(img, 47, 17, hx(c.cuffSh))
    -- knit ribs
    for x = 20, 44, 3 do
      for y = 8, 16 do
        if opaque(img, x, y) then px(img, x, y, hx(c.shadow)) end
      end
    end
    for x = 20, 44, 4 do px(img, x, 20, hx(c.cuffSh)) end
    -- crown light
    for x = 27, 37 do
      if opaque(img, x, 7) then
        px(img, x, 7, hx(c.light))
        if opaque(img, x, 8) then px(img, x, 8, hx(c.light)) end
      end
    end
    -- pom-pom
    ellipse(img, 32, 4, 3.6, 3.2, hx("#f2e6cb"))
    px(img, 31, 3, hx("#fff8e8")); px(img, 33, 5, hx("#d8c6a4"))
    img = outlined(img, INK)
    return img
  elseif acc == "beret" then
    local cols = {
      { base = "#d77a9a", shadow = "#a84f6d", light = "#f0a8be" },
      { base = "#e0ad42", shadow = "#a97c24", light = "#f2cf7a" },
      { base = "#5a9e5a", shadow = "#3f7a3f", light = "#82c07c" },
    }
    local c = cols[variant + 1]
    ellipse(img, 34, 12, 14, 5.5, hx(c.base))
    ellipse(img, 31, 10, 10, 4, hx(c.base))
    rect(img, 22, 15, 45, 15, hx(c.shadow))
    rect(img, 23, 16, 44, 16, hx(c.shadow))
    rect(img, 24, 14, 43, 14, hx(c.light))
    -- stem
    rect(img, 36, 4, 37, 6, hx(c.shadow))
    px(img, 36, 4, hx(c.light))
    -- asymmetry highlight
    px(img, 26, 7, hx(c.light)); px(img, 27, 7, hx(c.light)); px(img, 25, 8, hx(c.light))
    img = outlined(img, INK)
    return img
  elseif acc == "bow" then
    local cols = { "#d77a9a", "#e0ad42", "#2f9e9a" }
    local darks = { "#a84f6d", "#a97c24", "#1f6f6d" }
    local c = hx(cols[variant + 1])
    local cd = hx(darks[variant + 1])
    -- proper two-loop bow with a knot
    poly(img, {{45,17},{40,13},{40,21}}, c)
    poly(img, {{48,17},{53,13},{53,21}}, c)
    rect(img, 45, 16, 47, 18, cd)
    px(img, 45, 16, hx("#fff8f2")); px(img, 47, 16, hx("#fff8f2"))
    px(img, 41, 15, hx("#fff8f2")); px(img, 52, 15, hx("#fff8f2"))
    px(img, 41, 20, cd); px(img, 52, 20, cd)
    img = outlined(img, INK)
    return img
  elseif acc == "headphones" then
    local band = hx("#3b3a46")
    local bandLight = hx("#5f5d70")
    local cushion = hx(variant == 0 and "#2f9e9a" or (variant == 1 and "#d77a9a" or "#e0ad42"))
    -- headband parabola, 2px thick
    for x = 20, 44 do
      local t = (x - 32) / 12
      local y = math.floor(8 + t * t * 19)
      px(img, x, y, band); px(img, x, y + 1, band)
      if x >= 26 and x <= 38 and y == 8 then px(img, x, y, bandLight) end
    end
    -- ear cups
    for side = -1, 1, 2 do
      local cx = side < 0 and 18 or 46
      ellipse(img, cx, 29, 4.2, 5.2, band)
      ellipse(img, cx, 29, 2.6, 3.6, cushion)
      px(img, cx - 1, 27, hx("#6a6878")); px(img, cx + 1, 31, hx("#24232c"))
    end
    img = outlined(img, INK)
    return img
  elseif acc == "cap" then
    local cols = {
      { base = "#4a7fc1", shadow = "#35609a", light = "#77a4dd", brim = "#2f4f7a" },
      { base = "#e8694f", shadow = "#bd4834", light = "#f49a83", brim = "#8f3324" },
      { base = "#2f9e9a", shadow = "#1f6f6d", light = "#5fc4bd", brim = "#174f4e" },
    }
    local c = cols[variant + 1]
    for y = 6, 17 do
      local dy = (y - 13.5) / 8.0
      if math.abs(dy) <= 1 then
        local dx = 14.0 * math.sqrt(1 - dy * dy)
        rect(img, math.floor(32 - dx), y, math.ceil(32 + dx), y, hx(c.base))
      end
    end
    rect(img, 18, 17, 46, 17, hx(c.base))
    -- panel seams
    for y = 8, 17 do
      if opaque(img, 26, y) then px(img, 26, y, hx(c.shadow)) end
      if opaque(img, 38, y) then px(img, 38, y, hx(c.shadow)) end
      if opaque(img, 32, y) then px(img, 32, y, hx(c.shadow)) end
    end
    -- curved brim to the right
    rect(img, 43, 17, 53, 17, hx(c.brim))
    rect(img, 44, 18, 52, 18, hx(c.brim))
    rect(img, 46, 19, 51, 19, hx(c.shadow))
    px(img, 46, 17, hx(c.light)); px(img, 47, 17, hx(c.light)); px(img, 48, 17, hx(c.light))
    -- top button and crown light
    px(img, 32, 6, hx(c.light)); px(img, 33, 7, hx(c.shadow))
    for x = 25, 31 do
      if opaque(img, x, 7) then px(img, x, 7, hx(c.light)) end
    end
    img = outlined(img, INK)
    return img
  elseif acc == "flower" then
    local petal = hx("#fff8f2")
    local pink = hx("#f0a8be")
    local petalSh = hx("#d8c6a4")
    local center = gold
    local leaf = hx("#5a9e5a")
    -- two 5x5 blossoms on the left temple
    local blossoms = {{21, 17}, {17, 20}}
    for _, f in ipairs(blossoms) do
      local cx, cy = f[1], f[2]
      px(img, cx, cy - 2, petal)
      px(img, cx - 1, cy - 1, petal); px(img, cx + 1, cy - 1, petal)
      px(img, cx - 2, cy, petal); px(img, cx + 2, cy, petal)
      px(img, cx - 1, cy + 1, pink); px(img, cx + 1, cy + 1, pink)
      px(img, cx, cy + 2, pink)
      px(img, cx, cy, center)
      px(img, cx + 1, cy + 2, petalSh)
    end
    -- leaves
    ellipse(img, 18, 23, 2.4, 1.4, leaf)
    ellipse(img, 24, 20, 2.0, 1.2, leaf)
    px(img, 18, 22, hx("#3f7a3f")); px(img, 24, 19, hx("#3f7a3f"))
    return img
  elseif acc == "stars" then
  elseif acc == "flower" then
    local petal = hx("#fff8f2")
    local pink = hx("#f0a8be")
    local center = gold
    -- leaf
    ellipse(img, 19, 20, 2.5, 1.5, hx("#5a9e5a"))
    -- two small flowers on the left temple
    for _, f in ipairs({{22, 18}, {18, 15}}) do
      local cx, cy = f[1], f[2]
      px(img, cx - 1, cy, petal); px(img, cx + 1, cy, petal)
      px(img, cx, cy - 1, petal); px(img, cx, cy + 1, petal)
      px(img, cx, cy, center)
      px(img, cx, cy + 1, pink); px(img, cx + 1, cy, pink)
    end
    img = outlined(img, INK)
    return img
  elseif acc == "stars" then
    star(img, 43, 16, 4.0, gold, goldDark)
    star(img, 38, 20, 3.2, gold, goldDark)
    img = outlined(img, INK)
    return img
  end
end

-- ---------------------------------------------------------------------------
-- Compose one avatar
-- ---------------------------------------------------------------------------

local function buildHeadLayer(cfg)
  local earL = drawEar(newImg(), 19, cfg.skin)
  local earR = drawEar(newImg(), 45, cfg.skin)
  local headRaw = newImg()
  for _, row in ipairs(cfg.female and HEAD_F or HEAD_M) do
    rect(headRaw, row[2], row[1], row[3], row[1], hx(cfg.skin.base))
  end
  local headArt = drawHead(headRaw, cfg.skin, cfg.female)
  -- ears first, then head (the head covers the inner ear edge)
  local headLayer = newImg()
  for y = 0, H - 1 do for x = 0, W - 1 do
    local c = earL:getPixel(x, y); if alphaOf(c) > 0 then headLayer:drawPixel(x, y, c) end
    c = earR:getPixel(x, y); if alphaOf(c) > 0 then headLayer:drawPixel(x, y, c) end
  end end
  for y = 0, H - 1 do for x = 0, W - 1 do
    local c = headArt:getPixel(x, y); if alphaOf(c) > 0 then headLayer:drawPixel(x, y, c) end
  end end
  return headLayer
end


local function buildParts(cfg)
  local bg = newImg(); drawBackground(bg, cfg.bg)
  local back, front = cfg.style.fn(cfg.skin, cfg.hair, cfg.female)
  local body = newImg(); body = drawNeckBody(body, cfg.skin, cfg.outfit)
  local outfit = newImg(); drawOutfit(outfit, cfg.skin, cfg.outfit, cfg.outfitKind)
  local head = buildHeadLayer(cfg)
  local face = newImg(); drawFace(face, cfg.skin, cfg.hair, cfg.eye, cfg.female, cfg.variant)
  local acc = newImg(); acc = drawAccessory(acc, cfg.acc, cfg.hair, cfg.outfit, cfg.skin, cfg.seed) or acc
  return { background = bg, hair_back = back, body = body, outfit = outfit, head = head,
    face = face, hair_front = front, accessory = acc }
end


local function compose(cfg)
  local spr = Sprite(W, H, ColorMode.RGBA)
  local layers = {}
  local names = { "background", "hair_back", "body", "head", "face", "hair_front", "accessory" }
  for idx, n in ipairs(names) do
    local l
    if idx == 1 then
      l = spr.layers[1]
    else
      l = spr:newLayer()
    end
    l.name = n
    layers[n] = l
  end

  local parts = buildParts(cfg)
  -- the saved avatar has a combined body layer: skin + outfit
  local body = parts.body
  for y = 0, H - 1 do for x = 0, W - 1 do
    local c = parts.outfit:getPixel(x, y)
    if alphaOf(c) > 0 then body:drawPixel(x, y, c) end
  end end

  local imgs = { background = parts.background, hair_back = parts.hair_back, body = body,
    head = parts.head, face = parts.face, hair_front = parts.hair_front, accessory = parts.accessory }
  for _, n in ipairs(names) do
    spr:newCel(layers[n], 1, imgs[n])
  end
  return spr
end

-- ---------------------------------------------------------------------------
-- Preview
-- ---------------------------------------------------------------------------

local function preview()
  os.execute("mkdir -p " .. OUT)
  for i, st in ipairs(STYLES) do
    local cfg = {
      skin = SKINS[3], hair = HAIRS[3], eye = EYES[1], outfit = OUTFlTS[1], outfitKind = "tee",
      bg = BGS[2], female = true, style = st, acc = "none", variant = "smile", seed = i,
    }
    local spr = compose(cfg)
    local path = string.format("%s/style_%02d_%s.png", OUT, i, st.name)
    spr:saveAs(path)
    print("saved " .. path)
  end
end

local function previewMatrix()
  os.execute("mkdir -p " .. OUT)
  local accs = {"none","glasses_round","glasses_square","beanie","beret","bow","headphones","cap","flower","stars"}
  local styleForAcc = {"crop","bob","sidepart","crop","bob","long","long","crop","sidepart","pixie"}
  for i, a in ipairs(accs) do
    local st = STYLES[1]
    for _, s2 in ipairs(STYLES) do if s2.name == styleForAcc[i] then st = s2 end end
    local cfg = { skin = SKINS[3], hair = HAIRS[3], eye = EYES[1], outfit = OUTFlTS[1], outfitKind = "tee",
      bg = BGS[2], female = true, style = st, acc = a, variant = "smile", seed = i }
    local spr = compose(cfg)
    local path = string.format("%s/acc_%02d_%s.png", OUT, i, a)
    spr:saveAs(path); print("saved " .. path)
  end
  local kinds = {"tee","hoodie","sweater","overalls","polo","cardigan","varsity","tunic"}
  for i, k in ipairs(kinds) do
    local cfg = { skin = SKINS[3], hair = HAIRS[3], eye = EYES[1], outfit = OUTFlTS[i], outfitKind = k,
      bg = BGS[2], female = true, style = STYLES[3], acc = "none", variant = "smile", seed = i }
    local spr = compose(cfg)
    local path = string.format("%s/outfit_%02d_%s.png", OUT, i, k)
    spr:saveAs(path); print("saved " .. path)
  end
  -- skin tones, genders, backgrounds, eyes
  for i = 1, 8 do
    local cfg = { skin = SKINS[i], hair = HAIRS[(i % #HAIRS) + 1], eye = EYES[(i % #EYES) + 1],
      outfit = OUTFlTS[(i % #OUTFlTS) + 1], outfitKind = "tee", bg = BGS[(i % #BGS) + 1],
      female = (i % 2 == 0), style = STYLES[(i % #STYLES) + 1], acc = "none", variant = "smile", seed = i }
    local spr = compose(cfg)
    local path = string.format("%s/skin_%02d_%s.png", OUT, i, cfg.female and "f" or "m")
    spr:saveAs(path); print("saved " .. path)
  end
end

-- ---------------------------------------------------------------------------
-- Final 300 avatar set
-- ---------------------------------------------------------------------------

local ROOT = os.getenv("AVATAR_OUT") or "assets/ui/profile/avatars"
local PNG_DIR = ROOT .. "/png"
local ASE_DIR = ROOT .. "/aseprite"

local ALL_ACCS = {"none","glasses_round","glasses_square","beanie","beret","bow","headphones","cap","flower","stars"}

local function contains(tbl, value)
  for _, v in ipairs(tbl) do if v == value then return true end end
  return false
end

local function allowedFor(styleName)
  local noHeadwear = (styleName == "bun" or styleName == "spacebuns" or styleName == "afro" or styleName == "ponytail")
  if noHeadwear then
    return {"none","glasses_round","glasses_square","bow","flower","stars"}
  end
  return ALL_ACCS
end

local function keyOf(e)
  return table.concat({e.gender, e.style, e.hair, e.skin, e.outfit, e.eye, e.variant, e.bg, e.acc}, "|")
end

local function generateAll()
  os.execute('mkdir -p "' .. PNG_DIR .. '"')
  os.execute('mkdir -p "' .. ASE_DIR .. '"')
  local variants = {"smile","open","neutral","freckles"}

  -- deterministic tiny PRNG (Park-Miller), so the set is reproducible
  local seed = 123456789
  local function rnd()
    seed = (seed * 48271) % 2147483647
    return seed
  end
  local function shuffle(list)
    for i = #list, 2, -1 do
      local j = (rnd() % i) + 1
      list[i], list[j] = list[j], list[i]
    end
  end
  local function addN(list, value, n)
    for _ = 1, n do table.insert(list, value) end
  end

  -- balanced pools: every dimension is exactly represented
  local genderPool = {}
  addN(genderPool, "m", 150); addN(genderPool, "f", 150)
  local stylePool = {}
  for _, st in ipairs(STYLES) do addN(stylePool, st, 25) end
  local hairPool = {}
  for _, h in ipairs(HAIRS) do addN(hairPool, h, 30) end
  local skinPool = {}
  for i, sk in ipairs(SKINS) do addN(skinPool, sk, (i <= 4) and 38 or 37) end
  local outfitPool = {}
  for i, o in ipairs(OUTFlTS) do addN(outfitPool, o, (i <= 4) and 38 or 37) end
  local eyePool = {}
  for _, e in ipairs(EYES) do addN(eyePool, e, 60) end
  local variantPool = {}
  for _, v in ipairs(variants) do addN(variantPool, v, 75) end
  local bgPool = {}
  for _, b in ipairs(BGS) do addN(bgPool, b, 75) end

  -- Accessory pools are split by compatible hairstyles, then balanced globally:
  -- 30 of each accessory, no duplicates, no floating hats on updos.
  local accA = {}
  local accACounts = {
    { "none", 17 }, { "glasses_round", 17 }, { "glasses_square", 17 },
    { "bow", 17 }, { "flower", 16 }, { "stars", 16 },
  }
  for _, pair in ipairs(accACounts) do addN(accA, pair[1], pair[2]) end
  local accB = {}
  local accBCounts = {
    { "none", 13 }, { "glasses_round", 13 }, { "glasses_square", 13 },
    { "bow", 13 }, { "flower", 14 }, { "stars", 14 },
    { "beanie", 30 }, { "beret", 30 }, { "headphones", 30 }, { "cap", 30 },
  }
  for _, pair in ipairs(accBCounts) do addN(accB, pair[1], pair[2]) end

  for _, pool in ipairs({genderPool, stylePool, hairPool, skinPool, outfitPool, eyePool, variantPool, bgPool, accA, accB}) do
    shuffle(pool)
  end

  local used = {}
  local entries = {}
  local ai, bi = 1, 1
  local dup = 0
  for p = 1, 300 do
    local gender = genderPool[p]
    local style = stylePool[p]
    local hair = hairPool[p]
    local skin = skinPool[p]
    local outfit = outfitPool[p]
    local eye = eyePool[p]
    local variant = variantPool[p]
    local bg = bgPool[p]
    local noHeadwear = (style.name == "bun" or style.name == "spacebuns" or style.name == "afro" or style.name == "ponytail")
    local acc
    if noHeadwear then acc = accA[ai]; ai = ai + 1 else acc = accB[bi]; bi = bi + 1 end
    local e = {gender=gender, style=style.name, hair=hair.name, skin=skin.name, outfit=outfit.name,
      eye=eye.name, variant=variant, bg=bg.name, acc=acc, skinRef=skin, hairRef=hair, outfitRef=outfit, eyeRef=eye, bgRef=bg, styleRef=style, index=p}
    local key = keyOf(e)
    if used[key] then dup = dup + 1; print("DUPLICATE at " .. p) end
    used[key] = true
    e.id = string.format("avatar_%03d", p)
    entries[#entries + 1] = e
  end
  assert(ai - 1 == 100 and bi - 1 == 200, "accessory pool sizes do not match")
  assert(dup == 0, "duplicate avatar combinations: " .. dup)

  -- counts for the manifest and QA
  local counts = {}
  local function bump(cat, val)
    counts[cat] = counts[cat] or {}
    counts[cat][val] = (counts[cat][val] or 0) + 1
  end
  for _, e in ipairs(entries) do
    bump("gender", e.gender); bump("style", e.style); bump("hair", e.hair); bump("skin", e.skin)
    bump("outfit", e.outfit); bump("eye", e.eye); bump("variant", e.variant); bump("background", e.bg); bump("accessory", e.acc)
  end

  for _, e in ipairs(entries) do
    local cfg = {
      skin = e.skinRef, hair = e.hairRef, eye = e.eyeRef, outfit = e.outfitRef,
      outfitKind = e.outfit.kind, bg = e.bgRef, female = (e.gender == "f"),
      style = e.styleRef, acc = e.acc, variant = e.variant, seed = e.index,
    }
    local spr = compose(cfg)
    local png = PNG_DIR .. "/" .. e.id .. ".png"
    local ase = ASE_DIR .. "/" .. e.id .. ".aseprite"
    spr:saveAs(png)
    spr:saveAs(ase)
    e.png = "png/" .. e.id .. ".png"
    e.aseprite = "aseprite/" .. e.id .. ".aseprite"
    if e.index % 25 == 0 then print(string.format("generated %d/300", e.index)) end
  end

  -- manifest
  local f = assert(io.open(ROOT .. "/manifest.json", "w"))
  f:write('{\n  "version": 1,\n  "size": [64, 64],\n  "count": 300,\n')
  f:write('  "palette": { "outline": "#2a2230", "skin_tones": 8, "hair_colors": 10, "backgrounds": 4 },\n')
  f:write('  "counts": '..'{\n')
  local catOrder = {"gender","style","hair","skin","outfit","eye","variant","background","accessory"}
  for ci, cat in ipairs(catOrder) do
    f:write('    "'..cat..'": {')
    local vals = counts[cat]
    local keys = {}
    for k, _ in pairs(vals) do table.insert(keys, k) end
    table.sort(keys)
    for vi, k in ipairs(keys) do
      f:write(string.format('%s"%s": %d', vi > 1 and ", " or "", k, vals[k]))
    end
    f:write('}'..(ci < #catOrder and "," or "")..'\n')
  end
  f:write('  },\n  "avatars": [\n')
  for ei, e in ipairs(entries) do
    f:write(string.format('    {"id":"%s","png":"%s","aseprite":"%s","gender":"%s","skin":"%s","hair_style":"%s","hair_color":"%s","accessory":"%s","outfit":"%s","background":"%s","eye_color":"%s","face":"%s"}%s\n',
      e.id, e.png, e.aseprite, e.gender, e.skin, e.style, e.hair, e.acc, e.outfit, e.bg, e.eye, e.variant, ei < #entries and "," or ""))
  end
  f:write('  ]\n}\n')
  f:close()

  print("TOTAL " .. #entries)
  for _, cat in ipairs(catOrder) do
    io.write(cat .. ": ")
    for k, v in pairs(counts[cat]) do io.write(k .. "=" .. v .. " ") end
    io.write("\n")
  end
  assert(#entries == 300, "expected 300 avatars")
end

-- ---------------------------------------------------------------------------
-- Modular parts for the in-game avatar builder
-- ---------------------------------------------------------------------------

local PARTS_DIR = ROOT .. "/parts"

local function generateParts()
  local dirs = { "background", "body", "outfit", "head", "face", "hair", "accessory" }
  for _, d in ipairs(dirs) do os.execute('mkdir -p "' .. PARTS_DIR .. "/" .. d .. '"') end
  local function save_part(img, path)
    local spr = Sprite(W, H, ColorMode.RGBA)
    local layer = spr.layers[1]
    layer.name = "part"
    spr:newCel(layer, 1, img)
    spr:saveAs(PARTS_DIR .. "/" .. path)
  end
  local base_skin = SKINS[3]
  local base_hair = HAIRS[3]
  local base_outfit = OUTFlTS[1]
  local count = 0

  for _, bg in ipairs(BGS) do
    local img = newImg(); drawBackground(img, bg)
    save_part(img, "background/" .. bg.name .. ".png"); count = count + 1
  end
  for _, skin in ipairs(SKINS) do
    local img = newImg(); img = drawNeckBody(img, skin, base_outfit)
    save_part(img, "body/" .. skin.name .. ".png"); count = count + 1
  end
  for _, outfit in ipairs(OUTFlTS) do
    local img = newImg(); drawOutfit(img, base_skin, outfit, outfit.kind)
    save_part(img, "outfit/" .. outfit.name .. ".png"); count = count + 1
  end
  for _, gender in ipairs({ { key = "f", female = true }, { key = "m", female = false } }) do
    for _, skin in ipairs(SKINS) do
      local img = buildHeadLayer({ skin = skin, female = gender.female })
      save_part(img, "head/" .. gender.key .. "_" .. skin.name .. ".png"); count = count + 1
    end
  end
  local variants = { "smile", "open", "neutral", "freckles" }
  for _, gender in ipairs({ { key = "f", female = true }, { key = "m", female = false } }) do
    for _, skin in ipairs(SKINS) do
      for _, variant in ipairs(variants) do
        local img = newImg(); drawFaceBase(img, skin, gender.female, variant)
        save_part(img, string.format("face/base_%s_%s_%s.png", gender.key, skin.name, variant)); count = count + 1
      end
    end
    for _, hair in ipairs(HAIRS) do
      local img = newImg(); drawBrows(img, hair, gender.female, "smile")
      save_part(img, string.format("face/brows_%s_%s.png", gender.key, hair.name)); count = count + 1
    end
    for _, eye in ipairs(EYES) do
      local img = newImg(); drawEyes(img, eye, gender.female)
      save_part(img, string.format("face/eyes_%s_%s.png", gender.key, eye.name)); count = count + 1
    end
  end
  for _, style in ipairs(STYLES) do
    for _, hair in ipairs(HAIRS) do
      local back, front = style.fn(base_skin, hair, true)
      save_part(back, string.format("hair/%s_%s_back.png", style.name, hair.name)); count = count + 1
      save_part(front, string.format("hair/%s_%s_front.png", style.name, hair.name)); count = count + 1
    end
  end
  local acc_seeds = { beanie = 0, beret = 0, bow = 0, headphones = 0, cap = 0 }
  for _, acc in ipairs(ALL_ACCS) do
    if acc ~= "none" then
      local img = newImg()
      img = drawAccessory(img, acc, base_hair, base_outfit, base_skin, acc_seeds[acc] or 0) or img
      save_part(img, "accessory/" .. acc .. ".png"); count = count + 1
    end
  end
  print("PARTS TOTAL " .. count)
end

local mode = os.getenv("AVATAR_MODE") or "avatars"
if mode == "parts" then
  generateParts()
else
  generateAll()
end
