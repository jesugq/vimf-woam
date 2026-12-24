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

  local function open_cwd_files(files, title)
    local paths = {}
    local to_create = {}
    local invalid = {}

    for _, name in ipairs(files) do
      local path = cwd_path(name)
      local stat = vim.uv.fs_stat(path)
      if stat then
        if stat.type == 'file' then
          paths[#paths + 1] = path
        else
          invalid[#invalid + 1] = name
        end
      else
        to_create[#to_create + 1] = { name = name, path = path }
        paths[#paths + 1] = path
      end
    end

    if #invalid > 0 then
      vim.notify('Not a file: ' .. table.concat(invalid, ', '), vim.log.levels.WARN, { title = title })
      return
    end

    for _, item in ipairs(to_create) do
      if vim.fn.writefile({}, item.path) ~= 0 then
        vim.notify('Could not create: ' .. item.name, vim.log.levels.ERROR, { title = title })
        return
      end
    end

    for _, path in ipairs(paths) do
      vim.cmd.edit(vim.fn.fnameescape(path))
    end
  end

  FUNCTION.buffer_open = function()
    open_cwd_files({ 'inbox.md', 'daily.md' }, 'Buffer Open')
  end

  FUNCTION.buffer_prompt = function()
    open_cwd_files({ 'prompt.md' }, 'Buffer Prompt')
  end

  FUNCTION.buffer_index = function()
    local root = vim.fs.basename(vim.fs.normalize(vim.fn.getcwd()))
    if root == '' then
      vim.notify('Missing root folder name', vim.log.levels.WARN, { title = 'Buffer Index' })
      return
    end

    open_cwd_files({ '-' .. root .. '.md' }, 'Buffer Index')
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
