do
  local hijack_patterns = { '*.png', '*.jpg', '*.jpeg', '*.gif', '*.webp', '*.avif' }

  vim.api.nvim_create_autocmd('BufReadPre', {
    pattern = hijack_patterns,
    callback = function()
      local previous = vim.o.eventignore
      vim.opt.eventignore:append('BufReadPost')
      vim.schedule(function()
        vim.o.eventignore = previous
      end)
    end,
  })
end
