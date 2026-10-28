local M = {}

function M.setup()
    if vim.fn.has("nvim-0.12") == 0 then
        error("This standalone configuration requires Neovim 0.12+. See README.md.")
    end
    vim.opt.number = true
    vim.opt.relativenumber = true
    vim.opt.wrap = false
    vim.opt.cursorline = true
    vim.opt.termguicolors = true
    vim.opt.signcolumn = "yes"
    vim.opt.splitright = true
    vim.opt.splitbelow = true
    vim.opt.laststatus = 3
    vim.opt.showmode = false
    vim.opt.mouse = "a"
    vim.opt.updatetime = 250
    vim.opt.winborder = "rounded"
    vim.opt.ignorecase = true
    vim.opt.smartcase = true
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1

    if vim.fn.has("win32") == 1 then
        -- Windows PowerShell is available independently of an editor's private PATH.
        vim.opt.shell = "powershell.exe"
        vim.opt.shellcmdflag = "-NoLogo -NoProfile -Command"
        vim.opt.shellquote = ""
        vim.opt.shellxquote = ""
        vim.opt.shellpipe = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode"
        vim.opt.shellredir = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode"
    end
    require("standalone.navigation").setup()
    require("standalone.buffers").setup()
    require("standalone.terminal").setup()
    require("standalone.tasks").setup()
end

return M
