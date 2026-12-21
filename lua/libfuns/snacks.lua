do
  local FUNCTION = {}

  FUNCTION.open_recent = function(opts, ctx)
    local buf = vim.api.nvim_get_current_buf()
    local file = vim.api.nvim_buf_get_name(buf)
    local include = file ~= '' and vim.bo[buf].buftype == '' and ctx.filter:match({ file = file, text = '' })
    local inner = require('snacks.picker.source.recent').files(opts, ctx)
    return function(cb)
      if include then
        cb({ file = file, text = file, recent = true })
      end
      inner(cb)
    end
  end

  FUNCTION.window_grep = function(opts, ctx)
    local files = {}
    local seen = {}
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local buf = vim.api.nvim_win_get_buf(win)
      local file = vim.api.nvim_buf_get_name(buf)
      if not seen[buf] and vim.bo[buf].buflisted and file ~= '' then
        seen[buf] = true
        files[#files + 1] = file
      end
    end
    if #files == 0 then
      return function() end
    end
    opts = vim.tbl_extend('force', opts, {
      buffers = false,
      dirs = files,
      need_search = false,
    })
    return require('snacks.picker.source.grep').grep(opts, ctx)
  end

  local function visible_buffer_set()
    local buffers = {}
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      buffers[vim.api.nvim_win_get_buf(win)] = true
    end
    return buffers
  end

  local function buffer_items(allowed, opts, ctx)
    return vim.tbl_filter(function(item) return allowed[item.buf] == true end,
      require('snacks.picker.source.buffers').buffers(opts, ctx))
  end

  FUNCTION.buffer_files = function(buf)
    return function(opts, ctx)
      return buffer_items({ [buf] = true }, opts, ctx)
    end
  end

  FUNCTION.window_files = function(opts, ctx)
    return buffer_items(visible_buffer_set(), opts, ctx)
  end

  FUNCTION.explorer_buffers = function(scope, focused_buf, visible_buffers)
    focused_buf = focused_buf or vim.api.nvim_get_current_buf()
    visible_buffers = visible_buffers or visible_buffer_set()
    return function(opts, ctx)
      local allowed
      if scope == 'buffer' then
        allowed = { [focused_buf] = true }
      elseif scope == 'window' then
        allowed = visible_buffers
      else
        allowed = {}
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_valid(buf) and (vim.bo[buf].buflisted or vim.api.nvim_buf_is_loaded(buf)) then
            allowed[buf] = true
          end
        end
      end

      local files = {}
      for buf in pairs(allowed) do
        local file = vim.api.nvim_buf_get_name(buf)
        if file ~= '' and vim.bo[buf].buftype == '' and vim.uv.fs_stat(file) then
          files[vim.fs.normalize(file)] = true
        end
      end

      local tree = require('snacks.explorer.tree')
      for file in pairs(files) do
        tree:open(file)
      end
      local finder = require('snacks.picker.source.explorer').explorer(opts, ctx)
      return function(cb)
        local items = {}
        finder(function(item)
          local file = vim.fs.normalize(item.file)
          if files[file] then
            items[#items + 1] = item
            return
          end
          if item.dir then
            local prefix = file:gsub('/+$', '') .. '/'
            for target in pairs(files) do
              if target:sub(1, #prefix) == prefix then
                items[#items + 1] = item
                return
              end
            end
          end
        end)
        for _, item in ipairs(items) do
          cb(item)
        end
      end
    end
  end

  FUNCTION.buffer_grep = function()
    local buf = vim.api.nvim_get_current_buf()
    local file = vim.api.nvim_buf_get_name(buf)
    local is_file = file ~= '' and vim.bo[buf].buftype == ''
    return function(opts, ctx)
      if not is_file then
        return function() end
      end
      opts = vim.tbl_extend('force', opts, {
        buffers = false,
        dirs = { file },
        need_search = false,
      })
      return require('snacks.picker.source.grep').grep(opts, ctx)
    end
  end


  FUNCTION.person_marks = function(item)
    if item.label and item.label:match("^[a-zA-Z]$") then
      return item
    end
    return false
  end

  FUNCTION.neovim_marks = function(item)
    if item.label and item.label:match("^[a-zA-Z]$") then
      return false
    end
    return item
  end

  local function recorder_upvalue(name)
    for _, fn in ipairs { require('recorder').displaySlots, require('recorder').recordingStatus } do
      local i = 1
      while true do
        local uname, value = debug.getupvalue(fn, i)
        if not uname then
          break
        end
        if uname == name then
          return value
        end
        i = i + 1
      end
    end
  end

  FUNCTION.recorder_slot = function()
    local slot_index = recorder_upvalue('slotIndex')
    local macro_regs = recorder_upvalue('macroRegs')
    if type(macro_regs) == 'table' and type(slot_index) == 'number' then
      return macro_regs[slot_index]
    end
  end

  FUNCTION.copy_register_to_macro = function(picker, item)
    picker:close()
    if not item then
      return
    end

    if vim.fn.reg_recording() ~= '' then
      vim.notify('Cannot copy to a macro while recording.', vim.log.levels.WARN, { title = 'nvim-recorder' })
      return
    end

    local slot = FUNCTION.recorder_slot()
    if not slot then
      vim.notify('No recorder slot is selected.', vim.log.levels.WARN, { title = 'nvim-recorder' })
      return
    end

    local value = item.data or item.value or ''
    value = vim.api.nvim_replace_termcodes(value, true, true, true)
    vim.fn.setreg(slot, value, 'c')

    local shown = vim.fn.keytrans(value)
    if shown == '' then
      shown = '(empty)'
    end
    vim.notify('Copied to macro [' .. slot .. ']:\n' .. shown, vim.log.levels.INFO, { title = 'nvim-recorder' })
  end

  FUNCTION.jumble_marks = function(opts)
    local marks = {}
    if opts.global ~= false then
      vim.list_extend(marks, vim.fn.getmarklist())
    end
    if opts['local'] ~= false then
      local seen = {}
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        local open = vim.api.nvim_buf_is_valid(buf) and (vim.bo[buf].buflisted or vim.api.nvim_buf_is_loaded(buf))
        if open and not seen[buf] then
          seen[buf] = true
          local bufname = vim.api.nvim_buf_get_name(buf)
          for _, mark in ipairs(vim.fn.getmarklist(buf)) do
            if not mark.file or mark.file == '' then
              mark.file = bufname
            end
            if not mark.pos[1] or mark.pos[1] == 0 then
              mark.pos[1] = buf
            end
            marks[#marks + 1] = mark
          end
        end
      end
    end

    local items = {}
    local lastused = {}
    local file_lines = {}
    local function mark_line(buf, file, lnum)
      if not lnum or lnum <= 0 then
        return nil
      end
      if buf and vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_is_loaded(buf) then
        return vim.api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1]
      end
      if type(file) ~= 'string' or file == '' then
        return nil
      end
      local cached = file_lines[file]
      if cached == false then
        return nil
      end
      if not cached or #cached < lnum then
        local ok, lines = pcall(vim.fn.readfile, file, '', lnum)
        if not ok then
          file_lines[file] = false
          return nil
        end
        file_lines[file] = lines
        cached = lines
      end
      return cached[lnum]
    end
    local function buf_lastused(buf)
      if not buf or not vim.api.nvim_buf_is_valid(buf) then
        return 0
      end
      if lastused[buf] == nil then
        local info = vim.fn.getbufinfo(buf)[1]
        lastused[buf] = info and info.lastused or 0
      end
      return lastused[buf]
    end
    for _, mark in ipairs(marks) do
      local buf = mark.pos[1] and mark.pos[1] > 0 and mark.pos[1] or nil
      local line = mark_line(buf, mark.file, mark.pos[2])
      local label = mark.mark:sub(2, 2)
      items[#items + 1] = {
        text = table.concat({ label, mark.file, line }, ' '),
        label = label,
        line = line,
        buf = buf,
        file = mark.file,
        pos = mark.pos[2] > 0 and { mark.pos[2], mark.pos[3] },
        lastused = buf_lastused(buf),
      }
    end

    table.sort(items, function(a, b)
      if a.lastused ~= b.lastused then
        return a.lastused > b.lastused
      end
      local a_group = a.buf or a.file or ''
      local b_group = b.buf or b.file or ''
      if a_group ~= b_group then
        return tostring(a_group) < tostring(b_group)
      end
      return a.label < b.label
    end)
    return items
  end

  FUNCTION.buffer_marks = function(opts)
    local buf = vim.api.nvim_get_current_buf()
    return vim.tbl_filter(function(item) return item.buf == buf end, FUNCTION.jumble_marks(opts))
  end

  FUNCTION.window_marks = function(opts)
    local visible = visible_buffer_set()
    return vim.tbl_filter(function(item) return item.buf and visible[item.buf] end, FUNCTION.jumble_marks(opts))
  end

  return FUNCTION
end
