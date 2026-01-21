return {
	{
		"mason-org/mason-lspconfig.nvim",
		version = "^1.0.0",
		lazy = false,
	},
	{
		"mason-org/mason.nvim",
		version = "^1.0.0",
		lazy = false,
		dependencies = {
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			"neovim/nvim-lspconfig",
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function()
			local mason = require("mason")
			local mason_lspconfig = require("mason-lspconfig")
			local mason_tool_installer = require("mason-tool-installer")
			local cmp_nvim_lsp = require("cmp_nvim_lsp")
			local capabilities = cmp_nvim_lsp.default_capabilities()

			mason.setup({
				ui = {
					icons = {
						package_installed = "✓",
						package_pending = "➜",
						package_uninstalled = "✗",
					},
				},
			})

			mason_lspconfig.setup({
				ensure_installed = {
					"lua_ls",
					"elixirls",
					"html",
					"cssls",
					"tailwindcss",
					"emmet_ls",
					"emmet_language_server",
					"eslint",
					"biome",
					"pyright",
					"csharp_ls",
					"clangd",
					"cmake", -- CMake LSP for modern C++ projects
				},
				automatic_installation = true,
			})

			mason_tool_installer.setup({
				ensure_installed = {
					"prettier",
					"flake8",
					"isort",
					"js-debug-adapter",
					"debugpy",
					"csharpier",
					"netcoredbg",
					"codelldb", -- C++ debugger
					"clang-format", -- C++ formatter
					"cmakelang", -- CMake formatter/linter
					"cpptools", -- Additional C++ debugging tools
				},
			})

			local function get_poetry_python_path()
				local cwd = vim.fn.getcwd()
				local venv_python = cwd .. "/.venv/bin/python"

				if vim.fn.filereadable(venv_python) == 1 then
					return venv_python
				end

				if vim.fn.filereadable(cwd .. "/pyproject.toml") == 1 then
					local handle = io.popen("poetry env info --executable 2>/dev/null")
					if handle ~= nil then
						local result = handle:read("*a")
						handle:close()
						result = result:gsub("%s+$", "")
						if result and vim.fn.filereadable(result) == 1 then
							return result
						end
					end
				end

				return vim.fn.exepath("python3")
			end

			local function root_pattern(...)
				local patterns = { ... }
				return function(fname)
					return vim.fs.root(fname, patterns)
				end
			end

			mason_lspconfig.setup_handlers({
				function(server_name)
					if
						not vim.tbl_contains({
							"lua_ls",
							"emmet_ls",
							"ts_ls",
							"emmet_language_server",
							"elixirls",
							"pyright",
							"js-debug-adapter",
							"clangd",
							"cmake",
							"eslint",
							"biome",
							"tailwindcss",
						}, server_name)
					then
						vim.lsp.config(server_name, {
							capabilities = capabilities,
						})
						vim.lsp.enable(server_name)
					end
				end,

				["tailwindcss"] = function()
					vim.lsp.config("tailwindcss", {
						capabilities = vim.tbl_deep_extend("force", capabilities, {
							textDocument = {
								colorProvider = {
									dynamicRegistration = true,
								},
							},
						}),
						on_attach = function(client, bufnr)
							local ok, tailwind_tools = pcall(require, "tailwind-tools.lsp")
							if ok then
								tailwind_tools.on_attach(client, bufnr)
							end
						end,
						filetypes = {
							"html",
							"css",
							"scss",
							"javascript",
							"javascriptreact",
							"typescript",
							"typescriptreact",
							"vue",
							"svelte",
						},
						root_dir = root_pattern(
							"tailwind.config.js",
							"tailwind.config.cjs",
							"tailwind.config.mjs",
							"tailwind.config.ts",
							"postcss.config.js",
							"postcss.config.cjs",
							"package.json"
						),
						settings = {
							tailwindCSS = {
								experimental = {
									classRegex = {
										{ "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
										{ "cx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
									},
								},
							},
						},
					})
					vim.lsp.enable("tailwindcss")
				end,

				["biome"] = function()
					vim.lsp.config("biome", {
						capabilities = capabilities,
						filetypes = {
							"javascript",
							"javascriptreact",
							"json",
							"jsonc",
							"typescript",
							"typescriptreact",
							"astro",
							"svelte",
							"vue",
							"css",
						},
						root_dir = root_pattern("biome.json", "biome.jsonc"),
					})
					vim.lsp.enable("biome")
				end,

				["eslint"] = function()
					vim.lsp.config("eslint", {
						capabilities = capabilities,
						settings = {
							codeAction = {
								disableRuleComment = { enable = true, location = "separateLine" },
								showDocumentation = { enable = true },
							},
							codeActionOnSave = { enable = true, mode = "all" },
							format = true,
							nodePath = "node_modules/",
							workingDirectory = { mode = "location" },
							experimental = {
								useFlatConfig = true,
							},
							validate = "probe",
						},
						filetypes = {
							"javascript",
							"javascriptreact",
							"typescript",
							"typescriptreact",
							"vue",
							"svelte",
						},
						root_dir = root_pattern(
							"eslint.config.js",
							"eslint.config.mjs",
							".eslintrc",
							".eslintrc.js",
							".eslintrc.json",
							".eslintrc.yaml",
							".eslintrc.yml",
							"package.json"
						),
					})
					vim.lsp.enable("eslint")
				end,

				["ts_ls"] = function()
					vim.lsp.config("ts_ls", {
						capabilities = capabilities,
						on_attach = function(client)
							client.server_capabilities.documentFormattingProvider = false
						end,
					})
					vim.lsp.enable("ts_ls")
				end,

				["lua_ls"] = function()
					vim.lsp.config("lua_ls", {
						capabilities = capabilities,
						settings = {
							Lua = {
								diagnostics = { globals = { "vim" } },
								completion = { callSnippet = "Replace" },
								workspace = {
									library = {
										[vim.fn.expand("$VIMRUNTIME/lua")] = true,
										[vim.fn.stdpath("config") .. "/lua"] = true,
									},
								},
							},
						},
					})
					vim.lsp.enable("lua_ls")
				end,

				["emmet_ls"] = function()
					vim.lsp.config("emmet_ls", {
						capabilities = capabilities,
						filetypes = {
							"html",
							"typescriptreact",
							"javascriptreact",
							"css",
							"sass",
							"scss",
							"less",
							"svelte",
						},
					})
					vim.lsp.enable("emmet_ls")
				end,

				["emmet_language_server"] = function()
					vim.lsp.config("emmet_language_server", {
						capabilities = capabilities,
						filetypes = {
							"css",
							"eruby",
							"html",
							"javascript",
							"javascriptreact",
							"less",
							"sass",
							"scss",
							"pug",
							"typescriptreact",
						},
					})
					vim.lsp.enable("emmet_language_server")
				end,

				["elixirls"] = function()
					vim.lsp.config("elixirls", {
						capabilities = capabilities,
						settings = {
							elixirLS = {
								dialyzerEnabled = true,
								fetchDeps = false,
								enableTestLenses = true,
							},
						},
					})
					vim.lsp.enable("elixirls")
				end,

				["pyright"] = function()
					vim.lsp.config("pyright", {
						capabilities = capabilities,
						settings = {
							python = {
								pythonPath = get_poetry_python_path(),
							},
						},
					})
					vim.lsp.enable("pyright")
				end,

				["clangd"] = function()
					local clangd_capabilities = vim.tbl_deep_extend("force", capabilities, {
						offsetEncoding = { "utf-16" }, -- clangd uses utf-16 offset encoding
					})

					vim.lsp.config("clangd", {
						capabilities = clangd_capabilities,
						cmd = {
							"clangd",
							"--background-index", -- Index project in background
							"--clang-tidy", -- Enable clang-tidy diagnostics
							"--completion-style=detailed", -- Detailed completion
							"--header-insertion=iwyu", -- Insert headers with include-what-you-use
							"--header-insertion-decorators", -- Show decorators for inserted headers
							"--pch-storage=memory", -- Store PCH in memory for speed
							"--function-arg-placeholders", -- Show function arg placeholders
							"--fallback-style=llvm", -- Use LLVM style as fallback
							"--all-scopes-completion", -- Show completions from all scopes
							"--compile-commands-dir=build", -- Look for compile_commands.json in build/
							"--query-driver=/usr/bin/c++,/usr/bin/g++,/usr/bin/clang++", -- Query system compilers
							"-j=4", -- Use 4 workers for background indexing
							"--log=error", -- Only log errors to reduce noise
						},
						filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
						root_dir = root_pattern(
							"compile_commands.json",
							"compile_flags.txt",
							".git",
							"CMakeLists.txt"
						),
						on_attach = function(client, bufnr)
							-- Enable inlay hints for C++ (shows auto types, parameter names, etc.)
							if vim.lsp.inlay_hint then
								vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
							end
						end,
						init_options = {
							clangdFileStatus = true, -- Show file status in statusline
							usePlaceholders = true,
							completeUnimported = true, -- Suggest completions for unimported headers
							semanticHighlighting = true,
						},
					})
					vim.lsp.enable("clangd")
				end,

				["cmake"] = function()
					vim.lsp.config("cmake", {
						capabilities = capabilities,
						filetypes = { "cmake" },
						root_dir = root_pattern("CMakeLists.txt", "build"),
					})
					vim.lsp.enable("cmake")
				end,
			})
		end,
	},
}
