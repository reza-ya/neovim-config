return {
    "nvim-tree/nvim-tree.lua",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
        local api = require("nvim-tree.api")
        require("nvim-tree").setup({
            view = { width = 32, side = "left" },
            update_focused_file = { enable = true },
            renderer = {
                group_empty = true,
                icons = {
                    show = { file = true, folder = true, folder_arrow = true, git = true,
                        diagnostics = false, bookmarks = false, modified = false, hidden = false },
                    glyphs = { git = { unstaged = "~", staged = "+", unmerged = "!", renamed = ">",
                        untracked = "?", deleted = "-", ignored = "." } },
                },
            },
            on_attach = function(buf)
                api.map.on_attach.default(buf)
                -- Tree defaults bind Ctrl-k to Info; navigation must win here too.
                require("standalone.navigation").map(buf)
            end,
        })
        vim.keymap.set("n", "<leader>fe", api.tree.toggle, { desc = "Toggle Explorer" })
        vim.keymap.set("n", "<leader>e", api.tree.toggle, { desc = "Toggle Explorer" })
        vim.keymap.set("n", "<leader>fr", function() api.tree.find_file({ open = true, focus = true }) end,
            { desc = "Reveal current file" })
        vim.api.nvim_create_autocmd("VimEnter", {
            group = vim.api.nvim_create_augroup("StandaloneExplorer", { clear = true }),
            callback = function()
                if #vim.api.nvim_list_uis() == 0 or vim.fn.argc() > 1 then return end
                local file = vim.api.nvim_buf_get_name(0)
                if file == "" or vim.fn.isdirectory(file) == 1 or vim.bo.buftype == "" then
                    api.tree.open({ focus = false })
                end
            end,
        })
    end,
}
