-- Run from this config directory:
-- nvim --headless -i NONE -c "lua dofile('scripts/check-config.lua')"
-- nvim --headless -i NONE --cmd "let g:vscode=1" -c "lua dofile('scripts/check-config.lua')"
local function check()
    assert(vim.g.mapleader == " ", "Space leader was lost")
    assert(vim.fn.maparg("jk", "i") == "<Esc>", "jk escape was lost")
    assert(vim.fn.maparg("d", "n") == '"_d', "Clipboard-preserving delete was lost")
    for _, file in ipairs(vim.fn.glob("lua/**/*.lua", false, true)) do
        assert(loadfile(file), "Invalid Lua: " .. file)
    end
    local config = require("lazy.core.config")
    if vim.g.vscode then
        for name, plugin in pairs(config.plugins) do
            if not vim.tbl_contains({ "lazy.nvim", "nvim-surround", "nvim-autopairs" }, name) then
                assert(not plugin._.loaded, "Standalone plugin loaded inside VS Code: " .. name)
            end
        end
        for _, plugin in ipairs(config.to_clean) do
            assert(plugin.name ~= "nvim-tree.lua", "VS Code would clean the standalone Explorer")
            assert(plugin.name ~= "vscode.nvim", "VS Code would clean the standalone theme")
        end
        assert(not package.loaded["standalone.lsp"], "Standalone LSP configured in VS Code")
        assert(not package.loaded["standalone.terminal"], "Standalone terminal configured in VS Code")
        local called
        package.loaded.vscode = { action = function(command) called = command end }
        for key, direction in pairs({ h = "Left", l = "Right", j = "Down", k = "Up" }) do
            for _, mode in ipairs({ "n", "i" }) do
                vim.fn.maparg("<C-" .. key .. ">", mode, false, true).callback()
                assert(called == "workbench.action.navigate" .. direction)
            end
        end
        vim.fn.maparg("<leader>q", "n", false, true).callback()
        assert(called == "workbench.action.closeActiveEditor")
        print("PASS: VS Code isolation, retained standalone plugins, navigation, save/quit conventions")
        return
    end

    assert(vim.g.colors_name == "vscode", "VS Code theme did not load")
    assert(config.plugins["bufferline.nvim"]._.loaded, "File tabs did not load at startup")
    vim.api.nvim_exec_autocmds("InsertEnter", {})
    assert(package.loaded.cmp, "Completion failed to load on InsertEnter")
    assert(package.loaded["nvim-autopairs"], "Autopairs failed to load on InsertEnter")
    assert(vim.fn.exists(":ProjectBuild") == 2 and vim.fn.exists(":ProjectRun") == 2)
    assert(vim.fn.maparg("<leader>q", "n") == "<Cmd>quit<CR>")
    for _, key in ipairs({ "h", "j", "k", "l" }) do
        for _, mode in ipairs({ "n", "i", "t" }) do
            assert(vim.fn.maparg("<C-" .. key .. ">", mode) ~= "", "Missing navigation in " .. mode)
        end
    end

    local tree = require("nvim-tree.api")
    local editor = vim.api.nvim_get_current_win()
    tree.tree.open()
    local treewin = vim.api.nvim_get_current_win()
    assert(treewin ~= editor)
    assert(vim.api.nvim_win_get_position(treewin)[2] < vim.api.nvim_win_get_position(editor)[2])
    local tree_map = vim.fn.maparg("<C-k>", "n", false, true)
    assert(tree_map.desc == "Focus up", "Explorer overrides Ctrl-k")
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-l>", true, false, true), "xt", false)
    assert(vim.api.nvim_get_current_win() == editor, "Ctrl-l did not leave Explorer for editor")

    require("standalone.terminal").shell()
    local termbuf = vim.api.nvim_get_current_buf()
    local termwin = vim.api.nvim_get_current_win()
    assert(vim.bo[termbuf].buftype == "terminal")
    assert(vim.api.nvim_win_get_position(termwin)[1] > vim.api.nvim_win_get_position(editor)[1])
    assert(vim.api.nvim_win_get_width(termwin) == vim.o.columns, "Terminal is not full-width")
    local job = vim.b[termbuf].terminal_job_id
    assert(vim.fn.jobwait({ job }, 0)[1] == -1, "PowerShell failed to start")
    vim.cmd.stopinsert()
    vim.api.nvim_set_current_win(editor)
    require("standalone.terminal").toggle()
    assert(vim.fn.bufwinid(termbuf) == -1, "Toggle did not hide terminal")
    require("standalone.terminal").toggle()
    assert(vim.api.nvim_get_current_buf() == termbuf, "Toggle did not reuse terminal")
    assert(not vim.wo.number and not vim.wo.relativenumber, "Reopened terminal inherited editor line numbers")
    vim.fn.jobstop(job)
    vim.cmd.stopinsert()

    for _, language in ipairs(require("standalone.treesitter").languages) do
        assert(pcall(vim.treesitter.language.add, language), "Parser failed to load: " .. language)
    end
    print("PASS: standalone startup, Explorer focus, full-width reusable terminal, mappings, parser loading")
end

local ok, err = xpcall(check, debug.traceback)
if not ok then
    io.stderr:write(err .. "\n")
    vim.cmd("cquit 1")
else
    vim.cmd("qa!")
end
