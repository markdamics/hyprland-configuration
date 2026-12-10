-- Looks: colorscheme, statusline, buffer tabs, icons.
return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000, -- load before everything else
    config = function()
      require("tokyonight").setup({ style = "night" }) -- storm | night | moon | day
      vim.cmd.colorscheme("tokyonight")
    end,
  },

  { "nvim-tree/nvim-web-devicons", lazy = true },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = { options = { theme = "tokyonight", globalstatus = true } },
  },

  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    opts = { options = { diagnostics = "nvim_lsp", offsets = { { filetype = "NvimTree", text = "Files" } } } },
  },
}
