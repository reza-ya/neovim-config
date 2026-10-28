local M = {}

function M.setup()
    vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })
    vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim" } }, workspace = { checkThirdParty = false } } },
    })
    vim.lsp.config("gopls", {
        settings = { gopls = { analyses = { unusedparams = true }, staticcheck = true } },
    })
    -- Enable only our chosen servers; Roslyn is managed by its dedicated plugin.
    require("mason-lspconfig").setup({
        ensure_installed = {},
        automatic_enable = { "clangd", "lua_ls", "ts_ls", "eslint", "html", "cssls", "jsonls", "gopls" },
    })
    vim.diagnostic.config({
        virtual_text = true, underline = true, update_in_insert = false, severity_sort = true,
        signs = { text = {
            [vim.diagnostic.severity.ERROR] = "E", [vim.diagnostic.severity.WARN] = "W",
            [vim.diagnostic.severity.INFO] = "I", [vim.diagnostic.severity.HINT] = "H",
        } },
        float = { border = "rounded", source = "always" },
    })
    vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("StandaloneLsp", { clear = true }),
        callback = function(event)
            local function map(key, action, desc)
                vim.keymap.set("n", key, action, { buffer = event.buf, silent = true, desc = desc })
            end
            map("gd", vim.lsp.buf.definition, "Go to definition")
            map("gD", vim.lsp.buf.declaration, "Go to declaration")
            map("gr", vim.lsp.buf.references, "References")
            map("gi", vim.lsp.buf.implementation, "Go to implementation")
            map("gt", vim.lsp.buf.type_definition, "Go to type definition")
            map("K", vim.lsp.buf.hover, "Hover")
            map("<leader>ks", vim.lsp.buf.signature_help, "Signature help")
            map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
            map("<leader>ca", vim.lsp.buf.code_action, "Code action")
            map("[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
            map("]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
            map("<leader>de", vim.diagnostic.open_float, "Line diagnostics")
            map("<leader>dl", vim.diagnostic.setloclist, "Diagnostic list")
        end,
    })
end

return M
