return {
  'patrickpichler/hovercraft.nvim',
  event = "VeryLazy",
  dependencies = {
    { 'nvim-lua/plenary.nvim' },
  },
  opts = function()
    -- Compatibility shim for Neovim 0.13+ where vim.lsp.util._get_line_byte_from_position was removed
    if not vim.lsp.util._get_line_byte_from_position and vim.pos and vim.pos.lsp then
      vim.lsp.util._get_line_byte_from_position = function(bufnr, position, offset_encoding)
        return vim.pos.lsp(bufnr, position, offset_encoding or 'utf-16').col
      end
    end

    return {
      providers = {
        providers = {
          {
            'LSP',
            require('hovercraft.provider.lsp.hover').new(),
          },
        }
      },
      window = {
        border = 'single',
      },
      keys = {
        { '<C-u>',   function() require('hovercraft').scroll({ delta = -4 }) end },
        { '<C-d>',   function() require('hovercraft').scroll({ delta = 4 }) end },
        { '<TAB>',   function() require('hovercraft').hover_next() end },
        { '<S-TAB>', function() require('hovercraft').hover_next({ step = -1 }) end },
      }
    }
  end,
  keys = {
    { "K", function()
      local hovercraft = require("hovercraft")
      if hovercraft.is_visible() then
        hovercraft.enter_popup()
      else
        hovercraft.hover()
      end
    end },
  },
}