do
  vim.pack.add { 'https://github.com/folke/which-key.nvim' }
  local which_key = require('which-key')

  which_key.setup {
    delay = 0,
    icons = { mappings = true, },
    spec = {
      { '<leader>b', group = '[b]uffer' },
      { '<leader>c', group = '[c]opy' },
      { '<leader>g', group = '[g]lue' },
      { '<leader>h', group = '[h]unk' },
      { '<leader>m', group = '[m]anage' },
      { '<leader>j', group = '[j]umble' },
      { '<leader>o', group = '[o]rigin' },
      { '<leader>q', group = '[q]uit' },
      { '<leader>v', group = '[v]iew' },
    },
  }
end
