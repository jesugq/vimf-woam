do
  vim.pack.add { 'https://github.com/nvim-lualine/lualine.nvim' }

  local lualine_plugin = require('lualine')
  local lualine_libfun = require('libfuns.lualine')

  lualine_plugin.setup {
    options = {
      icons_enabled = true,
      always_divide_middle = true,
      globalstatus = true,
      theme = 'gruvbox-material',
      disabled_filetypes = {
        statusline = { 'image_nvim' },
        winbar = { 'image_nvim' },
      },
    },
    winbar = {
      lualine_a = { 'filename',  },
      lualine_b = { lualine_libfun.last_buffer, },
      lualine_c = { 'diff', 'diagnostics', },
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    },
    inactive_winbar = {
      lualine_a = { 'filename',  },
      lualine_b = { lualine_libfun.last_buffer, },
      lualine_c = { 'diff', 'diagnostics', },
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    },
    sections = {
      lualine_a = { 'mode',  },
      lualine_b = { 'progress', 'searchcount', 'selectioncount', },
      lualine_c = { 'branch', },
      lualine_x = { 'lsp_status', },
      lualine_y = { lualine_libfun.filetype, },
      lualine_z = { lualine_libfun.current_date, },
    },
  }
end
