---@module 'lazy'

local Utils = require("utils")

---@type LazySpec[]
return {
  -- run tests
  {
    "nvim-neotest/neotest",
    dependencies = {
      {
        "antoinemadec/FixCursorHold.nvim", -- https://github.com/antoinemadec/FixCursorHold.nvim/issues/13
        init = function()
          vim.g.cursorhold_updatetime = 50
        end,
      },
      { "nvim-neotest/neotest-vim-test", dependencies = "vim-test/vim-test" },
    },
    -- stylua: ignore
    keys = {
      { "<leader>tA", function() require("neotest").run.run({ suite = true }) end, desc = "Run Suite" },
      { "<leader>tl", function() require("neotest").run.run_last() end, desc = "Run last test" },
      { "<leader>to", function() require("neotest").output.open({ enter = true, auto_close = true, short = true }) end, desc = "Show Output" }, ---@diagnostic disable-line: missing-fields
      -- { "<leader>tD", function() require("neotest").run.run_last({ strategy = "dap" }) end, desc = "Debug last test" },
      -- { "<leader>ta", function() require("neotest").run.attach() end, desc = "Attach to running test" },
      -- { "<leader>tm", function() require("neotest").summary.run_marked() end, desc = "Summary for marked tests" },
      { "[T", function() require("neotest").jump.prev({ status = "failed" }) end, desc = "Previous failed test" },
      { "]T", function() require("neotest").jump.next({ status = "failed" }) end, desc = "Next failed test" },
    },
    opts = {
      adapters = {
        ["neotest-vim-test"] = {
          ignore_filetypes = {
            "javascript",
            "python",
            "typescript",
            "typescriptreact",
          },
        },
      },
      quickfix = { open = false },
    },
  },

  -- task runner and job management
  {
    "stevearc/overseer.nvim",
    cmd = {
      "OverseerOpen",
      "OverseerClose",
      "OverseerToggle",
      "OverseerRun",
      "OverseerShell",
      "OverseerTaskAction",
    },
    init = function()
      -- Asynchronous :make, like vim-dispatch's :Make (overseer doc/recipes.md)
      vim.api.nvim_create_user_command("Make", function(params)
        -- Insert args at the '$*' in the makeprg
        local cmd, num_subs = vim.o.makeprg:gsub("%$%*", params.args)
        if num_subs == 0 then
          cmd = cmd .. " " .. params.args
        end
        local task = require("overseer").new_task({
          cmd = vim.fn.expandcmd(cmd),
          components = {
            {
              "on_output_quickfix",
              open_on_match = not params.bang,
              items_only = true,
              close = true,
              open_height = 8,
              errorformat = vim.o.errorformat,
            },
            "default",
          },
        })
        -- Jump to the first error like :make (bang skips it, like :make!)
        task:subscribe("on_complete", function()
          local qf = vim.fn.getqflist({ context = 0, size = 0 })
          -- Only jump if the qf list is still ours (async: something else may have replaced it)
          if not params.bang and qf.context == task.id and qf.size > 0 then
            vim.cmd("cfirst")
          end
          return true -- unsubscribe
        end)
        task:start()
      end, {
        desc = "Run your makeprg as an Overseer task",
        nargs = "*",
        bang = true,
      })
    end,
    keys = {
      { "<leader>ru", "<cmd>OverseerToggle<cr>", desc = "Task list" },
      { "<leader>rr", "<cmd>OverseerRun<cr>", desc = "Run task" },
      { "<leader>rc", ":OverseerShell ", desc = "Run task (command)" },
      {
        "<leader>ra",
        function()
          local overseer = require("overseer")
          local tasks = overseer.list_tasks({ sort = require("overseer.task_list").sort_newest_first })
          if vim.tbl_isempty(tasks) then
            vim.notify("No tasks found", vim.log.levels.WARN)
          else
            overseer.run_action(tasks[1])
          end
        end,
        desc = "Action (recent task)",
      },
      { "<leader>rA", "<cmd>OverseerTaskAction<cr>", desc = "Action" },
      { "<leader>ri", "<cmd>checkhealth overseer<cr>", desc = "Overseer info" },
      { "<leader>rm", "<cmd>Make<cr>", desc = "Run make" },
    },
    ---@type overseer.Config
    opts = {
      component_aliases = {
        default = {
          "on_exit_set_status",
          "on_complete_notify",
          -- Dispose successful tasks without requiring them to be viewed first
          { "on_complete_dispose", require_view = { "FAILURE" }, timeout = 30 },
        },
      },
      disable_template_modules = {
        "overseer.template.loqusion.cpp_build",
      },
      task_list = {
        keymaps = {
          ["<C-j>"] = false,
          ["<C-k>"] = false,
        },
      },
      form = {
        win_opts = {
          winblend = 0,
        },
      },
      task_win = {
        win_opts = {
          winblend = 0,
        },
      },
    },
  },
  {
    "nvim-neotest/neotest",
    dependencies = { "stevearc/overseer.nvim" },
    opts = function(_, opts)
      return vim.tbl_deep_extend("force", opts, {
        consumers = { overseer = require("neotest.consumers.overseer") },
      })
    end,
  },

  -- rest client
  {
    "rest-nvim/rest.nvim",
    enabled = false,
    ft = "http",
    config = function(_, opts)
      require("rest_nvim").setup(opts)
      vim.api.nvim_create_autocmd("FileType", {
        group = Utils.augroup("http"),
        pattern = "http",
        callback = function()
          local buffer = vim.api.nvim_get_current_buf()
          vim.keymap.set("n", "<CR>", "<Plug>RestNvim", { desc = "Rest", buffer = buffer })
        end,
      })
    end,
  },
}
