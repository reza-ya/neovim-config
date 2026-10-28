return {
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            {
                "mason-org/mason.nvim",
                opts = {
                    registries = { "github:mason-org/mason-registry", "github:Crashdummyy/mason-registry" },
                    ui = { icons = { package_installed = "+", package_pending = ">", package_uninstalled = "-" } },
                },
            },
            "mason-org/mason-lspconfig.nvim",
        },
        config = function() require("standalone.lsp").setup() end,
    },
    {
        "seblyng/roslyn.nvim",
        ft = "cs",
        dependencies = { "neovim/nvim-lspconfig" },
        opts = {},
        config = function(_, opts)
            vim.lsp.config("roslyn", {
                capabilities = require("cmp_nvim_lsp").default_capabilities(),
                settings = {
                    ["csharp|background_analysis"] = { dotnet_analyzer_diagnostics_scope = "openFiles" },
                },
            })
            require("roslyn").setup(opts)
            -- First-run installs may finish after a C# buffer has already opened.
            require("mason-registry"):on("package:install:success", function(package)
                if package.name ~= "roslyn" then return end
                vim.schedule(function()
                    local command = vim.deepcopy(vim.lsp.config.roslyn.cmd)
                    command[1] = require("roslyn.utils").get_roslyn_lsp_path()
                    vim.lsp.config("roslyn", { cmd = command })
                    vim.lsp.enable("roslyn", false)
                    vim.lsp.enable("roslyn")
                end)
            end)
        end,
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        dependencies = { "neovim/nvim-lspconfig" },
        opts = {
            ensure_installed = {
                "clangd", "lua-language-server", "typescript-language-server", "eslint-lsp",
                "html-lsp", "css-lsp", "json-lsp", "roslyn",
                "prettier", "stylua", "tree-sitter-cli",
                { "gopls", condition = function() return vim.fn.executable("go") == 1 end },
                { "goimports", condition = function() return vim.fn.executable("go") == 1 end },
            },
            integrations = { ["mason-lspconfig"] = false, ["mason-null-ls"] = false, ["mason-nvim-dap"] = false },
            auto_update = false,
            run_on_start = true,
            start_delay = 3000,
        },
    },
}
