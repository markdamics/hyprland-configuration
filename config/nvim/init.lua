-- Entry point. Neovim runs this file first.
-- Everything under lua/ can be loaded with require("folder.file").

-- Leader must be set before plugins/keymaps are defined.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy") -- plugin manager; loads every file in lua/plugins/
