---@module 'lazy'

---@type LazySpec[]
return {
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-telescope/telescope-fzf-native.nvim",
      build = "make",
      config = function()
        require("telescope").load_extension("fzf")
      end,
    },
    keys = {
      {
        "<leader>fP",
        function()
          require("telescope.builtin").find_files({ cwd = require("lazy.core.config").options.root })
        end,
        desc = "Find Plugin File",
      },
      {
        "<leader>fl",
        function()
          local files = {} ---@type table<string, string>
          for _, plugin in pairs(require("lazy.core.config").plugins) do
            repeat
              if plugin._.module then
                local info = vim.loader.find(plugin._.module)[1]
                if info then
                  files[info.modpath] = info.modpath
                end
              end
              plugin = plugin._.super
            until not plugin
          end
          require("telescope.builtin").live_grep({
            default_text = "/",
            search_dirs = vim.tbl_values(files),
          })
        end,
        desc = "Find Lazy Plugin Spec",
      },
    },
    opts = function(_, opts)
      local actions = require("telescope.actions")

      -- Open the selected file with the system's default program
      local function system_open(prompt_bufnr)
        local entry = require("telescope.actions.state").get_selected_entry()
        local path = entry and (entry.path or entry.filename)
        if not path or not vim.uv.fs_stat(path) then
          return
        end
        actions.close(prompt_bufnr)
        local _, err = vim.ui.open(path)
        if err then
          vim.notify(err, vim.log.levels.ERROR)
        end
      end

      -- Restore defaults
      opts.defaults.mappings.i["<C-f>"] = actions.preview_scrolling_left
      opts.defaults.mappings.i["<C-b>"] = nil

      -- Not <C-o>: octo.nvim's pickers use it to checkout PRs and rerun workflows
      opts.defaults.mappings.i["<M-o>"] = system_open
      opts.defaults.mappings.n["gx"] = system_open
    end,
  },

  {
    "debugloop/telescope-undo.nvim",
    dependencies = {
      "nvim-telescope/telescope.nvim",
    },
    keys = {
      { "<leader>su", "<Cmd>Telescope undo<CR>", desc = "Undotree" },
    },
    config = function(_, _)
      require("telescope").load_extension("undo")
    end,
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = {
          -- stylua: ignore
          keys = {
            -- LazyVim sets `reuse_win` to `true`. When `reuse_win` is `true`, if you
            -- open a buffer in multiple windows and goto a definition/etc in the
            -- second window, it will use the first window, which is bad.
            -- stylua: ignore
            { "gd", function() require("telescope.builtin").lsp_definitions({ reuse_win = false }) end, desc = "Goto Definition", has = "definition" },
            { "gI", function() require("telescope.builtin").lsp_implementations({ reuse_win = false }) end, desc = "Goto Implementation" },
            { "gy", function() require("telescope.builtin").lsp_type_definitions({ reuse_win = false }) end, desc = "Goto T[y]pe Definition" },
          },
        },
      },
    },
  },
}
