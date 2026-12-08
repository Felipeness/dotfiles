-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

local map = vim.keymap.set

-- ── Better escape ─────────────────────────────────────────────────────
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })
map("i", "jj", "<Esc>", { desc = "Exit insert mode" })

-- ── Save & Quit shortcuts ─────────────────────────────────────────────
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save file" })
map("n", "<leader>W", "<cmd>wa<cr>", { desc = "Save all files" })
map("n", "<leader>Q", "<cmd>qa<cr>", { desc = "Quit all" })

-- ── Better movement ──────────────────────────────────────────────────
map("n", "J", "mzJ`z", { desc = "Join lines (keep cursor)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
map("n", "n", "nzzzv", { desc = "Next search (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev search (centered)" })

-- ── Better paste ──────────────────────────────────────────────────────
map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Yank line to clipboard" })
map({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without yanking" })

-- ── Move lines (visual) ──────────────────────────────────────────────
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- ── Quick search & replace word under cursor ─────────────────────────
map("n", "<leader>rw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })

-- ── Quickfix navigation ──────────────────────────────────────────────
map("n", "<leader>j", "<cmd>cnext<CR>zz", { desc = "Next quickfix" })
map("n", "<leader>k", "<cmd>cprev<CR>zz", { desc = "Prev quickfix" })

-- ── Split resize with arrows ─────────────────────────────────────────
-- No macOS Ctrl+setas sao do Mission Control e da troca de mesa e nunca chegam
-- no nvim; la o resize vai no Option (o Ghostty trata Option como Alt).
local resize_mod = vim.fn.has("mac") == 1 and "A" or "C"
map("n", "<" .. resize_mod .. "-Up>", "<cmd>resize +2<cr>", { desc = "Increase height" })
map("n", "<" .. resize_mod .. "-Down>", "<cmd>resize -2<cr>", { desc = "Decrease height" })
map("n", "<" .. resize_mod .. "-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease width" })
map("n", "<" .. resize_mod .. "-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase width" })

-- ── Terminal ──────────────────────────────────────────────────────────
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
