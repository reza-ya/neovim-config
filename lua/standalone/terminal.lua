local M = { tasks = {} }

local function valid(buf)
    return buf and vim.api.nvim_buf_is_valid(buf)
end

local function running(buf)
    if not valid(buf) then return false end
    local job = vim.b[buf].terminal_job_id
    return job and vim.fn.jobwait({ job }, 0)[1] == -1
end

local function show(buf)
    local win = vim.fn.bufwinid(buf)
    if win ~= -1 then
        vim.api.nvim_set_current_win(win)
    else
        -- Keep one bottom pane when switching between a task and the shell.
        for _, candidate in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
            if vim.bo[vim.api.nvim_win_get_buf(candidate)].buftype == "terminal" then
                win = candidate
                break
            end
        end
        if win == -1 then vim.cmd("botright 12split") else vim.api.nvim_set_current_win(win) end
        vim.api.nvim_win_set_buf(0, buf)
    end
    if running(buf) then vim.cmd.startinsert() end
end

function M.shell()
    if running(M.shell_buffer) then
        M.current = M.shell_buffer
        show(M.current)
        return
    end
    local buf = vim.api.nvim_create_buf(false, true)
    show(buf)
    -- A string is evaluated through shellcmdflag; launch the interactive shell directly.
    local job = vim.fn.jobstart({ vim.o.shell, "-NoLogo", "-NoProfile" }, { term = true })
    if job <= 0 then
        vim.notify("Could not start " .. vim.o.shell, vim.log.levels.ERROR)
        return
    end
    M.shell_buffer, M.current = buf, buf
    vim.cmd.startinsert()
end

function M.toggle()
    if not valid(M.current) then return M.shell() end
    local win = vim.fn.bufwinid(M.current)
    if win ~= -1 and #vim.api.nvim_tabpage_list_wins(0) > 1 then
        vim.api.nvim_win_close(win, false)
    else
        show(M.current)
    end
end

function M.run(argv, cwd)
    local key = cwd .. "\n" .. table.concat(argv, "\n")
    if running(M.tasks[key]) then
        M.current = M.tasks[key]
        show(M.current)
        vim.notify("This task is already running. Use Ctrl-C in its terminal to stop it.")
        return
    end
    local command = argv
    if vim.fn.has("win32") == 1 then
        -- Quote every argument as data, including .cmd package-manager shims.
        local quoted = {}
        for _, arg in ipairs(argv) do
            table.insert(quoted, "'" .. arg:gsub("'", "''") .. "'")
        end
        command = { "powershell.exe", "-NoLogo", "-NoProfile", "-Command",
            "& " .. table.concat(quoted, " ") .. "; exit $LASTEXITCODE" }
    end
    local buf = vim.api.nvim_create_buf(false, true)
    local win = valid(M.current) and vim.fn.bufwinid(M.current) or -1
    if win ~= -1 then
        vim.api.nvim_set_current_win(win)
        vim.api.nvim_win_set_buf(win, buf)
    else
        show(buf)
    end
    local job = vim.fn.jobstart(command, {
        term = true,
        cwd = cwd,
        on_exit = function(_, code)
            vim.schedule(function()
                if valid(buf) then vim.b[buf].task_exit_code = code end
            end)
        end,
    })
    if job <= 0 then
        vim.notify("Could not start task: " .. table.concat(argv, " "), vim.log.levels.ERROR)
        return
    end
    M.tasks[key], M.current = buf, buf
    vim.cmd.startinsert()
end

function M.setup()
    local group = vim.api.nvim_create_augroup("StandaloneTerminal", { clear = true })
    vim.api.nvim_create_autocmd("TermOpen", {
        group = group,
        callback = function()
            vim.opt_local.number = false
            vim.opt_local.relativenumber = false
            vim.opt_local.signcolumn = "no"
            vim.opt_local.bufhidden = "hide"
        end,
    })
    vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
        group = group,
        callback = function(event)
            if vim.bo[event.buf].buftype ~= "terminal" then return end
            vim.opt_local.number = false
            vim.opt_local.relativenumber = false
            vim.opt_local.signcolumn = "no"
            vim.schedule(function()
                if vim.api.nvim_get_current_buf() == event.buf and running(event.buf) then
                    vim.cmd.startinsert()
                end
            end)
        end,
    })
    vim.keymap.set("n", "<leader>tt", M.toggle, { desc = "Toggle bottom terminal" })
    vim.keymap.set("n", "<leader>tn", M.shell, { desc = "Open shell terminal" })
    vim.keymap.set("t", "<leader>tt", "<C-\\><C-N><Cmd>lua require('standalone.terminal').toggle()<CR>",
        { desc = "Toggle bottom terminal" })
    vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-N>", { desc = "Leave terminal input" })
end

return M
