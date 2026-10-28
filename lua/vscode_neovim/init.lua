local M = {}

function M.setup()
    local function action(name)
        return function() require("vscode").action(name) end
    end
    local map = vim.keymap.set
    map("n", "<S-h>", action("workbench.action.previousEditor"), { desc = "Previous file tab" })
    map("n", "<S-l>", action("workbench.action.nextEditor"), { desc = "Next file tab" })
    map("n", "<leader>bd", action("workbench.action.closeActiveEditor"), { desc = "Close file" })
    for key, direction in pairs({ h = "Left", l = "Right", j = "Down", k = "Up" }) do
        map({ "n", "i" }, "<C-" .. key .. ">", action("workbench.action.navigate" .. direction),
            { desc = "Focus " .. direction:lower() })
    end
    map("n", "<leader>w", action("workbench.action.files.save"), { desc = "Save file" })
    map("n", "<leader>q", action("workbench.action.closeActiveEditor"), { desc = "Close editor" })
    map("n", "<leader>f", action("workbench.action.quickOpen"), { desc = "Quick Open" })
    map("n", "<leader>ff", action("workbench.action.quickOpen"), { desc = "Find files" })
    map("n", "<leader>fw", action("workbench.action.findInFiles"), { desc = "Search text" })
    map("n", "<leader>fg", action("workbench.action.findInFiles"), { desc = "Search text" })
    map("n", "<leader>fp", action("workbench.action.showCommands"), { desc = "Command palette" })
    map("n", "<leader>tt", action("workbench.action.terminal.toggleTerminal"), { desc = "Toggle terminal" })
    map("n", "<leader>fe", action("workbench.view.explorer"), { desc = "Focus Explorer" })
    map("n", "<leader>e", action("workbench.action.toggleSidebarVisibility"), { desc = "Toggle sidebar" })
    map("n", "<leader>cf", action("editor.action.formatDocument"), { desc = "Format document" })
end

return M
