do
  local harvest = require('libfuns.harvest')

  -- <leader>h
  vim.keymap.set('n', '<leader>ha', function() harvest.hunk_assign('') end, { desc = '[h]unk [a]ssign local' })
  vim.keymap.set('n', '<leader>hA', function() harvest.hunk_assign('origin/') end, { desc = '[h]unk [A]ssign origin' })
  vim.keymap.set('n', '<leader>hc', function() harvest.hunk_compare('') end, { desc = '[h]unk [c]ompare local' })
  vim.keymap.set('n', '<leader>hC', function() harvest.hunk_compare('origin/') end, { desc = '[h]unk [C]ompare origin' })
  vim.keymap.set('n', '<leader>hf', function() harvest.hunk_filename() end, { desc = '[h]unk [f]ilename' })
  vim.keymap.set('n', '<leader>hl', function() harvest.hunk_line() end, { desc = '[h]unk [l]ine' })
end
