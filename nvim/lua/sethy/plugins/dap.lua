return {
    "mfussenegger/nvim-dap",
    dependencies = {
        -- UI for DAP
        {
            "rcarriga/nvim-dap-ui",
            opts = {
                icons = { expanded = "▾", collapsed = "▸", current_frame = "★" },
                elements = {
                    { id = "scopes",      size = 0.35 },
                    { id = "stacks",      size = 0.25 },
                    { id = "breakpoints", size = 0.20 },
                    { id = "repl",        size = 0.20 },
                },
                layouts = {
                    {
                        elements = {
                            "scopes",
                            "stacks",
                            "breakpoints",
                        },
                        size = 0.45,
                        position = "left",
                    },
                    {
                        elements = {
                            "repl",
                            "console",
                        },
                        size = 0.30,
                        position = "bottom",
                    },
                },
                controls = {
                    enabled = true,
                    element = "repl",
                },
                floating = {
                    border = "rounded",
                },
                render = {
                    indent = 1,
                },
            },
            dependencies = { "nvim-neotest/nvim-nio" },
        },
        -- Python debugging support
        "mfussenegger/nvim-dap-python",
        -- Installs DAP adapters
        "jay-babu/mason-nvim-dap.nvim",
        "mason-org/mason.nvim",
    },
    config = function()
        local dap = require("dap")
        local dapui = require("dapui")

        -- Setup dapui first
        dapui.setup()

        -- ============================================
        -- PYTHON / DJANGO DEBUGGING
        -- ============================================
        require("dap-python").setup("python3") -- Uses system python or venv

        -- Add Django-specific configurations
        table.insert(dap.configurations.python, {
            type = "python",
            request = "launch",
            name = "Django: Launch Server",
            program = "${workspaceFolder}/manage.py",
            args = { "runserver", "--noreload" },
            django = true,
            console = "integratedTerminal",
        })

        table.insert(dap.configurations.python, {
            type = "python",
            request = "launch",
            name = "Django: Launch Server (Custom Port)",
            program = "${workspaceFolder}/manage.py",
            args = function()
                local port = vim.fn.input("Port: ", "8000")
                return { "runserver", "--noreload", port }
            end,
            django = true,
            console = "integratedTerminal",
        })

        table.insert(dap.configurations.python, {
            type = "python",
            request = "launch",
            name = "Python: Current File",
            program = "${file}",
            console = "integratedTerminal",
        })

        table.insert(dap.configurations.python, {
            type = "python",
            request = "launch",
            name = "Python: Current File with Args",
            program = "${file}",
            args = function()
                return vim.split(vim.fn.input("Args: "), " +", { trimempty = true })
            end,
            console = "integratedTerminal",
        })

        -- ============================================
        -- FRONTEND / VITE DEBUGGING (Chrome)
        -- ============================================
        dap.adapters["pwa-chrome"] = {
            type = "server",
            host = "localhost",
            port = "${port}",
            executable = {
                command = "js-debug-adapter",
                args = { "${port}" },
            },
        }

        -- ============================================
        -- NODE / JEST / VITEST DEBUGGING
        -- ============================================
        dap.adapters["pwa-node"] = {
            type = "server",
            host = "localhost",
            port = "${port}",
            executable = {
                command = "js-debug-adapter",
                args = { "${port}" },
            },
        }

        -- TypeScript configurations
        dap.configurations.typescript = {
            {
                type = "pwa-node",
                request = "launch",
                name = "Node: Launch Current File",
                program = "${file}",
                cwd = "${workspaceFolder}",
                sourceMaps = true,
                protocol = "inspector",
                console = "integratedTerminal",
            },
            {
                type = "pwa-node",
                request = "launch",
                name = "Jest: Current File",
                runtimeExecutable = "node",
                runtimeArgs = {
                    "${workspaceFolder}/node_modules/.bin/jest",
                    "--runInBand",
                    "${file}",
                },
                rootPath = "${workspaceFolder}",
                cwd = "${workspaceFolder}",
                console = "integratedTerminal",
                internalConsoleOptions = "neverOpen",
            },
            {
                type = "pwa-node",
                request = "launch",
                name = "Vitest: Current File",
                runtimeExecutable = "node",
                runtimeArgs = {
                    "${workspaceFolder}/node_modules/.bin/vitest",
                    "run",
                    "${file}",
                },
                rootPath = "${workspaceFolder}",
                cwd = "${workspaceFolder}",
                console = "integratedTerminal",
                internalConsoleOptions = "neverOpen",
            },
        }

        -- JavaScript configurations
        dap.configurations.javascript = {
            {
                type = "pwa-node",
                request = "launch",
                name = "Node: Launch Current File",
                program = "${file}",
                cwd = "${workspaceFolder}",
            },
            {
                type = "pwa-node",
                request = "launch",
                name = "Jest: Current File",
                runtimeExecutable = "node",
                runtimeArgs = {
                    "${workspaceFolder}/node_modules/.bin/jest",
                    "--runInBand",
                    "${file}",
                },
                rootPath = "${workspaceFolder}",
                cwd = "${workspaceFolder}",
                console = "integratedTerminal",
            },
            {
                type = "pwa-node",
                request = "launch",
                name = "Vitest: Current File",
                runtimeExecutable = "node",
                runtimeArgs = {
                    "${workspaceFolder}/node_modules/.bin/vitest",
                    "run",
                    "${file}",
                },
                rootPath = "${workspaceFolder}",
                cwd = "${workspaceFolder}",
                console = "integratedTerminal",
            },
        }

        -- React/TypeScript configurations (for Vite dev server)
        dap.configurations.typescriptreact = {
            {
                type = "pwa-chrome",
                request = "launch",
                name = "Chrome: Launch Vite App",
                url = function()
                    local port = vim.fn.input("Port (default 5173): ", "5173")
                    return "http://localhost:" .. port
                end,
                webRoot = "${workspaceFolder}",
                sourceMaps = true,
                protocol = "inspector",
                skipFiles = { "<node_internals>/**", "node_modules/**" },
            },
            {
                type = "pwa-chrome",
                request = "attach",
                name = "Chrome: Attach to Vite App",
                url = function()
                    local port = vim.fn.input("Port (default 5173): ", "5173")
                    return "http://localhost:" .. port
                end,
                webRoot = "${workspaceFolder}",
                sourceMaps = true,
                protocol = "inspector",
            },
            {
                type = "pwa-node",
                request = "launch",
                name = "Jest: Current Test File",
                runtimeExecutable = "node",
                runtimeArgs = {
                    "${workspaceFolder}/node_modules/.bin/jest",
                    "--runInBand",
                    "${file}",
                },
                rootPath = "${workspaceFolder}",
                cwd = "${workspaceFolder}",
                console = "integratedTerminal",
            },
            {
                type = "pwa-node",
                request = "launch",
                name = "Vitest: Current Test File",
                runtimeExecutable = "node",
                runtimeArgs = {
                    "${workspaceFolder}/node_modules/.bin/vitest",
                    "run",
                    "${file}",
                },
                rootPath = "${workspaceFolder}",
                cwd = "${workspaceFolder}",
                console = "integratedTerminal",
            },
        }

        -- React/JavaScript configurations
        dap.configurations.javascriptreact = {
            {
                type = "pwa-chrome",
                request = "launch",
                name = "Chrome: Launch Vite App",
                url = function()
                    local port = vim.fn.input("Port (default 5173): ", "5173")
                    return "http://localhost:" .. port
                end,
                webRoot = "${workspaceFolder}",
                sourceMaps = true,
                protocol = "inspector",
                skipFiles = { "<node_internals>/**", "node_modules/**" },
            },
            {
                type = "pwa-chrome",
                request = "attach",
                name = "Chrome: Attach to Vite App",
                url = function()
                    local port = vim.fn.input("Port (default 5173): ", "5173")
                    return "http://localhost:" .. port
                end,
                webRoot = "${workspaceFolder}",
                sourceMaps = true,
                protocol = "inspector",
            },
            {
                type = "pwa-node",
                request = "launch",
                name = "Jest: Current Test File",
                runtimeExecutable = "node",
                runtimeArgs = {
                    "${workspaceFolder}/node_modules/.bin/jest",
                    "--runInBand",
                    "${file}",
                },
                rootPath = "${workspaceFolder}",
                cwd = "${workspaceFolder}",
                console = "integratedTerminal",
            },
            {
                type = "pwa-node",
                request = "launch",
                name = "Vitest: Current Test File",
                runtimeExecutable = "node",
                runtimeArgs = {
                    "${workspaceFolder}/node_modules/.bin/vitest",
                    "run",
                    "${file}",
                },
                rootPath = "${workspaceFolder}",
                cwd = "${workspaceFolder}",
                console = "integratedTerminal",
            },
        }

        -- ============================================
        -- C/C++ DEBUGGING (Modern C++23/26 support)
        -- ============================================
        dap.adapters.codelldb = {
            type = "server",
            port = "${port}",
            executable = {
                command = "codelldb",
                args = { "--port", "${port}" },
            },
        }

        dap.configurations.cpp = {
            {
                name = "Launch File",
                type = "codelldb",
                request = "launch",
                program = function()
                    return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/build/", "file")
                end,
                cwd = "${workspaceFolder}",
                stopOnEntry = false,
                args = {},
                runInTerminal = false,
            },
            {
                name = "Launch File with Arguments",
                type = "codelldb",
                request = "launch",
                program = function()
                    return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/build/", "file")
                end,
                args = function()
                    local args_string = vim.fn.input("Arguments: ")
                    return vim.split(args_string, " +", { trimempty = true })
                end,
                cwd = "${workspaceFolder}",
                stopOnEntry = false,
            },
            {
                name = "Attach to Process",
                type = "codelldb",
                request = "attach",
                pid = function()
                    local handle = io.popen("ps aux | grep -v grep | awk '{print $2, $11}'")
                    if handle then
                        local result = handle:read("*a")
                        handle:close()
                        return tonumber(vim.fn.input("PID: ", result))
                    end
                end,
                cwd = "${workspaceFolder}",
            },
            {
                name = "Launch CMake Target",
                type = "codelldb",
                request = "launch",
                program = function()
                    -- Try to find CMake build directory
                    local build_dir = vim.fn.getcwd() .. "/build"
                    if vim.fn.isdirectory(build_dir) == 0 then
                        build_dir = vim.fn.getcwd() .. "/cmake-build-debug"
                    end
                    return vim.fn.input("Path to executable: ", build_dir .. "/", "file")
                end,
                cwd = "${workspaceFolder}",
                stopOnEntry = false,
                args = {},
            },
        }

        dap.configurations.c = dap.configurations.cpp
        dap.configurations.rust = dap.configurations.cpp -- Also works for Rust

        -- Keep C# if you need it
        dap.adapters.coreclr = {
            type = "executable",
            command = "netcoredbg",
            args = { "--interpreter=vscode" },
        }

        dap.configurations.cs = {
            {
                type = "coreclr",
                name = "launch - netcoredbg",
                request = "launch",
                program = function()
                    return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
                end,
            },
        }

        -- Setup DAP UI hooks
        dap.listeners.after.event_initialized["dapui_config"] = function()
            dapui.open()
        end
        dap.listeners.before.event_terminated["dapui_config"] = function()
            dapui.close()
        end
        dap.listeners.before.event_exited["dapui_config"] = function()
            dapui.close()
        end

        -- Keymaps for DAP
        vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "DAP: Toggle Breakpoint" })
        vim.keymap.set("n", "<leader>dB", function()
            dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
        end, { desc = "DAP: Conditional Breakpoint" })
        vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "DAP: Continue" })
        vim.keymap.set("n", "<leader>dC", dap.run_to_cursor, { desc = "DAP: Run to Cursor" })
        vim.keymap.set("n", "<leader>do", dap.step_over, { desc = "DAP: Step Over" })
        vim.keymap.set("n", "<leader>di", dap.step_into, { desc = "DAP: Step Into" })
        vim.keymap.set("n", "<leader>du", dap.step_out, { desc = "DAP: Step Out" })
        vim.keymap.set("n", "<leader>dr", dap.repl.open, { desc = "DAP: Open REPL" })
        vim.keymap.set("n", "<leader>dl", dap.run_last, { desc = "DAP: Run Last" })
        vim.keymap.set("n", "<leader>dt", dap.terminate, { desc = "DAP: Terminate" })
        vim.keymap.set("n", "<leader>dui", dapui.toggle, { desc = "DAP: Toggle UI" })

        -- Hover to see variable values
        vim.keymap.set("n", "<leader>dh", function()
            require("dap.ui.widgets").hover()
        end, { desc = "DAP: Hover Variables" })
    end,
}
