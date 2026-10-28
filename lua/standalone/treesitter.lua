local M = {}
M.languages = {
    "c", "cpp", "c_sharp", "go", "gomod", "gosum", "gowork",
    "javascript", "typescript", "tsx", "html", "css", "json", "yaml",
    "markdown", "markdown_inline", "lua", "luadoc", "vim", "vimdoc", "regex",
}

function M.install()
    if vim.fn.executable("tree-sitter") == 1 then
        return require("nvim-treesitter").install(M.languages)
    end
end

function M.setup()
    require("nvim-treesitter").setup({})
    local group = vim.api.nvim_create_augroup("StandaloneTreesitter", { clear = true })
    vim.api.nvim_create_autocmd({ "FileType", "BufEnter" }, {
        group = group,
        callback = function(event)
            if vim.bo[event.buf].buftype ~= "" then return end
            -- Files without an installed parser keep ordinary syntax highlighting.
            if pcall(vim.treesitter.start, event.buf) then
                vim.opt_local.foldmethod = "expr"
                vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
                vim.opt_local.foldenable = false
            end
        end,
    })
    vim.api.nvim_create_autocmd("User", {
        group = group, pattern = "MasonToolsUpdateCompleted", callback = function() M.install() end,
    })
    M.install()
end

return M
