return {
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    keys = {
        { "<leader>f", function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
            mode = { "n", "x" }, desc = "Format buffer/selection" },
        { "<leader>cf", function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
            mode = { "n", "x" }, desc = "Format buffer/selection" },
    },
    opts = {
        -- Deliberately no format_on_save. Prettier resolves project-local tools/config first.
        formatters_by_ft = {
            javascript = { "prettier" }, javascriptreact = { "prettier" },
            typescript = { "prettier" }, typescriptreact = { "prettier" },
            html = { "prettier" }, css = { "prettier" }, scss = { "prettier" },
            json = { "prettier" }, jsonc = { "prettier" }, yaml = { "prettier" },
            markdown = { "prettier" }, ["markdown.mdx"] = { "prettier" },
            lua = { "stylua" },
            go = { "goimports", "gofmt" },
            -- C# and C/C++ use their language server's formatter.
        },
        default_format_opts = { lsp_format = "fallback" },
    },
}
