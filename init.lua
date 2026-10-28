-- Shared editing conventions, followed by exactly one host configuration.
require("core.options")
require("core.keymaps")

if vim.g.vscode then
    require("vscode_neovim").setup()
else
    require("standalone").setup()
end

require("config.lazy").setup()
