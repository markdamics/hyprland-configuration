-- Language servers, completion, and formatting.
--
-- Add a language:  :Mason  -> find its server -> press i to install.
-- It's enabled automatically. To always install it, add it to ensure_installed below.

return {
  -- Mason: installs LSP servers / formatters into Neovim's data dir
  { "mason-org/mason.nvim", cmd = "Mason", opts = {} },

  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig", -- ready-made server configs used by vim.lsp.enable()
    },
    opts = {
      ensure_installed = { "lua_ls", "html", "cssls" },
      automatic_enable = true, -- calls vim.lsp.enable() for every installed server
    },
    config = function(_, opts)
      require("mason-lspconfig").setup(opts)

      -- Neovim already maps: K (hover), grn (rename), gra (code action),
      -- grr (references), gri (implementation), gO (symbols), [d / ]d (diagnostics).
      -- Add a few more when a server attaches to a buffer:
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local map = function(l, r, d) vim.keymap.set("n", l, r, { buffer = args.buf, desc = d }) end
          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
        end,
      })

      vim.diagnostic.config({ virtual_text = true, severity_sort = true })
    end,
  },

  -- Makes lua_ls understand Neovim's API while editing this config
  { "folke/lazydev.nvim", ft = "lua", opts = {} },

  -- Completion menu
  {
    "saghen/blink.cmp",
    version = "1.*", -- release tag => prebuilt fuzzy matcher binary
    event = "InsertEnter",
    opts = {
      keymap = { preset = "enter" }, -- <CR> accept, <Tab>/<S-Tab> or <C-n>/<C-p> to move
      completion = { documentation = { auto_show = true } },
      signature = { enabled = true },
      sources = {
        default = { "lazydev", "lsp", "path", "snippets", "buffer" },
        providers = {
          lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
        },
      },
    },
  },

  -- Formatting
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      { "<leader>cf", function() require("conform").format({ async = true }) end, desc = "Format buffer" },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" }, -- install with :MasonInstall stylua
        -- python = { "ruff_format" },
        -- javascript = { "prettier" },
      },
      -- Falls back to the LSP's formatter when no formatter is listed above
      format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
    },
  },
}
