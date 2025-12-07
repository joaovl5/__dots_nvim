(fn autocmd [events opts]
  "Create autocommand"
  (vim.api.nvim_create_autocmd events opts))

(fn map [mode lhs rhs opts]
  "Sets a global mapping for the given mode.
  Ex: `(keymap [:n :i] ...)`"
  (vim.keymap.set mode lhs rhs (or opts {})))

{: autocmd : map}
