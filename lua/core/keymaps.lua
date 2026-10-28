local map = vim.keymap.set

map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit window" })
map("i", "jk", "<Esc>", { desc = "Leave Insert mode" })

-- Preserve the clipboard when deleting/changing text or replacing a selection.
for _, key in ipairs({ "d", "D", "c", "C", "s", "S" }) do
    map("n", key, '"_' .. key, { desc = "Edit without yanking" })
end
map("x", "d", '"_d', { desc = "Delete selection without yanking" })
map("x", "p", '"_dP', { desc = "Paste without replacing clipboard" })


