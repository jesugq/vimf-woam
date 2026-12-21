do
  local auto_session = require('libfuns.auto-session')

  -- <leader>q
  vim.keymap.set('n', '<leader>qa', function() auto_session.add_session() end, { desc = '[q]uit [a]dd' })
  vim.keymap.set('n', '<leader>qd', function() vim.cmd('AutoSession deletePicker') end, { desc = '[q]uit [d]elete' })
  vim.keymap.set('n', '<leader>qf', function() vim.cmd('AutoSession search') end, { desc = '[q]uit [f]ind' })
  vim.keymap.set('n', '<leader>qq', function() vim.cmd('qa') end, { desc = '[q]uit [q]uit' })
  vim.keymap.set('n', '<leader>qr', function() vim.cmd('restart!') end, { desc = '[q]uit [r]eload hard'})
  vim.keymap.set('n', '<leader>qR', function() vim.cmd('restart') end, { desc = '[q]uit [R]eload soft'})
  vim.keymap.set('n', '<leader>qs', function() vim.cmd('AutoSession save') end, { desc = '[q]uit [s]ave' })
end
