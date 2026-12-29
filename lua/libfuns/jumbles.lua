do
  local FUNCTION = {}

  FUNCTION.jumble_close = function()
    vim.cmd('%bwipeout')
    vim.cmd('Dashboard')
  end

  return FUNCTION
end
