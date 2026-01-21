return {
	"mfussenegger/nvim-lint",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		local lint = require("lint")
		local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

		local function get_linters_by_ft()
			local linters = {
				javascript = { },
				typescript = { },
				javascriptreact = { },
				typescriptreact = { },
				svelte = {},
				python = {},
				elixir = { "credo" },
				cpp = { "cpplint" },
			}
			return linters
		end

		lint.linters_by_ft = get_linters_by_ft()

		lint.linters.cpplint.args = {
			"--filter=-legal",
			"--linelength=80",
			"$FILENAME",
		}

		vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
			group = lint_augroup,
			callback = function()
				lint.linters_by_ft = get_linters_by_ft()
				lint.try_lint()
			end,
		})
	end,
}
