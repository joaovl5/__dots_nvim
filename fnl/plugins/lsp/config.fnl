(local {: now : add : later}
       {:now MiniDeps.now :add MiniDeps.add :later MiniDeps.later})

(import-macros {: do-req : let-req} :./lib/init-macros)

(local n (require :lib/nvim))

(add :neovim/nvim-lspconfig)
(add :b0o/schemastore.nvim)

(fn set_python_path [path]
  (let [clients (vim.lsp.get_clients {:bufnr (vim.api.nvim_get_current_buf)
                                      :name :basedpyright})]
    (each [_ client (ipairs clients)]
      (if (not= nil client.settings)
          (set client.settings.python
               (vim.tbl_deep_extend :force (or client.settings.python {})
                                    {:pythonPath path}))
          (set client.config.settings
               (vim.tbl_deep_extend :force (or client.config.settings {})
                                    {:python {:pythonPath path}})))
      (client.notify :workspace/didChangeConfiguration {:settings nil}))))

(fn do_basedpyright_attach [client bufnr]
  (n.usercmd bufnr :LspPyrightOrganizeImports {:desc "Organize Imports"}
             #(client:exec_cmd {:command :basedpyright.organizeimports
                                :arguments {vim.uri_from_bufnr bufnr}}))
  (n.usercmd bufnr :LspPyrightSetPythonPath
             {:desc "Set Python Path" :nargs 1 :complete :file} set_python_path))

(fn get_fennel_root_dir [bufnr on_dir]
  (let [fname (vim.api.nvim_buf_get_name bufnr)
        has_fls_cfg #(= :file (. (or (vim.uv.fs_stat (vim.fs.joinpath $1
                                                                      :flsproject.fnl))
                                     {}) :type))]
    (on_dir (or (: (vim.iter (vim.fs.parents fname)) :find has_fls_cfg)
                (vim.fs.root 0 :.git)))))

(let [schemastore (require :schemastore)
      lspconfig (require :lspconfig)
      mason_inst (require :mason-tool-installer)
      blink_capabilities (do-req :blink.cmp :get_lsp_capabilities)
      servers {:basedpyright {:on_attach do_basedpyright_attach
                              :settings {:basedpyright {:analysis {:autoSearchPaths true
                                                                   :useLibraryCodeForTypes true
                                                                   :typeCheckingMode :recommended
                                                                   :diagnosticMode :workspace
                                                                   :reportUnknownParameterType false
                                                                   :reportExplicitAny false}}}}
               :lua_ls {:settings {:Lua {:completion {:callSnippet :Replace}}}}
               :fennel_ls {:single_file_support true
                           :root_dir get_fennel_root_dir}
               :jsonls {:settings {:json {:schemas (schemastore.json.schemas)}}}
               :yamlls {:settings {:yaml {:schemaStore {:enable false :url ""}
                                          :schemas (schemastore.yaml.schemas)}}}}
      install_list [(unpack (vim.tbl_keys (or servers {})))
                    :stylua
                    :ruff
                    :taplo
                    :marksman
                    :prettierd]]
  (mason_inst.setup {:ensure_installed install_list})
  (each [server config (pairs servers)]
    (set config.capabilities
         (vim.tbl_deep_extend :force {} blink_capabilities
                              (or config.capabilities {})))
    (vim.lsp.config server config)
    (vim.lsp.enable server))
  ;; we disable autoinstall here since mason-tool-installer replaces this
  (do-req :mason-lspconfig :setup
          {:ensure_installed {}
           :automatic_installation false
           :handlers (fn [name]
                       ((. (. lspconfig name) :setup) (or (?. servers name) {})))}))
