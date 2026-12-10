-- Editor options. See `:h option-list` or `:h 'optionname'` for any of these.
local opt = vim.opt

-- UI
opt.number = true          -- line numbers
opt.relativenumber = true  -- relative numbers (handy for 5j, 3k, ...)
opt.cursorline = true      -- highlight current line
opt.signcolumn = "yes"     -- always show sign column (no text jumping)
opt.termguicolors = true   -- 24-bit colors
opt.scrolloff = 8          -- keep 8 lines visible above/below cursor
opt.wrap = false
opt.showmode = false       -- statusline already shows the mode
opt.splitright = true      -- vertical splits open to the right
opt.splitbelow = true      -- horizontal splits open below
opt.list = true            -- show tabs / trailing spaces
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.winborder = "rounded"  -- rounded borders on floating windows

-- Editing
opt.expandtab = true       -- spaces instead of tabs
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true
opt.undofile = true        -- persistent undo across restarts
opt.clipboard = "unnamedplus" -- share system clipboard

-- Search
opt.ignorecase = true
opt.smartcase = true       -- case-sensitive if the query has capitals
opt.inccommand = "split"   -- live preview of :s substitutions

-- Misc
opt.updatetime = 250       -- faster CursorHold / gitsigns
opt.timeoutlen = 400       -- time to wait for mapped key sequences
opt.confirm = true         -- ask to save instead of failing on :q
opt.mouse = "a"
