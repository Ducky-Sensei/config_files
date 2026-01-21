return {
	{
		"rest-nvim/rest.nvim",
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
		},
		config = function()
			vim.keymap.set("n", "<leader>ho", "<cmd>Rest open<cr>", { desc = "Open REST client" })
			vim.keymap.set("n", "<leader>hr", "<cmd>Rest run<cr>", { desc = "Run REST request" })

			-- Set up result buffer and auto-format
			vim.api.nvim_create_autocmd("FileType", {
				pattern = { "json" },
				callback = function()
					vim.api.nvim_set_option_value("formatprg", "jq", { scope = "local" })
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter",
		opts = function(_, opts)
			opts.ensure_installed = opts.ensure_installed or {}
			table.insert(opts.ensure_installed, "http")
		end,
		build = ":TSUpdate",
		config = function()
			vim.filetype.add({
				extension = {
					http = "http",
				},
			})
		end,
	},
}
