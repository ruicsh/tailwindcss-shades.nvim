local plugin = require("tailwindcss-shades")

vim.api.nvim_create_user_command("TailwindShadesGenerate", function()
  plugin.generate_tailwind_palette(false)
end, { range = true, desc = "Generate Tailwind CSS color palette" })

vim.api.nvim_create_user_command("TailwindShadesGenerateCSSVars", function()
  plugin.generate_tailwind_palette(true)
end, { range = true, desc = "Generate Tailwind CSS color palette as CSS variables" })
