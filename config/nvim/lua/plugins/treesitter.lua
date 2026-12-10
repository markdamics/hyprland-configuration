-- Treesitter: accurate syntax highlighting and indentation.
-- Add languages to `parsers`, or run :TSInstall <lang> any time.
local parsers = {
  "bash", "c", "css", "html", "javascript", "json", "lua", "markdown",
  "markdown_inline", "python", "query", "toml", "tsx", "typescript", "vim", "vimdoc", "yaml",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install(parsers) -- async; no-op when already installed

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args)
        -- Start treesitter if a parser exists for this filetype
        if pcall(vim.treesitter.start, args.buf) then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
