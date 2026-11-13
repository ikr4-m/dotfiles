return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    current_line_blame = true,
    current_line_blame_opts = {
      delay = 300,
    },
    on_attach = function(bufnr)
      local gs = require("gitsigns")

      local function map(mode, l, r, opts)
        opts = opts or {}
        opts.buffer = bufnr
        vim.keymap.set(mode, l, r, opts)
      end

      -- Navigation
      map("n", "]c", function()
        if vim.wo.diff then
          vim.cmd.normal({ "]c", bang = true })
        else
          gs.nav_hunk("next")
        end
      end, { desc = "Next git hunk" })

      map("n", "[c", function()
        if vim.wo.diff then
          vim.cmd.normal({ "[c", bang = true })
        else
          gs.nav_hunk("prev")
        end
      end, { desc = "Prev git hunk" })

      -- Actions with prefix <leader>G
      map("n", "<leader>Gp", gs.preview_hunk, { desc = "Git preview hunk" })
      map("n", "<leader>Gb", function() gs.blame_line({ full = true }) end, { desc = "Git blame line popup" })
      map("n", "<leader>Gt", gs.toggle_current_line_blame, { desc = "Git toggle inline blame" })
      map("n", "<leader>Gd", gs.diffthis, { desc = "Git diff split (index)" })
      map("n", "<leader>GD", function() gs.diffthis("~") end, { desc = "Git diff split (last commit)" })
      map("n", "<leader>Gs", gs.stage_hunk, { desc = "Git stage hunk" })
      map("n", "<leader>Gr", gs.reset_hunk, { desc = "Git reset hunk" })
      map("v", "<leader>Gs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, { desc = "Git stage selected hunk" })
      map("v", "<leader>Gr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, { desc = "Git reset selected hunk" })
      map("n", "<leader>GS", gs.stage_buffer, { desc = "Git stage buffer" })
      map("n", "<leader>Gu", gs.undo_stage_hunk, { desc = "Git undo stage hunk" })
      map("n", "<leader>GR", gs.reset_buffer, { desc = "Git reset buffer" })

      -- Text object
      map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", { desc = "Select git hunk" })
    end,
  },
}
