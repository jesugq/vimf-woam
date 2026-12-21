do
  local FUNCTION = {}

  FUNCTION.mappings = function(cmp)
    return {
      ['<C-b>'] = cmp.mapping.scroll_docs(-4),
      ['<C-f>'] = cmp.mapping.scroll_docs(4),
      ['<C-e>'] = cmp.mapping.abort(),
      ['<C-n>'] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select, }),
      ['<C-p>'] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select, }),
      ['<CR>'] = cmp.mapping.confirm({ select = true, }),
    }
  end

  return FUNCTION
end
