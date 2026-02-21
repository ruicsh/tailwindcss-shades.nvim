local color = require("tailwindcss-shades.color")

local M = {}

local COLOR_MAP = {
	black = "000000",
	white = "FFFFFF",
	gray = "A0AEC0",
	red = "F56565",
	orange = "ED8936",
	yellow = "ECC94B",
	green = "48BB78",
	teal = "38B2AC",
	blue = "4299E1",
	indigo = "667EEA",
	purple = "9F7AEA",
	pink = "ED64A6",
}

---Simple color namer finding the closest color in COLOR_MAP
---@param color_str string
---@return string
local function name_color(color_str)
	local rgb = color.parse_color(color_str)
	if not rgb then
		return "customColor"
	end

	local closest_name = "customColor"
	local min_dist = math.huge

	for name, target_hex in pairs(COLOR_MAP) do
		local target_rgb = color.hex_to_rgb(target_hex)
		if target_rgb then
			local dist = (rgb.r - target_rgb.r) ^ 2 + (rgb.g - target_rgb.g) ^ 2 + (rgb.b - target_rgb.b) ^ 2
			if dist < min_dist then
				min_dist = dist
				closest_name = name
			end
		end
	end

	return closest_name
end

---Generate the palette string for Tailwind
---@param color_name string
---@param palette table<string, string>
---@param indent string
---@return string
local function format_palette(color_name, palette, indent)
	local keys = { "50", "100", "200", "300", "400", "500", "600", "700", "800", "900", "950" }
	local lines = {}
	table.insert(lines, string.format("%s: {", color_name))
	for _, k in ipairs(keys) do
		table.insert(lines, string.format("%s  ['%s']: '%s',", indent, k, palette[k]))
	end
	table.insert(lines, "},")
	return table.concat(lines, "\n")
end

---Generate CSS variables format
---@param color_name string
---@param palette table<string, string>
---@param indent string
---@return string
local function format_css_vars(color_name, palette, indent)
	local keys = { "50", "100", "200", "300", "400", "500", "600", "700", "800", "900", "950" }
	local lines = {}
	for _, k in ipairs(keys) do
		table.insert(lines, string.format("--color-%s-%s: %s;", color_name, k, palette[k]))
	end
	return table.concat(lines, "\n" .. indent)
end

function M.setup(opts)
	-- Placeholder for future configuration
end

function M.generate_tailwind_palette(css_vars)
	local start_pos, end_pos
	local selected_text

	-- Check if in visual mode
	local mode = vim.api.nvim_get_mode().mode
	if mode == "v" or mode == "V" or mode == " " then
		-- Get selection bounds
		-- Note: getpos("'<") and getpos("'>") are 1-based, columns are 1-based
		local _, start_line, start_col, _ = unpack(vim.fn.getpos("'<"))
		local _, end_line, end_col, _ = unpack(vim.fn.getpos("'>"))

		-- Correct for 0-indexed API
		-- vim.api.nvim_buf_get_text takes 0-indexed line and col
		-- start_col is 1-based, so subtract 1.
		-- end_col is inclusive in visual mode marks? Actually, it depends.
		-- For visual character mode, end_col is the last character.
		-- For nvim_buf_get_text, the end column is exclusive.
		local lines = vim.api.nvim_buf_get_text(0, start_line - 1, start_col - 1, end_line - 1, end_col, {})
		selected_text = table.concat(lines, "\n")
		start_pos = { start_line, start_col - 1 }
		end_pos = { end_line, end_col }
	else
		-- Normal mode: find hex code under cursor
		local cursor = vim.api.nvim_win_get_cursor(0)
		local line_num = cursor[1]
		local col_num = cursor[2]
		local line = vim.api.nvim_get_current_line()

		-- Find # or hex digits around cursor
		-- A simpler way: search for the boundaries of a potential hex color
		local s, e = 0, 0
		local found = false
		while true do
			s, e = line:find("#?%x+", e + 1)
			if not s then
				break
			end
			if col_num >= s - 1 and col_num < e then
				-- Check if it's a valid hex length (3, 4, 6, 8 excluding #)
				local hex = line:sub(s, e)
				local pure_hex = hex:gsub("#", "")
				if #pure_hex == 3 or #pure_hex == 6 or #pure_hex == 4 or #pure_hex == 8 then
					selected_text = hex
					start_pos = { line_num, s - 1 }
					end_pos = { line_num, e }
					found = true
					break
				end
			end
		end

		if not found then
			-- Fallback to <cword>
			selected_text = vim.fn.expand("<cword>")
			local s_col = vim.fn.match(line, selected_text)
			local e_col = s_col + #selected_text
			start_pos = { line_num, s_col }
			end_pos = { line_num, e_col }
		end
	end

	if not selected_text or selected_text == "" then
		-- If nothing selected, just prompt with empty default
		selected_text = ""
	end

	-- Ask for the color first
	vim.ui.input({
		prompt = "Base Color (hex or rgb): ",
		default = selected_text,
	}, function(input_color)
		if not input_color or input_color == "" then
			return
		end

		local palette = color.generate_palette(input_color)
		if not palette then
			vim.notify("Invalid color format: " .. input_color, vim.log.levels.ERROR)
			return
		end

		-- Ask user for the color name
		vim.ui.input({
			prompt = "Enter color name: ",
			default = name_color(input_color),
		}, function(color_name)
			if not color_name or color_name == "" then
				vim.notify("Color name is required", vim.log.levels.WARN)
				return
			end

			local indent = string.rep(" ", vim.fn.indent(start_pos[1]))

			local result
			if css_vars then
				result = format_css_vars(color_name, palette, indent)
			else
				result = format_palette(color_name, palette, indent)
			end

			vim.api.nvim_buf_set_text(
				0,
				start_pos[1] - 1,
				start_pos[2],
				end_pos[1] - 1,
				end_pos[2],
				vim.split(result, "\n")
			)
			vim.notify("Generated color palette for " .. color_name, vim.log.levels.INFO)
		end)
	end)
end

return M
