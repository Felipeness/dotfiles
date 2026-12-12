-- Treino de movimento (guia-neovim/treino-mac.md). Tudo em <leader>T:
--   <leader>Th  liga/desliga o hardtime (bloqueia hjkl repetido e setas, sugere o movimento certo)
--   Esc Esc Esc botão de segurança: desliga o hardtime na hora
--   <leader>Tp  liga/desliga o precognition (mostra onde w, b, e, $ levam o cursor)
--   <leader>Tg  abre o vim-be-good (joguinho de movimento)
return {
  {
    "m4xshen/hardtime.nvim",
    lazy = false,
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      disable_mouse = false, -- trackpad continua rolando a tela
    },
    keys = {
      { "<leader>Th", "<cmd>Hardtime toggle<cr>", desc = "Hardtime (toggle)" },
      {
        "<Esc><Esc><Esc>",
        function()
          vim.cmd("Hardtime disable")
          vim.notify("hardtime desligado (<leader>Th religa)")
        end,
        desc = "Hardtime: botão de segurança",
      },
    },
  },
  {
    "tris203/precognition.nvim",
    event = "VeryLazy",
    opts = { startVisible = false },
    keys = {
      {
        "<leader>Tp",
        function()
          local visible = require("precognition").toggle()
          vim.notify("precognition " .. (visible and "ligado" or "desligado"))
        end,
        desc = "Precognition (toggle)",
      },
    },
  },
  {
    "ThePrimeagen/vim-be-good",
    cmd = "VimBeGood",
    keys = {
      { "<leader>Tg", "<cmd>VimBeGood<cr>", desc = "Vim Be Good" },
    },
  },
  {
    "folke/which-key.nvim",
    opts = { spec = { { "<leader>T", group = "treino" } } },
  },
}
