---@module 'lazy'

---@type LazySpec[]
return {
  {
    "folke/snacks.nvim",
    -- stylua: ignore
    keys = {
      { "<leader>n", function() Snacks.notifier.show_history() end, desc = "Notification History" },
    },
    opts = {
      styles = {
        lazygit = {
          keys = {
            term_normal = false,
            lazygit_esc = { "<Esc>", "<Esc>", mode = "t", expr = true, desc = "Esc to lazygit" },
          },
        },
      },
      scroll = {
        animate = {
          duration = { step = 15, total = 50 },
        },
      },
      scope = {
        keys = {
          jump = { ["[i"] = false, ["]i"] = false },
        },
      },
      picker = {
        sources = {
          git_log_line = {
            actions = {
              yank_commit = { action = "yank", field = "commit" },
            },
            win = {
              input = { keys = { ["<c-y>"] = { "yank_commit", mode = { "n", "i" } } } },
              list = { keys = { ["y"] = "yank_commit" } },
            },
          },
        },
      },
    },
  },
}
