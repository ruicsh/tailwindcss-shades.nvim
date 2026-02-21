local M = {}

---@class RGB
---@field r number 0-255
---@field g number 0-255
---@field b number 0-255

---Convert hex string to RGB
---@param hex string
---@return RGB|nil
function M.hex_to_rgb(hex)
  hex = hex:gsub("#", "")
  if #hex == 3 then
    return {
      r = tonumber(hex:sub(1, 1):rep(2), 16),
      g = tonumber(hex:sub(2, 2):rep(2), 16),
      b = tonumber(hex:sub(3, 3):rep(2), 16),
    }
  elseif #hex == 6 then
    return {
      r = tonumber(hex:sub(1, 2), 16),
      g = tonumber(hex:sub(3, 4), 16),
      b = tonumber(hex:sub(5, 6), 16),
    }
  end
  return nil
end

---Convert RGB to hex string
---@param rgb RGB
---@return string
function M.rgb_to_hex(rgb)
  return string.format("#%02x%02x%02x",
    math.floor(math.max(0, math.min(255, rgb.r))),
    math.floor(math.max(0, math.min(255, rgb.g))),
    math.floor(math.max(0, math.min(255, rgb.b)))
  )
end

---Mix two colors with a weight
---@param color1 RGB
---@param color2 RGB
---@param weight number 0-1 (weight of color2)
---@return RGB
function M.mix(color1, color2, weight)
  local w = weight
  return {
    r = color1.r * (1 - w) + color2.r * w,
    g = color1.g * (1 - w) + color2.g * w,
    b = color1.b * (1 - w) + color2.b * w,
  }
end

---Parse color string (hex or rgb) to RGB
---@param color string
---@return RGB|nil
function M.parse_color(color)
  if color:match("^#?%x+$") then
    return M.hex_to_rgb(color)
  end
  
  -- Match rgb(r, g, b) or r, g, b
  local r, g, b = color:match("rgb%s*%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*%)")
  if not r then
    r, g, b = color:match("(%d+)%s*,%s*(%d+)%s*,%s*(%d+)")
  end
  
  if r and g and b then
    return {
      r = tonumber(r),
      g = tonumber(g),
      b = tonumber(b)
    }
  end
  
  return nil
end

local WHITE = { r = 255, g = 255, b = 255 }
local BLACK = { r = 0, g = 0, b = 0 }

---Generate a palette from a base color
---@param base_color string|RGB
---@return table<string, string>|nil
function M.generate_palette(base_color)
  local base_rgb
  if type(base_color) == "string" then
    base_rgb = M.parse_color(base_color)
  else
    base_rgb = base_color
  end
  
  if not base_rgb then return nil end

  local base_hex = M.rgb_to_hex(base_rgb)

  -- Weights for tints (mixing with white) and shades (mixing with black)
  -- 500 is the base color (0% mix)
  -- 50-400 are tints (higher is closer to white)
  -- 600-950 are shades (higher is closer to black)
  -- These values are approximations to get a nice range
  return {
    ["50"]  = M.rgb_to_hex(M.mix(base_rgb, WHITE, 0.95)),
    ["100"] = M.rgb_to_hex(M.mix(base_rgb, WHITE, 0.90)),
    ["200"] = M.rgb_to_hex(M.mix(base_rgb, WHITE, 0.75)),
    ["300"] = M.rgb_to_hex(M.mix(base_rgb, WHITE, 0.60)),
    ["400"] = M.rgb_to_hex(M.mix(base_rgb, WHITE, 0.30)),
    ["500"] = base_hex:sub(1, 1) == "#" and base_hex or "#" .. base_hex,
    ["600"] = M.rgb_to_hex(M.mix(base_rgb, BLACK, 0.15)),
    ["700"] = M.rgb_to_hex(M.mix(base_rgb, BLACK, 0.30)),
    ["800"] = M.rgb_to_hex(M.mix(base_rgb, BLACK, 0.45)),
    ["900"] = M.rgb_to_hex(M.mix(base_rgb, BLACK, 0.60)),
    ["950"] = M.rgb_to_hex(M.mix(base_rgb, BLACK, 0.75)),
  }
end

return M
