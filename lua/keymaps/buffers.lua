do
  local buffers = require('libfuns.buffers')

  -- <leader>b
  vim.keymap.set('n', '<leader>bb', '<C-^>', { desc = '[b]uffer [b]uffer' })
  vim.keymap.set('n', '<leader>bn', function() buffers.buffer_new() end, { desc = '[b]uffer [n]ew' })
  vim.keymap.set('n', '<leader>bo', function() buffers.buffer_open() end, { desc = '[b]uffer [o]pen' })
  vim.keymap.set('n', '<leader>bp', function() buffers.buffer_prompt() end, { desc = '[b]uffer [p]rompt' })
  vim.keymap.set('n', '<leader>bi', function() buffers.buffer_index() end, { desc = '[b]uffer [i]ndex' })
  vim.keymap.set('n', '<leader>bs', function() vim.cmd('w') end, { desc = '[b]uffer [s]ave' })
  vim.keymap.set('n', '<leader>bd', function() buffers.buffer_delete() end, { desc = '[b]uffer [d]elete' })
  vim.keymap.set('n', '<leader>by', function() buffers.buffer_yank() end, { desc = '[b]uffer [y]ank' })
  vim.keymap.set('n', '<leader>bN', function() buffers.buffer_number() end, { desc = '[b]uffer [N]umber' })
  vim.keymap.set('n', '<leader>bS', function() buffers.buffer_save_as() end, { desc = '[b]uffer [S]ave as' })
  vim.keymap.set('n', '<leader>bC', function() vim.cmd('checktime') end, { desc = '[b]uffer [C]hecktime' })
  vim.keymap.set('n', '<leader>bR', function() vim.cmd('recover') end, { desc = '[b]uffer [R]ecover' })
  vim.keymap.set('n', '<leader>bW', function() buffers.buffer_wrap() end, { desc = '[b]uffer [W]rap' })
  vim.keymap.set('n', '<leader>bF', function() buffers.buffer_filetype() end, { desc = '[b]uffer [F]iletype' })
end
