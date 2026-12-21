do
  local manager = require('libfuns.manager')

  -- <leader>m
  vim.keymap.set('n', '<leader>mm', function() manager.memory_usage() end, { desc = '[m]anager [m]emory' })
  vim.keymap.set('n', '<leader>mp', function() manager.pack_remove() end, { desc = '[m]anager [p]ackages' })
end
