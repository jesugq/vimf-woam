do
  local jumbles = require('libfuns.jumbles')

  -- <leader>j
  vim.keymap.set('n', '<leader>jc', function() jumbles.jumble_close() end, { desc = '[j]umble [c]lose' })
  vim.keymap.set('n', '<leader>js', function() vim.cmd('wa') end, { desc = '[j]umble [s]ave' })
  vim.keymap.set('n', '<leader>jW', function() jumbles.jumble_wrap() end, { desc = '[j]umble [W]rap' })
  vim.keymap.set('n', '<leader>jN', function() jumbles.jumble_number() end, { desc = '[j]umble [N]umber' })
end
