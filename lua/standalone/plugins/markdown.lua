return {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {
        heading = { icons = { "# ", "## ", "### ", "#### ", "##### ", "###### " }, sign = false },
        code = { language_icon = false },
        bullet = { icons = { "-", "*", "+" } },
        checkbox = {
            unchecked = { icon = "[ ] " }, checked = { icon = "[x] " },
            custom = { todo = { raw = "[-]", rendered = "[-] " } },
        },
        sign = { enabled = false },
        link = { enabled = false },
        quote = { enabled = false },
        latex = { enabled = false },
    },
    keys = {
        { "<leader>mp", "<cmd>RenderMarkdown toggle<CR>", desc = "Toggle Markdown rendering" },
    },
}
