do
  local FUNCTION = {}

  local function clipboard_lines()
    local lines = vim.fn.getreg('+', 1, true)
    if type(lines) ~= 'table' or #lines == 0 then
      lines = vim.fn.getreg('"', 1, true)
    end

    if type(lines) ~= 'table' or #lines == 0 then
      return { '' }
    end

    return lines
  end

  local function cwd_path(name)
    return vim.fs.joinpath(vim.fn.getcwd(), name)
  end

  FUNCTION.buffer_open = function()
    local files = { 'inbox.md', 'daily.md' }
    local paths = {}
    local missing = {}

    for _, name in ipairs(files) do
      local path = cwd_path(name)
      local stat = vim.uv.fs_stat(path)
      if stat and stat.type == 'file' then
        paths[#paths + 1] = path
      else
        missing[#missing + 1] = name
      end
    end

    if #missing > 0 then
      vim.notify('Missing: ' .. table.concat(missing, ', '), vim.log.levels.WARN, { title = 'Buffer Open' })
      return
    end

    for _, path in ipairs(paths) do
      vim.cmd.edit(vim.fn.fnameescape(path))
    end
  end

  FUNCTION.buffer_prompt = function()
    local name = 'prompt.md'
    local path = cwd_path(name)

    if vim.uv.fs_stat(path) then
      vim.notify('Already exists: ' .. name, vim.log.levels.WARN, { title = 'Buffer Prompt' })
      return
    end

    vim.cmd.edit(vim.fn.fnameescape(path))
  end

  FUNCTION.buffer_delete = function()
    vim.cmd('normal! ggVGD')
  end

  FUNCTION.buffer_yank = function()
    vim.cmd('normal! ggVGY')
  end

  FUNCTION.buffer_new = function()
    Snacks.input({ prompt = 'buffer name:' }, function(value)
      value = vim.trim(value or '')
      if value == '' then
        return
      end

      vim.cmd('enew')
      vim.cmd.file({ args = { value } })
      vim.api.nvim_buf_set_lines(0, 0, -1, false, clipboard_lines())
    end)
  end

  FUNCTION.buffer_wrap = function()
    local win = vim.api.nvim_get_current_win()
    local new_state = not vim.wo[win].wrap
    vim.api.nvim_set_option_value('wrap', new_state, { win = win })
    vim.api.nvim_set_option_value('linebreak', new_state, { win = win })
  end

  FUNCTION.buffer_number = function()
    local win = vim.api.nvim_get_current_win()
    vim.api.nvim_set_option_value('relativenumber', not vim.wo[win].relativenumber, { win = win })
  end

  FUNCTION.buffer_save_as = function()
    Snacks.input({ prompt = 'save as:', default = vim.fn.expand('%') }, function(value)
      value = vim.trim(value or '')
      if value == '' then
        return
      end

      vim.cmd.saveas({ args = { value } })
    end)
  end

  FUNCTION.buffer_filetype = function()
    local saved_completeopt = vim.o.completeopt
    vim.o.completeopt = 'menuone,noselect,noinsert'

    local win = Snacks.input({ prompt = 'filetype:', completion = 'filetype' }, function(value)
      vim.o.completeopt = saved_completeopt
      value = vim.trim(value or '')
      if value == '' then
        return
      end

      vim.bo.filetype = value
    end)

    local function show_matches()
      if not win:valid() or vim.api.nvim_get_current_buf() ~= win.buf or vim.fn.mode() ~= 'i' then
        return
      end

      local text = win:text()
      if text == '' then
        return
      end

      local info = vim.fn.complete_info({ 'selected', 'items' })
      if info.selected ~= -1 and info.items[info.selected + 1] and info.items[info.selected + 1].word == text then
        return
      end

      local items = vim.fn.getcompletion(text, 'filetype')
      if #items == 0 then
        return
      end

      vim.fn.complete(1, items)
    end

    vim.api.nvim_create_autocmd('TextChangedI', {
      buffer = win.buf,
      callback = function()
        vim.schedule(show_matches)
      end,
    })

    vim.keymap.set({ 'i', 'n' }, '<CR>', function()
      if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected ~= -1 then
        vim.schedule(function()
          if win:valid() then
            win:execute('confirm')
          end
        end)
        return '<C-y>'
      end

      win:execute('confirm')
      return ''
    end, { buffer = win.buf, expr = true, nowait = true })
  end

  return FUNCTION
end
