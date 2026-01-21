return {
	"olexsmir/gopher.nvim",
	ft = "go",
	build = function()
		vim.cmd.GoInstallDeps()
	end,
	config = function(_, opts)
		opts = {}
		require("gopher").setup(opts)

		-- Set up key mappings (Corrected)
		vim.keymap.set("n", "<leader>goj", function()
			vim.cmd("GoTagAdd json")
		end, { desc = "Gopher: Add json tags" }) -- For adding struct tags

		vim.keymap.set("n", "<leader>gic", function()
			vim.cmd("GoImpl")
		end, { desc = "Gopher: Implement Interface" }) -- For implementing interfaces

		vim.keymap.set("n", "<leader>gt", function()
			vim.cmd("GoTestAdd")
		end, { desc = "Gopher: Generate Test" }) -- For generating unit tests for a function

		vim.keymap.set("n", "<leader>gta", function()
			vim.cmd("GoGet")
		end, { desc = "Gopher: Get All" }) -- For getting all dependencies

		vim.keymap.set("n", "<leader>ga", function()
			vim.cmd("GoTestsAll")
		end, { desc = "Gopher: Generate All Tests" }) -- For generating all tests

		vim.keymap.set("n", "<leader>gie", function()
			vim.cmd("GoIfErr")
		end, { desc = "Gopher: Generate If Err" }) -- For generating if err checks

		vim.keymap.set("n", "<leader>gc", function()
			vim.cmd("GoCmt")
		end, { desc = "Gopher: Generate Comment" }) -- For generating comments
	end,
}
