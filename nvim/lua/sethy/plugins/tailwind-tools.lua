-- tailwind-tools.lua
return {
	"luckasRanarison/tailwind-tools.nvim",
	name = "tailwind-tools",
	build = ":UpdateRemotePlugins",
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-telescope/telescope.nvim", -- optional
		"neovim/nvim-lspconfig", -- optional
	},
	config = function()
		require("tailwind-tools").setup({
			server = {
				override = false, -- Don't let tailwind-tools setup the LSP
			},
			document_color = {
				enabled = true,
				kind = "background",
				debounce = 100,
			},
		})
	end,
	opts = {}, -- your configuration
}
