do
  local FUNCTION = {}

  FUNCTION.memory_usage = function()
    local uv = vim.uv or vim.loop
    local rss = uv.resident_set_memory()
    local lua_kb = collectgarbage('count')
    local rss_mb = rss / (1024 * 1024)
    local lua_mb = lua_kb / 1024
    local msg = string.format('Neovim Total: %.2f MB\nLua Plugins: %.2f MB', rss_mb, lua_mb)
    vim.notify(msg, vim.log.levels.INFO, { title = 'Memory Usage' })
  end

  FUNCTION.pack_remove = function()
    vim.pack.del(vim.iter(vim.pack.get()):filter(function(p) return not p.active end):map(function(p) return p.spec.name end):totable())
  end

  return FUNCTION
end
