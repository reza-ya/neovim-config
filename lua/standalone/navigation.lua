local M = {}

function M.map(buffer)
    for _, direction in ipairs({ "h", "j", "k", "l" }) do
        local opts = { silent = true, desc = "Focus " .. ({ h = "left", j = "down", k = "up", l = "right" })[direction] }
        if buffer then opts.buffer = buffer end
        local command = "<Cmd>wincmd " .. direction .. "<CR>"
        vim.keymap.set("n", "<C-" .. direction .. ">", command, opts)
        if not buffer then
            vim.keymap.set("i", "<C-" .. direction .. ">", "<Esc>" .. command, opts)
            vim.keymap.set("t", "<C-" .. direction .. ">", "<C-\\><C-N>" .. command, opts)
        end
    end
end

function M.setup()
    M.map()
end

return M
