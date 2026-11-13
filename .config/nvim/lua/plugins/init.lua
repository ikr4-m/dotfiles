return {
  --------------------------
  -- Customization
  --------------------------
  --"vyfor/cord.nvim",
  require("plugins.customization.lualine"),
  require("plugins.customization.nord_theme"),
  require("plugins.customization.bufferline"),
  require("plugins.customization.treesitter_manager"),
  require("plugins.customization.dropbar"),
  --require("plugins.customization.brainrot"), -- Enable for fun

  --------------------------
  -- QOL (Quality of Life)
  --------------------------
  "folke/which-key.nvim",
  require("plugins.qol.gitsigns"),
  require("plugins.qol.mini_diff"),
  require("plugins.qol.fzf"),
  require("plugins.qol.snacks"),
  require("plugins.qol.hop"),
  require("plugins.qol.grug_far"),
  require("plugins.qol.gitlinker"),

  --------------------------
  -- LSP (Language Server Protocol)
  --------------------------
  "Snyssfx/goerr-nvim",
  require("plugins.lsp.nvim_dap"),
  require("plugins.lsp.nvim_lspconfig"),
  require("plugins.lsp.hovercraft"),
  require("plugins.lsp.hovercraft"),
  require("plugins.lsp.mason"),
  require("plugins.lsp.nvim_cmp"),
  require("plugins.lsp.trouble"),
}
