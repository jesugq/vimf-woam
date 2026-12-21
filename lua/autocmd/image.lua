do
  local hijack_patterns = { '*.png', '*.jpg', '*.jpeg', '*.gif', '*.webp', '*.avif' }

  vim.api.nvim_create_autocmd({ 'BufWinEnter', 'BufReadPre' }, {
    pattern = hijack_patterns,
    callback = function()
      vim.opt_local.winbar = ''
      vim.opt_local.number = false
      vim.opt_local.relativenumber = false
      vim.opt_local.signcolumn = 'no'
      vim.opt_local.cursorline = false
      vim.opt_local.cursorcolumn = false
    end,
  })

  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'image_nvim',
    callback = function(event)
      vim.defer_fn(function()
        if not vim.api.nvim_buf_is_valid(event.buf) then
          return
        end
        local image = require('image')
        for _, img in ipairs(image.get_images({ buffer = event.buf })) do
          img:render()
        end
      end, 1000)
    end,
  })
end
