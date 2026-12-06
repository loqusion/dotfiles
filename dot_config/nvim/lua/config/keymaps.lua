local Utils = require("utils")

---@return LazyKeysHandler
local function get_keys_handler()
  local keys_handler = require("lazy.core.handler").handlers.keys
  ---@cast keys_handler LazyKeysHandler
  return keys_handler
end

local function map(mode, lhs, rhs, opts)
  opts = opts or {}
  opts.silent = opts.silent ~= false
  vim.keymap.set(mode, lhs, rhs, opts)
end

local function unmap(modes, lhs, opts)
  vim.keymap.del(modes, lhs, opts)
end

local function map_default(modes, lhs, rhs, opts)
  for _, mode in ipairs(type(modes) == "table" and modes or { modes }) do
    local claimed = vim.iter(vim.api.nvim_get_keymap(mode)):any(function(m)
      return m.lhs == lhs and not (m.desc or ""):match("^:help .*%-default$")
    end)
    if not claimed then
      map(mode, lhs, rhs, opts)
    end
  end
end

map({ "n", "x" }, "<Space>", "<Nop>")

unmap("n", "<C-Up>")
unmap("n", "<C-Down>")
unmap("n", "<C-Left>")
unmap("n", "<C-Right>")
unmap("n", "<leader>ft")
unmap("n", "<leader>fT")
unmap({ "n", "t" }, "<C-/>")
unmap({ "n", "t" }, "<C-_>")

for _, x in ipairs({ false, "2", "3", "4" }) do
  local lhs = (x == false and "<MiddleMouse>" or ("<%s-MiddleMouse>"):format(x))
  map({ "n", "i", "c", "v", "o", "t", "l" }, lhs, "<Nop>", { desc = "which_key_ignore" })
end
map({ "n", "x" }, "#", "<Nop>", { desc = "which_key_ignore" })
map({ "n", "x" }, "g#", "<Nop>", { desc = "which_key_ignore" })

map({ "n", "x" }, "x", '"_x', { desc = "Delete char" })
map({ "n", "x" }, "X", '"_X', { desc = "Delete prev char" })

if vim.fn.has("nvim-0.13") == 1 then
  -- Use q for multiple cursors
  map_default({ "n", "x" }, "q", "Q")
else
  map_default({ "n", "x" }, "q", "<Nop>", { desc = "which_key_ignore" })
end
map_default({ "n", "x" }, "Q", "q", { desc = "which_key_ignore" })

local function esc()
  vim.cmd("noh")
  LazyVim.cmp.actions.snippet_stop()
end
if vim.fn.has("nvim-0.13") == 1 then
  local function clear_multicursors()
    local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  end
  -- Clear search and stop snippet on escape
  map({ "i", "s" }, "<esc>", function()
    esc()
    return "<esc>"
  end, { expr = true, desc = "which_key_ignore" })
  -- Clear search, stop snippet, and clear multicursors on escape in normal mode
  map({ "n" }, "<esc>", function()
    clear_multicursors()
    esc()
    return "<esc>"
  end, { expr = true, desc = "which_key_ignore" })
else
  -- Clear search and stop snippet on escape
  map({ "i", "n", "s" }, "<esc>", function()
    esc()
    return "<esc>"
  end, { expr = true, desc = "which_key_ignore" })
end

local function l()
  vim.cmd([[exe 'normal! ' .. (foldclosed(line('.')) != -1 ? (mode() == 'n' ? 'zo0' : 'zogv0') : v:count1 .. 'l')]])
end
map("n", "l", l, { desc = "which_key_ignore" })

map("n", "gV", "v`[o`]", { desc = "Switch to VISUAL using last insertion/yank" })

-- Join lines without moving the cursor
map("n", "J", function()
  local view = vim.fn.winsaveview()
  vim.cmd("normal! " .. vim.v.count1 .. "J")
  vim.fn.winrestview(view)
end, { desc = "which_key_ignore" })

map({ "n", "x" }, "<M-w>", function()
  -- suppress "N fewer lines" message
  local report = vim.o.report
  vim.o.report = 9999
  if vim.fn.mode() == "n" then
    vim.cmd.normal("gwgc") -- remap needed for the `gc` textobject
  else
    -- noremap, otherwise `w` gets hijacked by nvim-spider's visual-mode mapping
    vim.cmd.normal({ "gw", bang = true })
  end
  vim.o.report = report
end, { desc = "Reflow comment" })

-- ctags-based jump, disambiguates with a list when there are multiple
-- matches (e.g. a declaration and a definition); fallback for when gd
-- (LSP) can't resolve a cross-file definition
map("n", "gy", "g<C-]>", { desc = "Goto Definition (ctags)" })
map("x", "g=", [[<Esc><Cmd>s/\%V.*\%V./\=eval(submatch(0))/<CR>]], { desc = "Evaluate expression" })

map("t", "<esc><esc>", "<c-\\><c-n>", { desc = "Enter Normal Mode" })

local function cmdline_word(dir)
  local line, pos = vim.fn.getcmdline(), vim.fn.getcmdpos()
  local function class(i)
    local c = line:sub(i, i)
    if c:match("%s") then
      return "space"
    elseif c:match("[%w_\128-\255]") then
      return "word"
    else
      return "punct"
    end
  end
  local i = pos
  if dir < 0 then
    i = i - 1
    -- stylua: ignore start
    while i >= 1 and class(i) == "space" do i = i - 1 end
    local run = i >= 1 and class(i)
    while i >= 1 and class(i) == run do i = i - 1 end
    -- stylua: ignore end
    return string.rep("<Left>", vim.fn.strchars(line:sub(i + 1, pos - 1)))
  else
    -- stylua: ignore start
    while i <= #line and class(i) == "space" do i = i + 1 end
    local run = i <= #line and class(i)
    while i <= #line and class(i) == run do i = i + 1 end
    -- stylua: ignore end
    return string.rep("<Right>", vim.fn.strchars(line:sub(pos, i - 1)))
  end
end

map("c", "<C-a>", "<Home>")
map("c", "<C-f>", "<Right>")
map("c", "<C-b>", "<Left>")
map("c", "<C-d>", "<Del>")
-- stylua: ignore start
map("c", "<S-Left>", function() return cmdline_word(-1) end, { expr = true })
map("c", "<M-b>", function() return cmdline_word(-1) end, { expr = true })
map("c", "<S-Right>", function() return cmdline_word(1) end, { expr = true })
map("c", "<M-f>", function() return cmdline_word(1) end, { expr = true })
-- stylua: ignore end

map("n", "<leader>w=", "<C-w>=", { desc = "Equalize windows" })
map("n", "<leader>wT", "<C-w>T", { desc = "Break out into a new tab" })
map("n", "<leader>wx", "<C-w>x", { desc = "Swap current with next" })
map("n", "<leader>wo", "<C-w>o", { desc = "Close other windows" })

map("n", "<leader>fe", "<cmd>edit<cr>", { desc = "Re-edit file" })

-- builtin [count]ZR discards the session for any count in [1-8], which is easy
-- to trigger by accident; only honor the explicit counts 8 and 9
map("n", "ZR", function()
  local count = vim.v.count
  vim.cmd("normal! " .. ((count == 8 or count == 9) and count or "") .. "ZR")
end, { desc = "which_key_ignore" })

map("n", "<leader>cR", Utils.runlua, { desc = "Run Lua" })

map("n", "<leader>gC", function()
  Snacks.terminal({
    "lazygit",
    ("--git-dir=%s"):format(vim.env.DOTBARE_DIR),
    ("--work-tree=%s"):format(vim.env.DOTBARE_TREE),
  }, { cwd = vim.env.HOME, esc_esc = false, ctrl_hjkl = false })
end, { desc = "Lazygit (dotfiles)" })

map("n", "<leader>uI", function()
  vim.treesitter.inspect_tree()
end, { desc = "Inspect Tree" })

if LazyVim.has("smart-splits.nvim") then
  -- manually map to override LazyVim mappings
  local smart_splits = require("lazy.core.config").spec.plugins["smart-splits.nvim"]
  local smart_splits_keys = require("lazy.core.plugin").values(smart_splits, "keys", true)
  local get_opts = get_keys_handler().opts
  for _, keys in ipairs(smart_splits_keys) do
    map(keys.mode or "n", keys[1], keys[2], get_opts(keys))
  end
end

if LazyVim.has("LuaSnip") then
  map("i", "<Tab>", function()
    if require("luasnip").expand_or_jumpable(1) then
      return "<Plug>luasnip-expand-or-jump"
    else
      return "<Tab>"
    end
  end, { expr = true, desc = "Jump Next" })
  map("s", "<Tab>", function()
    return "<Plug>luasnip-jump-next"
  end, { expr = true, desc = "Jump Next" })
  map({ "i", "s" }, "<S-Tab>", function()
    if require("luasnip").jumpable(-1) then
      return "<Plug>luasnip-jump-prev"
    else
      return "<S-Tab>"
    end
  end, { expr = true, desc = "Jump Previous" })
else
  map("i", "<Tab>", function()
    if vim.snippet.active({ direction = 1 }) then
      return "<Cmd>lua vim.snippet.jump(1)<CR>"
    else
      return "<Tab>"
    end
  end, { expr = true, desc = "Jump Next" })
  map("s", "<Tab>", function()
    if vim.snippet.active({ direction = 1 }) then
      return "<Cmd>lua vim.snippet.jump(1)<CR>"
    else
      return "<Tab>"
    end
  end, { expr = true, desc = "Jump Next" })
  map({ "i", "s" }, "<S-Tab>", function()
    if vim.snippet.active({ direction = -1 }) then
      return "<Cmd>lua vim.snippet.jump(-1)<CR>"
    else
      return "<S-Tab>"
    end
  end, { expr = true, desc = "Jump Previous" })
end

if LazyVim.has("nvim-spider") then
  require("snacks")
    .toggle({
      name = "spider.nvim",
      get = function()
        return require("spider.config").globalOpts.skipInsignificantPunctuation
      end,
      set = function(state)
        require("spider.config").globalOpts.skipInsignificantPunctuation = state
      end,
    })
    :map("<leader>uS")
end

if LazyVim.has("snacks.nvim") then
  local zen = Snacks.toggle.zen()
  zen.opts.notify = false
  zen:map("<leader>z")
  zen:map("<leader>uz")
end

-- stylua: ignore
if vim.fn.executable("lazygit") == 1 then
  -- I hate change :)
  map("n", "<leader>gf", function() Snacks.lazygit.log_file() end, { desc = "Lazygit Current File History" })
  ---@diagnostic disable-next-line: missing-fields
  map("n", "<leader>gl", function() Snacks.lazygit.log({ cwd = LazyVim.root.git() }) end, { desc = "Lazygit Log" })
  map("n", "<leader>gL", function() Snacks.lazygit.log() end, { desc = "Lazygit Log (cwd)" })
end
