do
  local FUNCTION = {}

  FUNCTION.current_date = function()
    return os.date('%Y-%m-%d')
  end

  FUNCTION.last_buffer = function()
    local win = vim.g.statusline_winid
    if not win or not vim.api.nvim_win_is_valid(win) then
      win = vim.api.nvim_get_current_win()
    end

    local buf = vim.api.nvim_win_call(win, function()
      return vim.fn.bufnr('#')
    end)
    if buf < 1 or buf == vim.api.nvim_win_get_buf(win) or not vim.api.nvim_buf_is_valid(buf) then
      return ''
    end

    local name = vim.api.nvim_buf_get_name(buf)
    return name ~= '' and vim.fn.fnamemodify(name, ':t') or '[No Name]'
  end

  local Filetype = require('lualine.components.filetype')
  FUNCTION.filetype = Filetype:extend()

  function FUNCTION.filetype:update_status()
    if vim.bo.filetype == '' then
      return 'None'
    end
    return FUNCTION.filetype.super.update_status(self)
  end

  function FUNCTION.filetype:apply_icon()
    if vim.bo.filetype == '' then
      if self.options.icons_enabled then
        self.status = ' ' .. self.status
      end
      return
    end
    FUNCTION.filetype.super.apply_icon(self)
  end

  return FUNCTION
end
