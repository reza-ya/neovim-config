return {
    {
        "Mofiqul/vscode.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            require("vscode").setup({ style = "dark", italic_comments = true })
            vim.cmd.colorscheme("vscode")
        end,
    },
    {
        "nvim-lualine/lualine.nvim",
        opts = {
            options = {
                theme = "vscode",
                icons_enabled = false,
                component_separators = "|",
                section_separators = "",
                globalstatus = true,
            },
            sections = {
                lualine_a = { "mode" },
                lualine_b = { "branch", { "diff", symbols = { added = "+", modified = "~", removed = "-" } } },
                lualine_c = {
                    { "filename", path = 1 },
                    { "diagnostics", symbols = { error = "E:", warn = "W:", info = "I:", hint = "H:" } },
                },
                lualine_x = { "encoding", { "fileformat", symbols = { unix = "LF", dos = "CRLF", mac = "CR" } }, "filetype" },
                lualine_y = { "progress" },
                lualine_z = { "location" },
            },
            extensions = { "nvim-tree" },
        },
    },
    {
        "akinsho/bufferline.nvim",
        version = "*",
        lazy = false,
        opts = {
            options = {
                diagnostics = "nvim_lsp",
                show_buffer_icons = false,
                show_close_icon = false,
                buffer_close_icon = "x",
                close_command = function(buf) require("standalone.buffers").close(buf) end,
                right_mouse_command = function(buf) require("standalone.buffers").close(buf) end,
                modified_icon = "*",
                left_trunc_marker = "<",
                right_trunc_marker = ">",
                separator_style = { "|", "|" },
                indicator = { style = "none" },
                offsets = { { filetype = "NvimTree", text = "EXPLORER", text_align = "left", separator = true } },
                custom_filter = function(buf) return vim.bo[buf].buftype ~= "terminal" end,
            },
        },
        keys = {
            { "<S-l>", "<cmd>BufferLineCycleNext<CR>", desc = "Next file tab" },
            { "<S-h>", "<cmd>BufferLineCyclePrev<CR>", desc = "Previous file tab" },
        },
    },
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            signs = {
                add = { text = "+" }, change = { text = "~" }, delete = { text = "_" },
                topdelete = { text = "-" }, changedelete = { text = "~" }, untracked = { text = "+" },
            },
        },
    },
}
