local add = MiniDeps.add

add 'neovim/nvim-lspconfig'

-- Diagnostic Config

-- LSP servers and clients are able to communicate to each other what features they support.
--  By default, Neovim doesn't support everything that is in the LSP specification.
--  When you add blink.cmp, luasnip, etc. Neovim now has *more* capabilities.
--  So, we create new capabilities with blink.cmp, and then broadcast that to the servers.

local function set_python_path(path)
  local clients = vim.lsp.get_clients {
    bufnr = vim.api.nvim_get_current_buf(),
    name = 'basedpyright',
  }
  for _, client in ipairs(clients) do
    if client.settings then
      client.settings.python = vim.tbl_deep_extend('force', client.settings.python or {}, { pythonPath = path })
    else
      client.config.settings = vim.tbl_deep_extend('force', client.config.settings, { python = { pythonPath = path } })
    end
    client.notify('workspace/didChangeConfiguration', { settings = nil })
  end
end

-- schema lsp support
add 'b0o/schemastore.nvim'
local schemastore = require 'schemastore'
local lspconfig = require 'lspconfig'

local servers = {
  basedpyright = {
    on_attach = function(client, bufnr)
      vim.api.nvim_buf_create_user_command(bufnr, 'LspPyrightOrganizeImports', function()
        client:exec_cmd {
          command = 'basedpyright.organizeimports',
          arguments = { vim.uri_from_bufnr(bufnr) },
        }
      end, {
        desc = 'Organize Imports',
      })

      vim.api.nvim_buf_create_user_command(bufnr, 'LspPyrightSetPythonPath', set_python_path, {
        desc = 'Reconfigure basedpyright with the provided python path',
        nargs = 1,
        complete = 'file',
      })
    end,
    settings = {
      basedpyright = {
        analysis = {
          autoSearchPaths = true,
          useLibraryCodeForTypes = true,
          typeCheckingMode = 'recommended',
          diagnosticMode = 'workspace',

          reportUnknownParameterType = false,
          reportExplicitAny = false,
        },
      },
    },
  },
  lua_ls = {
    settings = {
      Lua = {
        completion = {
          callSnippet = 'Replace',
        },
      },
    },
  },
  fennel_ls = {
    single_file_support = true,
    root_dir = function(bufnr, on_dir)
      local fname = vim.api.nvim_buf_get_name(bufnr)
      local has_fls_project_cfg = function(path)
        local fnlpath = vim.fs.joinpath(path, 'flsproject.fnl')
        return (vim.uv.fs_stat(fnlpath) or {}).type == 'file'
      end
      on_dir(vim.iter(vim.fs.parents(fname)):find(has_fls_project_cfg) or vim.fs.root(0, '.git'))
    end,
  },
  jsonls = {
    settings = {
      json = {
        schemas = schemastore.json.schemas(),
      },
    },
  },
  yamlls = {
    settings = {
      yaml = {
        schemaStore = {
          -- disable for using our schemastore plugin
          enable = false,
          url = '',
        },
        schemas = schemastore.yaml.schemas(),
      },
    },
  },
}

-- ensure the servers and tools above are installed
local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
  'stylua', -- Used to format Lua code
})
require('mason-tool-installer').setup { ensure_installed = ensure_installed }

-- include blink.cmp capabilities on lspconfig
local capabilities = require('blink.cmp').get_lsp_capabilities()

for server, config in pairs(servers) do
  config.capabilities = vim.tbl_deep_extend('force', {}, capabilities, config.capabilities or {})
  vim.lsp.config(server, config)
  vim.lsp.enable(server)
end

require('mason-lspconfig').setup {
  ensure_installed = {}, -- explicitly set to an empty table (Kickstart populates installs via mason-tool-installer)
  automatic_installation = false,
  handlers = {
    function(server_name)
      local server = servers[server_name] or {}
      require('lspconfig')[server_name].setup(server)
    end,
  },
}

return {}
