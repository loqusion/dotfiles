return {
  "ThePrimeagen/harpoon",
  optional = true,
  -- stylua: ignore
  keys = {
    { "H", mode = { "n" }, function() require("harpoon"):list():prev() end, desc = "Harpoon Prev" },
    { "L", mode = { "n" }, function() require("harpoon"):list():next() end, desc = "Harpoon Next" },
  },
  config = function(_, opts)
    local harpoon = require("harpoon")
    local harpoon_extensions = require("harpoon.extensions")

    -- stylua: ignore
    local ui_keymaps = {
      { "n", "<C-v>", function() harpoon.ui:select_menu_item({ vsplit = true }) end },
      { "n", "<C-x>", function() harpoon.ui:select_menu_item({ split = true }) end },
      { "n", "<C-t>", function() harpoon.ui:select_menu_item({ tabedit = true }) end },
    }
    local extensions = {
      {
        UI_CREATE = function(cx)
          for _, keymap in ipairs(ui_keymaps) do
            local mode, lhs, rhs = unpack(keymap)
            vim.keymap.set(mode, lhs, rhs, { buffer = cx.bufnr })
          end
        end,
      },
      {
        -- Harpoon only updates `_index` in next()/prev(), so adds and direct
        -- selections would desync H/L
        ADD = function(cx)
          cx.list._index = cx.idx
        end,
        SELECT = function(cx)
          cx.list._index = cx.idx
        end,
      },
      harpoon_extensions.builtins.highlight_current_file(),
      harpoon_extensions.builtins.navigate_with_number(),
    }

    harpoon:setup(opts)
    for _, extension in ipairs(extensions) do
      harpoon:extend(extension)
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "harpoon",
      callback = function(args)
        vim.schedule(function()
          if vim.api.nvim_buf_is_valid(args.buf) then
            vim.bo[args.buf].textwidth = 0
          end
        end)
      end,
    })
  end,
}
