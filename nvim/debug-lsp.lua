-- Debug LSP attachment
-- Run this with :source ~/.config/nvim/debug-lsp.lua

print("=== LSP Debug Info ===")
print("Filetype: " .. vim.bo.filetype)
print("Buffer: " .. vim.api.nvim_get_current_buf())
print("File: " .. vim.fn.expand("%:p"))

-- Get attached clients
local clients = vim.lsp.get_clients({ bufnr = 0 })
print("\nAttached LSP clients: " .. #clients)
for _, client in ipairs(clients) do
    print("  - " .. client.name .. " (id: " .. client.id .. ")")
end

-- Check if clangd is enabled
print("\nChecking clangd configuration...")
local configs = require("vim.lsp._configs")
if configs.clangd then
    print("  clangd config exists: YES")
else
    print("  clangd config exists: NO")
end

-- Try to manually start clangd
print("\nAttempting to start clangd...")
vim.cmd("LspStart clangd")

vim.defer_fn(function()
    local new_clients = vim.lsp.get_clients({ bufnr = 0 })
    print("\nAfter LspStart, attached clients: " .. #new_clients)
    for _, client in ipairs(new_clients) do
        print("  - " .. client.name)
    end
end, 2000)
