package.path = package.path .. ";./lua/?.lua"
local color = require("tailwindcss-shades.color")

local function test_hex_to_rgb()
  local rgb = color.hex_to_rgb("#ff0000")
  assert(rgb.r == 255 and rgb.g == 0 and rgb.b == 0)
  
  rgb = color.hex_to_rgb("00ff00")
  assert(rgb.r == 0 and rgb.g == 255 and rgb.b == 0)
  
  rgb = color.hex_to_rgb("#abc")
  assert(rgb.r == 170 and rgb.g == 187 and rgb.b == 204)
  
  print("test_hex_to_rgb passed")
end

local function test_rgb_to_hex()
  local hex = color.rgb_to_hex({ r = 255, g = 0, b = 0 })
  assert(hex == "#ff0000")
  
  hex = color.rgb_to_hex({ r = 170, g = 187, b = 204 })
  assert(hex == "#aabbcc")
  
  print("test_rgb_to_hex passed")
end

local function test_mix()
  local c1 = { r = 255, g = 255, b = 255 }
  local c2 = { r = 0, g = 0, b = 0 }
  local mixed = color.mix(c1, c2, 0.5)
  assert(mixed.r == 127.5 and mixed.g == 127.5 and mixed.b == 127.5)
  
  print("test_mix passed")
end

local function test_generate_palette()
  local palette = color.generate_palette("#3b82f6") -- Blue 500
  assert(palette["500"] == "#3b82f6")
  assert(palette["50"] ~= nil)
  assert(palette["950"] ~= nil)
  
  print("Palette for #3b82f6:")
  for k, v in pairs(palette) do
    print(k, v)
  end
  print("test_generate_palette passed")
end

test_hex_to_rgb()
test_rgb_to_hex()
test_mix()
test_generate_palette()
