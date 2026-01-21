return {
	"stevearc/conform.nvim",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		local conform = require("conform")

		-- Helper function to check if a file exists
		local function file_exists(name)
			local f = io.open(name, "r")
			if f ~= nil then
				io.close(f)
				return true
			else
				return false
			end
		end

		-- Helper to check for config files in project root
		local function has_config(patterns)
			local root = vim.fn.getcwd()
			for _, pattern in ipairs(patterns) do
				if file_exists(root .. "/" .. pattern) then
					return true
				end
			end
			return false
		end

		-- Helper to check if package is in package.json
		local function has_package(package_name)
			local root = vim.fn.getcwd()
			local package_json = root .. "/package.json"
			if file_exists(package_json) then
				local f = io.open(package_json, "r")
				if f then
					local content = f:read("*all")
					f:close()
					return content:match('"' .. package_name .. '"') ~= nil
				end
			end
			return false
		end

		conform.setup({
			formatters_by_ft = {
				-- JavaScript/TypeScript: Try Biome first, fallback to Prettier
				javascript = function()
					if has_config({ "biome.json", "biome.jsonc" }) then
						return { "biome" }
					else
						return { "prettier" }
					end
				end,
				typescript = function()
					if has_config({ "biome.json", "biome.jsonc" }) then
						return { "biome" }
					else
						return { "prettier" }
					end
				end,
				javascriptreact = function()
					if has_config({ "biome.json", "biome.jsonc" }) then
						return { "biome" }
					else
						return { "prettier" }
					end
				end,
				typescriptreact = function()
					if has_config({ "biome.json", "biome.jsonc" }) then
						return { "biome" }
					else
						return { "prettier" }
					end
				end,
				json = function()
					if has_config({ "biome.json", "biome.jsonc" }) then
						return { "biome" }
					else
						return { "prettier" }
					end
				end,
				jsonc = function()
					if has_config({ "biome.json", "biome.jsonc" }) then
						return { "biome" }
					else
						return { "prettier" }
					end
				end,

				-- Python: Use what's available
				python = function()
					local formatters = {}
					-- Ruff can do both formatting and import sorting
					if has_config({ "ruff.toml", "pyproject.toml", ".ruff.toml" }) or has_package("ruff") then
						table.insert(formatters, "ruff_format")
						table.insert(formatters, "ruff_organize_imports")
					else
						-- Fallback to black + isort if no ruff
						if has_config({ "pyproject.toml", ".black", "black.toml" }) or has_package("black") then
							table.insert(formatters, "black")
						end
						if
							has_config({ "pyproject.toml", ".isort.cfg", "setup.cfg", "tox.ini" })
							or has_package("isort")
						then
							table.insert(formatters, "isort")
						end
					end
					return formatters
				end,

				-- Other languages with Prettier support
				svelte = { "prettier" },
				css = { "prettier" },
				html = { "prettier" },
				yaml = { "prettier" },
				markdown = { "prettier" },
				graphql = { "prettier" },
				liquid = { "prettier" },

				-- Other languages
				lua = { "stylua" },
				c = { "clang-format" },
				cpp = { "clang-format" },
				cmake = { "cmakelang" },
				elixir = { "mix" },
				go = { "gofumpt", "goimports-reviser", "golines" },
			},

			format_on_save = function(bufnr)
				-- Enable format-on-save for C++ with a .clang-format file
				local ft = vim.bo[bufnr].filetype
				if ft == "c" or ft == "cpp" then
					-- Check if .clang-format exists in project root
					local root = vim.fn.getcwd()
					if not file_exists(root .. "/.clang-format") then
						return -- Don't auto-format if no .clang-format file
					end
				end

				return {
					lsp_fallback = true,
					async = false,
					timeout_ms = 5000,
				}
			end,
		})

		-- Configure individual formatters
		conform.formatters.biome = {
			command = "biome",
			args = {
				"check",
				"--write",
				"--unsafe",
				"--formatter-enabled=true",
				"--linter-enabled=true",
				"--stdin-file-path",
				"$FILENAME",
			},
			stdin = true,
			cwd = require("conform.util").root_file({ "biome.json", "biome.jsonc" }),
		}

		conform.formatters.prettier = {
			args = { "--stdin-filepath", "$FILENAME" },
			cwd = require("conform.util").root_file({
				".prettierrc",
				".prettierrc.json",
				".prettierrc.yml",
				".prettierrc.yaml",
				".prettierrc.json5",
				".prettierrc.js",
				".prettierrc.cjs",
				".prettierrc.mjs",
				"prettier.config.js",
				"prettier.config.cjs",
				"prettier.config.mjs",
				"package.json",
			}),
		}

		conform.formatters.isort = {
			command = "isort",
			args = { "--profile", "black", "-" },
			stdin = true,
			cwd = require("conform.util").root_file({
				"pyproject.toml",
				".isort.cfg",
				"setup.cfg",
				"tox.ini",
			}),
		}

		conform.formatters.black = {
			command = "black",
			args = { "--line-length", "120", "-" },
			stdin = true,
			cwd = require("conform.util").root_file({
				"pyproject.toml",
				".black",
				"black.toml",
			}),
		}

		conform.formatters.ruff_format = {
			command = "ruff",
			args = { "format", "--stdin-filename", "$FILENAME", "-" },
			stdin = true,
			cwd = require("conform.util").root_file({
				"pyproject.toml",
				"ruff.toml",
				".ruff.toml",
			}),
		}

		conform.formatters.ruff_organize_imports = {
			command = "ruff",
			args = { "check", "--select", "I", "--fix", "--stdin-filename", "$FILENAME", "-" },
			stdin = true,
			cwd = require("conform.util").root_file({
				"pyproject.toml",
				"ruff.toml",
				".ruff.toml",
			}),
		}

		conform.formatters["clang-format"] = {
			command = "clang-format",
			args = {
				"--style=file", -- Use .clang-format file if exists
				"--fallback-style=llvm", -- Fallback to LLVM style
				"--assume-filename",
				"$FILENAME",
			},
			stdin = true,
			cwd = require("conform.util").root_file({
				".clang-format",
				"_clang-format",
			}),
		}

		conform.formatters.cmakelang = {
			command = "cmake-format",
			args = { "-" },
			stdin = true,
		}

		conform.formatters.mix = {
			command = "mix",
			args = { "format", "-" },
			stdin = true,
			cwd = require("conform.util").root_file({ "mix.exs" }),
		}

		-- Manual format keymap
		vim.keymap.set({ "n", "v" }, "<leader>mp", function()
			conform.format({
				lsp_fallback = true,
				async = false,
				timeout_ms = 1000,
			})
		end, { desc = "Format file or range (in visual mode)" })
	end,
}
