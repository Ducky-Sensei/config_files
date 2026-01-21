-- C++ specific settings and autocommands
-- This file sets up additional C++ development configurations

local M = {}

-- Setup function to be called from init.lua
function M.setup()
	-- Autocmd group for C++ settings
	local cpp_group = vim.api.nvim_create_augroup("CppSettings", { clear = true })

	-- C++ file type settings
	vim.api.nvim_create_autocmd("FileType", {
		group = cpp_group,
		pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
		callback = function()
			-- Set tab width to 4 for C++
			vim.opt_local.tabstop = 4
			vim.opt_local.shiftwidth = 4
			vim.opt_local.expandtab = true
			vim.opt_local.softtabstop = 4

			-- Better comment formatting
			vim.opt_local.commentstring = "// %s"
			vim.opt_local.comments = "sl:/*,mb:*,elx:*/,://,:///"

			-- Enable line wrapping at 120 characters
			vim.opt_local.textwidth = 120
			vim.opt_local.colorcolumn = "120"

			-- Ensure clangd is started for this buffer
			vim.defer_fn(function()
				local bufnr = vim.api.nvim_get_current_buf()
				local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "clangd" })
				if #clients == 0 then
					-- Manually start clangd using vim.lsp.start
					local root_dir = vim.fs.root(bufnr, {
						"compile_commands.json",
						"compile_flags.txt",
						".git",
						"CMakeLists.txt",
					})

					if root_dir then
						vim.lsp.start({
							name = "clangd",
							cmd = { "clangd",
								"--background-index",
								"--clang-tidy",
								"--completion-style=detailed",
								"--header-insertion=iwyu",
								"--header-insertion-decorators",
								"--pch-storage=memory",
								"--function-arg-placeholders",
								"--fallback-style=llvm",
								"--all-scopes-completion",
								"--compile-commands-dir=build",
								"--query-driver=/usr/bin/c++,/usr/bin/g++,/usr/bin/clang++",
								"-j=4",
								"--log=error",
							},
							root_dir = root_dir,
							capabilities = require("cmp_nvim_lsp").default_capabilities(),
						})
					end
				end
			end, 200)
		end,
	})

	-- Create compile_commands.json reminder
	vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
		group = cpp_group,
		pattern = { "*.cpp", "*.cc", "*.cxx", "*.c", "*.h", "*.hpp", "*.hxx" },
		callback = function()
			-- Check if we're in a C++ project
			local cwd = vim.fn.getcwd()
			local has_cmake = vim.fn.filereadable(cwd .. "/CMakeLists.txt") == 1
			local has_compile_commands = vim.fn.filereadable(cwd .. "/compile_commands.json") == 1
				or vim.fn.filereadable(cwd .. "/build/compile_commands.json") == 1

			-- If CMake project but no compile_commands.json, show a hint
			if has_cmake and not has_compile_commands then
				vim.defer_fn(function()
					vim.notify(
						"CMake project detected. Generate compile_commands.json for better LSP support:\n"
							.. "cmake -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=1",
						vim.log.levels.INFO,
						{ title = "C++ LSP Hint" }
					)
				end, 1000)
			end
		end,
		once = true, -- Only show once per session
	})

	-- Auto-run keybinding: automatically finds and runs the built executable
	vim.api.nvim_create_autocmd("FileType", {
		group = cpp_group,
		pattern = { "c", "cpp" },
		callback = function()
			-- <leader>cr: Auto-find and run the executable in build/
			vim.keymap.set("n", "<leader>cr", function()
				local build_dir = vim.fn.getcwd() .. "/build"
				if vim.fn.isdirectory(build_dir) == 0 then
					vim.notify("Build directory not found. Run <leader>cb first.", vim.log.levels.ERROR)
					return
				end

				-- Find the first executable in build/
				local handle = io.popen("find " .. build_dir .. " -maxdepth 1 -type f -executable 2>/dev/null | head -1")
				if handle then
					local exe = handle:read("*a"):gsub("%s+$", "")
					handle:close()
					if exe ~= "" then
						vim.cmd("split | terminal " .. exe)
					else
						vim.notify("No executable found in build/", vim.log.levels.ERROR)
					end
				end
			end, { desc = "CMake: Run (auto-detect)", silent = true })
		end,
	})

	-- Header guard generation for new header files
	vim.api.nvim_create_autocmd("BufNewFile", {
		group = cpp_group,
		pattern = { "*.h", "*.hpp", "*.hxx" },
		callback = function()
			local filename = vim.fn.expand("%:t")
			local guard = string.upper(filename:gsub("[^%w]", "_"))
			local lines = {
				"#ifndef " .. guard,
				"#define " .. guard,
				"",
				"",
				"",
				"#endif  // " .. guard,
			}
			vim.api.nvim_buf_set_lines(0, 0, 0, false, lines)
			vim.api.nvim_win_set_cursor(0, { 4, 0 })
		end,
	})

	-- CMake file detection
	vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
		group = cpp_group,
		pattern = "CMakeLists.txt",
		callback = function()
			vim.opt_local.filetype = "cmake"
		end,
	})

	-- Highlight TODO, FIXME, NOTE, etc. in C++ comments
	vim.api.nvim_create_autocmd("FileType", {
		group = cpp_group,
		pattern = { "c", "cpp" },
		callback = function()
			vim.fn.matchadd("Todo", "\\(TODO\\|FIXME\\|NOTE\\|HACK\\|XXX\\)")
		end,
	})
end

return M
