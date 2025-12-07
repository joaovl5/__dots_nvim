local add = MiniDeps.add

-- fennel stuff
add 'm15a/vim-fennel-syntax'

local function build_parinfer(params)
  vim.notify('Building Parinfer', vim.log.levels.INFO)
  local obj = vim.system({ 'cargo', 'build', '--release' }, { cwd = params.path }):wait()
  if obj.code == 0 then
    vim.notify('Building Parinfer done', vim.log.levels.INFO)
  else
    vim.notify('Building Parinfer failed', vim.log.levels.ERROR)
  end
end

add {
  source = 'eraserhd/parinfer-rust',
  hooks = {
    post_install = build_parinfer,
    post_checkout = build_parinfer,
  },
}

return {}
