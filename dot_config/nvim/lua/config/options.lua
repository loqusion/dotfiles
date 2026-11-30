local style = require("config.style")
local opt = vim.opt
local o = vim.o

-- LazyVim/Snacks.nvim options
-- See: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
vim.g.lazyvim_picker = "telescope"
vim.g.lazyvim_cmp = "nvim-cmp"
vim.g.lazyvim_explorer = "neo-tree"
vim.g.snacks_animate = true
vim.g.autoformat = false
vim.diagnostic.enable(false)

vim.g.maplocalleader = [[\]]
opt.background = style.background
opt.backup = true -- Save backups to ~/.local/state/backup/
opt.backupdir:remove(".")
opt.colorcolumn = { "+1" }
opt.cursorline = true
opt.diffopt:append({ "vertical" })
opt.display = { "uhex" } -- Show unprintable characters as <xx>
opt.equalalways = false -- Splitting or closing a window won't automatically resize all windows
-- opt.fillchars:append({ diff = "╱", fold = " ", foldopen = "", foldsep = " ", foldclose = "", eob = " " })
opt.foldcolumn = "1"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldminlines = 3
opt.helpheight = 12 -- Minimum height of the help window
opt.linebreak = true -- Only break lines between punctuation and white space
opt.listchars:append({ tab = "  ", precedes = "«", extends = "»" }) -- Change the way whitespace is displayed
opt.mousemodel = "extend"
opt.relativenumber = false -- Relative line numbers
opt.shell = "bash" -- Shell to use for ! and :! commands
opt.shiftwidth = 0 -- Use 'tabstop' value instead
opt.swapfile = false -- Don't use swapfile
-- opt.showbreak = "↪ " -- Show where line wraps
opt.showcmd = false -- Don't show command in statusline
opt.spelllang = { "en_us", "cjk" }
opt.tabstop = 4 -- Default tab width 4 spaces
opt.textwidth = 80 -- Maximum width of text
opt.virtualedit = "block" -- Allow positioning cursor where there is no text in visual block mode

-- LazyVim leaves 'clipboard' empty over SSH, so plain yanks never reach OSC 52.
-- Copy via OSC 52, but paste from the unnamed register: OSC 52 reads are
-- unsupported by many terminals and would block until timeout.
opt.clipboard = "unnamedplus"
if vim.env.SSH_CONNECTION then
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste()
    return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
  end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end

local normal_font = "SauceCodePro NF"
local cjk_font = "Noto Serif CJK JP"
local emoji_font = "Twemoji"
local font_options = {
  "h12.5",
}
o.guifont = vim.fn.join({
  normal_font,
  cjk_font,
  emoji_font,
}, ",") .. ":" .. vim.fn.join(font_options, ":")
o.linespace = -2
