-- Autocommands: run code automatically on events. See `:h autocmd-events`.
local au = vim.api.nvim_create_autocmd
local group = vim.api.nvim_create_augroup("my_config", { clear = true })

-- Briefly highlight yanked text
au("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank() end,
})

-- Reopen files at the last cursor position
au("BufReadPost", {
  group = group,
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lines = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= lines then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})
