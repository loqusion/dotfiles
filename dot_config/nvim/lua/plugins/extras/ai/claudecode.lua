---@module 'lazy'

local group = vim.api.nvim_create_augroup("claudecode_scroll_pin", { clear = true })

local function pin(win)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  local top = math.max(1, vim.api.nvim_buf_line_count(buf) - vim.api.nvim_win_get_height(win) + 1)
  if vim.fn.getwininfo(win)[1].topline > top then
    vim.api.nvim_win_call(win, function()
      vim.fn.winrestview({ topline = top })
    end)
  end
end
local watched = {}
local function watch(win)
  if watched[win] then
    return
  end
  watched[win] = vim.api.nvim_create_autocmd("WinScrolled", {
    group = group,
    pattern = tostring(win),
    callback = function()
      pin(win)
    end,
  })
  vim.api.nvim_create_autocmd("WinClosed", {
    group = group,
    pattern = tostring(win),
    once = true,
    callback = function()
      pcall(vim.api.nvim_del_autocmd, watched[win])
      watched[win] = nil
    end,
  })
end

---@type LazySpec[]
return {
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    init = function()
      -- With 'nowrap', the wheel scrolls Claude sideways. Neovim's default
      -- TermOpen handler sets nowrap after Snacks applies `wo`; undo that.
      vim.api.nvim_create_autocmd("TermOpen", {
        group = group,
        callback = function(ev)
          if vim.bo[ev.buf].filetype == "claudecode" then
            vim.wo[0][0].wrap = true
          end
        end,
      })

      -- Claude's terminal can be scrolled past its last line by the mouse wheel
      -- while unfocused; snap it back. Runs only when Claude's own window scrolls.
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "claudecode",
        callback = function(ev)
          vim.api.nvim_create_autocmd("BufWinEnter", {
            group = group,
            buffer = ev.buf,
            callback = function()
              watch(vim.api.nvim_get_current_win())
            end,
          })
          for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
            watch(win)
          end
        end,
      })

      -- Dragging a window border with the mouse leaves terminal mode (Neovim
      -- replays the click in Normal mode). Go back in on button release, not
      -- mid-drag: back in terminal mode, the rest of the drag would be
      -- forwarded to Claude as a text selection and the resize would stop.
      local resized = false
      vim.api.nvim_create_autocmd("WinResized", {
        group = group,
        callback = function()
          local win = vim.api.nvim_get_current_win()
          if
            vim.bo.filetype == "claudecode"
            and vim.api.nvim_get_mode().mode == "nt"
            and vim.tbl_contains(vim.v.event.windows, win)
          then
            resized = true
          end
        end,
      })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "claudecode",
        callback = function(ev)
          vim.keymap.set("n", "<Plug>(claude-reinsert)", function()
            if resized then
              resized = false
              vim.cmd.startinsert()
            end
          end, { buffer = ev.buf })
          vim.keymap.set(
            "n",
            "<LeftRelease>",
            "<LeftRelease><Plug>(claude-reinsert)",
            { buffer = ev.buf, remap = true }
          )
        end,
      })
    end,
    opts = {
      terminal = {
        provider = "snacks",
        snacks_win_opts = {
          -- Snacks defaults to nowrap; this also covers re-shown windows (see TermOpen above).
          wo = { wrap = true },
          keys = {
            term_normal = false,
            claude_esc = { "<Esc>", "<Esc>", mode = "t", expr = true, nowait = true, desc = "Esc to Claude" },
          },
        },
      },
    },
    keys = {
      { "<leader>a", "", desc = "+ai", mode = { "n", "v" } },
      { "<leader>aA", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
      { "<leader>ac", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
      {
        "<leader>as",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Add file",
        ft = { "NvimTree", "neo-tree", "oil", "minifiles", "netrw", "snacks_picker_list" },
      },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
    },
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeSelectModel",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
      "ClaudeCodeTreeAdd",
      "ClaudeCodeStatus",
      "ClaudeCodeStart",
      "ClaudeCodeStop",
      "ClaudeCodeOpen",
      "ClaudeCodeClose",
      "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny",
      "ClaudeCodeCloseAllDiffs",
    },
  },
}
