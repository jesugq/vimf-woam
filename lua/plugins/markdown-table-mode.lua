do
  vim.pack.add { 'https://github.com/Kicamon/markdown-table-mode.nvim' }

  local markdown_table_mode = require('markdown-table-mode')
  markdown_table_mode.setup {
    filetype = {
      '*.md',
    },
    options = {
      insert = true,
      insert_leave = true,
      pad_separator_line = true,
      align_style = 'center',
    },
  }
end
