local media = require("utils.media")
local lsp = require("utils.lsp")

return {
	"nvim-lualine/lualine.nvim",
	name = "lualine",
	dependencies = { "nvim-tree/nvim-web-devicons", name = "nvim-web-devicons" },
	config = function()
		require("lualine").setup({
			options = {
				section_separators = { left = "", right = "" },
				disabled_filetypes = {
					statusline = {
						"snacks_dashboard",
						"snacks_picker_input",
						"snacks_picker_list",
						"snacks_picker_preview",
						"snacks_layout_box",
					},
					winbar = {
						"snacks_dashboard",
						"snacks_picker_input",
						"snacks_picker_list",
						"snacks_picker_preview",
						"snacks_layout_box",
					},
				},
			},
			sections = {
				lualine_a = { "mode" },
				lualine_b = {
					function()
						local track = media.now_playing
						if not track then
							return ""
						end

						local icon = (track.playing_state == "playing") and "󰎆" or "󰏤" -- play / pause icons

						local title = track.title
						if #title > 30 then
							title = title:sub(1, 27) .. "..."
						end

						return string.format("%s %s", icon, title)
					end,
				},
				lualine_c = {},
				lualine_x = {
					{
						function()
							if vim.fn.executable("claude") == 1 then
								return "󰚩 "
							end
							return ""
						end,
						on_click = function()
							if vim.fn.executable("tmux") == 1 and vim.env.TMUX then
								vim.fn.jobstart({ "tmux", "select-window", "-t", "dev:ai" }, { detach = true })
							else
								vim.notify("Not in tmux", vim.log.levels.WARN, { title = "Claude" })
							end
						end,
					},
				},
				lualine_y = { "progress" },
				lualine_z = {
					{
						function()
							local primary = lsp.get_primary_lsp()

							if primary then
								return primary
							end
							return ""
						end,

						on_click = function()
							local snacks = require("snacks")
							local primary = lsp.get_primary_lsp()
							if primary then
								snacks.notify.info(primary, { title = "LSP active" })
							else
								snacks.notify.warn("No LSP attached", { title = "LSP inactive" })
							end
						end,
					},
				},
			},
			inactive_sections = {
				lualine_a = {},
				lualine_b = {},
				lualine_c = {},
				lualine_x = {},
				lualine_y = {},
				lualine_z = {},
			},
		})
	end,
}
