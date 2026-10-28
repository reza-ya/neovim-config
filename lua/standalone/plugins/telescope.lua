return {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    init = function()
        -- This Telescope release still calls the old name for the same list check.
        -- Keep the equivalent API without Neovim 0.12's per-session warning.
        if not vim.g.vscode and vim.islist then vim.tbl_islist = vim.islist end
    end,
    keys = {
        { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
        { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Search text" },
        { "<leader>fw", "<cmd>Telescope live_grep<CR>", desc = "Search text" },
        { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Buffers" },
        { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Help" },
        { "<leader>fp", "<cmd>Telescope commands<CR>", desc = "Command palette" },
        { "<leader>fk", "<cmd>Telescope keymaps<CR>", desc = "Find shortcuts" },
    },
    opts = {
        defaults = {
            -- Telescope's legacy Treesitter preview API is incompatible with main.
            preview = { treesitter = false },
            -- Pickers retain their own selection controls; pane navigation is for the workspace.
            mappings = { i = { ["<C-j>"] = "move_selection_next", ["<C-k>"] = "move_selection_previous" } },
            file_ignore_patterns = { "node_modules/", "%.git/", "bin/", "obj/" },
        },
    },
}
