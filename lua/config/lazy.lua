local M = {}

function M.setup()
    local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
    if not vim.uv.fs_stat(lazypath) then
        local output = vim.fn.system({
            "git", "clone", "--filter=blob:none", "--branch=stable",
            "https://github.com/folke/lazy.nvim.git", lazypath,
        })
        if vim.v.shell_error ~= 0 then
            error("Could not install lazy.nvim:\n" .. output)
        end
    end
    vim.opt.rtp:prepend(lazypath)

    require("lazy").setup({
        spec = { { import = "core.plugins" }, { import = "standalone.plugins" } },
        -- Retain disabled plugins in the manifest so Lazy clean/sync in VS Code
        -- cannot remove the standalone installation. Their code is never loaded.
        defaults = {
            cond = function(plugin)
                return not vim.g.vscode or vim.tbl_contains({ "lazy.nvim", "nvim-autopairs", "nvim-surround" }, plugin.name)
            end,
        },
        lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json",
        change_detection = { notify = false },
        checker = { enabled = false },
        ui = { border = "rounded" },
        headless = { process = false, task = false, log = true, colors = false },
    })
end

return M
