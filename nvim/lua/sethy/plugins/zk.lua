return {
	"zk-org/zk-nvim",
	dependencies = { "nvim-telescope/telescope.nvim" },
	config = function()
		-- Define the notebook path
		local notebook_path = os.getenv("ZK_NOTEBOOK_DIR") or "/home/ducky/Private/notes/zk"

		-- Verify notebook path exists
		if vim.fn.isdirectory(notebook_path) == 0 then
			vim.notify("Notebook directory " .. notebook_path .. " does not exist", vim.log.levels.ERROR)
			return
		end

		-- Setup zk-nvim
		local status, zk = pcall(require, "zk")
		if not status then
			vim.notify("Failed to load zk-nvim", vim.log.levels.ERROR)
			return
		end

		zk.setup({
			picker = "telescope",
			lsp = {
				config = {
					cmd = { "zk", "lsp", "--notebook-dir", notebook_path },
					name = "zk",
				},
				auto_attach = {
					enabled = true,
					filetypes = { "markdown" },
				},
			},
			notebook = {
				path = notebook_path,
			},
		})

		-- Helper function to run zk commands in notebook directory
		local function run_in_notebook_dir(fn)
			local original_dir = vim.fn.getcwd()
			vim.cmd("cd " .. notebook_path)
			local success, result = pcall(fn)
			vim.cmd("cd " .. original_dir)
			return success, result
		end

		-- Keymap for creating a new note
		vim.keymap.set("n", "<leader>zn", function()
			vim.ui.input({ prompt = "Title: " }, function(title)
				title = title and title ~= "" and title or "Untitled"
				vim.notify("Creating note with title: " .. title, vim.log.levels.INFO)
				local success, result = run_in_notebook_dir(function()
					return zk.new({
						dir = notebook_path .. "/ideas",
						title = title,
						extra = {
							template = "default.md",
						},
					})
				end)
				if not success then
					vim.notify("Failed to create note: " .. tostring(result), vim.log.levels.ERROR)
				end
			end)
		end, { desc = "Create new Zettelkasten note" })

		-- Keymap for creating a daily note
		vim.keymap.set("n", "<leader>zd", function()
			local success, result = run_in_notebook_dir(function()
				return zk.new({
					dir = notebook_path .. "/journal",
					extra = {
						template = "daily.md",
					},
				})
			end)
			if not success then
				vim.notify("Failed to create daily note: " .. tostring(result), vim.log.levels.ERROR)
			end
		end, { desc = "Create new daily note" })

		-- Keymap for searching notes
		vim.keymap.set("n", "<leader>zf", function()
			local success, result = run_in_notebook_dir(function()
				return vim.cmd("ZkNotes { dir = '" .. notebook_path .. "' }")
			end)
			if not success then
				vim.notify("Failed to search notes: " .. tostring(result), vim.log.levels.ERROR)
			end
		end, { desc = "Find Zettelkasten notes" })

		-- Keymap for inserting a wikilink
		vim.keymap.set("n", "<leader>zl", function()
			local success, result = run_in_notebook_dir(function()
				return vim.cmd("ZkInsertLink { dir = '" .. notebook_path .. "' }")
			end)
			if not success then
				vim.notify("Failed to insert wikilink: " .. tostring(result), vim.log.levels.ERROR)
			end
		end, { desc = "Insert wikilink to note" })
	end,
}
