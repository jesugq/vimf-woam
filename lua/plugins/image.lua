do
  vim.pack.add { 'https://github.com/3rd/image.nvim' }
  local image = require('image')
  local tmux = require('image/utils/tmux')

  -- Let Tmux own sixel in the pane. DCS tmux passthrough paints the outer
  -- terminal and Tmux then covers the pane, so the picture only showed in
  -- status-format[1].
  tmux.escape = function(sequence)
    return sequence
  end

  image.setup {
    backend = 'sixel',
    processor = 'magick_cli',
    integrations = {
      markdown = { enabled = false, },
      asciidoc = { enabled = false, },
      neorg = { enabled = false, },
      rst = { enabled = false, },
      typst = { enabled = false, },
      html = { enabled = false, },
      css = { enabled = false, },
      syslang = { enabled = false, },
      org = { enabled = false, },
    },
    max_width = nil,
    max_height = nil,
    max_width_window_percentage = 100,
    max_height_window_percentage = 100,
    editor_only_render_when_focused = false,
    tmux_show_only_in_active_window = false,
    hijack_file_patterns = { '*.png', '*.jpg', '*.jpeg', '*.gif', '*.webp', '*.avif' },
  }
end
