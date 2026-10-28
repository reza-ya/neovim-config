local M = {}

function M.close(buf)
    buf = buf or vim.api.nvim_get_current_buf()
    if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then return end
    if vim.bo[buf].modified then
        vim.notify("Save this file before closing it (Space w).", vim.log.levels.WARN)
        return
    end

    local candidates = vim.tbl_filter(function(info)
        return info.bufnr ~= buf and vim.bo[info.bufnr].buftype == ""
    end, vim.fn.getbufinfo({ buflisted = 1 }))
    table.sort(candidates, function(a, b) return a.lastused > b.lastused end)
    local replacement = candidates[1] and candidates[1].bufnr
    -- Retain the editor split even when closing the final file.
    if not replacement then replacement = vim.api.nvim_create_buf(true, false) end
    local focus = vim.api.nvim_get_current_win()
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        vim.api.nvim_win_set_buf(win, replacement)
    end
    vim.api.nvim_buf_delete(buf, { force = false })
    if vim.api.nvim_win_is_valid(focus) then vim.api.nvim_set_current_win(focus) end
end

function M.setup()
    vim.keymap.set("n", "<leader>bd", function() M.close() end,
        { desc = "Close file and keep editor focused" })
end

return M
