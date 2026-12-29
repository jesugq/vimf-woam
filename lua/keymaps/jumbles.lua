do
  local jumbles = require('libfuns.jumbles')

  -- <leader>j
  vim.keymap.set('n', '<leader>jc', function() jumbles.jumble_close() end, { desc = '[j]umble [c]lose' })
  vim.keymap.set('n', '<leader>js', function() vim.cmd('wa') end, { desc = '[j]umble [s]ave' })
end
