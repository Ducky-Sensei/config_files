return {
	-- Clangd extensions for better C++ support
	{
		"p00f/clangd_extensions.nvim",
		ft = { "c", "cpp", "objc", "objcpp", "cuda" },
		config = function()
			require("clangd_extensions").setup({
				-- Enable inlay hints
				inlay_hints = {
					inline = vim.fn.has("nvim-0.10") == 1,
					only_current_line = false,
					only_current_line_autocmd = { "CursorHold" },
					show_parameter_hints = true,
					parameter_hints_prefix = "<- ",
					other_hints_prefix = "=> ",
					max_len_align = false,
					max_len_align_padding = 1,
					right_align = false,
					right_align_padding = 7,
					highlight = "Comment",
					priority = 100,
				},
				-- AST tree viewer
				ast = {
					role_icons = {
						type = "",
						declaration = "",
						expression = "",
						specifier = "",
						statement = "",
						["template argument"] = "",
					},
					kind_icons = {
						Compound = "",
						Recovery = "",
						TranslationUnit = "",
						PackExpansion = "",
						TemplateTypeParm = "",
						TemplateTemplateParm = "",
						TemplateParamObject = "",
					},
				},
				-- Memory usage viewer
				memory_usage = {
					border = "rounded",
				},
				-- Symbol info on hover
				symbol_info = {
					border = "rounded",
				},
			})

			-- Keybindings for C++ specific actions
			vim.api.nvim_create_autocmd("FileType", {
				pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
				callback = function()
					local bufnr = vim.api.nvim_get_current_buf()
					local opts = { buffer = bufnr, silent = true }

					-- Switch between source and header
					opts.desc = "Switch between source/header"
					vim.keymap.set("n", "<leader>ch", "<cmd>ClangdSwitchSourceHeader<CR>", opts)

					-- View symbol info
					opts.desc = "Symbol info"
					vim.keymap.set("n", "<leader>ci", "<cmd>ClangdSymbolInfo<CR>", opts)

					-- View AST
					opts.desc = "View AST"
					vim.keymap.set("n", "<leader>ct", "<cmd>ClangdAST<CR>", opts)

					-- View type hierarchy
					opts.desc = "Type hierarchy"
					vim.keymap.set("n", "<leader>cH", "<cmd>ClangdTypeHierarchy<CR>", opts)

					-- Toggle inlay hints
					opts.desc = "Toggle inlay hints"
					vim.keymap.set("n", "<leader>cI", function()
						if vim.lsp.inlay_hint then
							vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }))
						end
					end, opts)
				end,
			})
		end,
	},

	-- CMake integration
	{
		"Civitasv/cmake-tools.nvim",
		ft = { "c", "cpp", "cmake" },
		dependencies = {
			"nvim-lua/plenary.nvim",
		},
		config = function()
			require("cmake-tools").setup({
				cmake_command = "cmake",
				ctest_command = "ctest",
				cmake_build_directory = "build",
				cmake_build_directory_prefix = "", -- if you want build/${preset}
				cmake_generate_options = { "-DCMAKE_EXPORT_COMPILE_COMMANDS=1" },
				cmake_build_options = {},
				cmake_console_size = 10,
				cmake_show_console = "always", -- "always", "only_on_error"
				cmake_dap_configuration = {
					name = "CMake Debug",
					type = "codelldb",
					request = "launch",
					stopOnEntry = false,
					runInTerminal = true, -- Run in terminal for better output
					console = "integratedTerminal",
				},
				cmake_executor = {
					name = "terminal",
					opts = {},
					default_opts = {
						terminal = {
							name = "CMake Terminal",
							prefix_name = "[CMake] ",
							split_direction = "horizontal",
							split_size = 11,
						},
					},
				},
				cmake_runner = {
					name = "terminal",
					opts = {},
					default_opts = {
						terminal = {
							name = "CMake Runner",
							prefix_name = "[CMake Run] ",
							split_direction = "horizontal",
							split_size = 11,
						},
					},
				},
				cmake_variants_message = {
					short = { show = true },
					long = { show = true, max_length = 40 },
				},
				cmake_dap_open_command = require("dap").continue,
			})

			-- CMake keybindings
			vim.api.nvim_create_autocmd("FileType", {
				pattern = { "c", "cpp", "cmake" },
				callback = function()
					local opts = { silent = true }

					-- CMake generation
					opts.desc = "CMake: Generate"
					vim.keymap.set("n", "<leader>cg", "<cmd>CMakeGenerate<CR>", opts)

					-- CMake build
					opts.desc = "CMake: Build"
					vim.keymap.set("n", "<leader>cb", "<cmd>CMakeBuild<CR>", opts)

					-- Note: <leader>cr is handled in cpp-settings.lua with auto-detection

					-- CMake debug
					opts.desc = "CMake: Debug"
					vim.keymap.set("n", "<leader>cd", "<cmd>CMakeDebug<CR>", opts)

					-- CMake select build target
					opts.desc = "CMake: Select Build Target"
					vim.keymap.set("n", "<leader>ct", "<cmd>CMakeSelectBuildTarget<CR>", opts)

					-- CMake select build type
					opts.desc = "CMake: Select Build Type"
					vim.keymap.set("n", "<leader>cT", "<cmd>CMakeSelectBuildType<CR>", opts)

					-- CMake clean
					opts.desc = "CMake: Clean"
					vim.keymap.set("n", "<leader>cC", "<cmd>CMakeClean<CR>", opts)
				end,
			})
		end,
	},
}
