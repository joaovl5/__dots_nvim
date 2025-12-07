(local {: now : add : later}
       {:now MiniDeps.now :add MiniDeps.add :later MiniDeps.later})

(import-macros {: do-req : let-req} :./lib/init-macros)

(add :stevearc/conform.nvim)
(do-req :conform :setup
        {:formatters {:eslint {:command :/home/lav/.bun/bin/eslint}
                      :fnlfmt {:command :fnlfmt}}
         :formatters_by_ft {:python [:ruff_format]
                            :typescript [:eslint]
                            :typescriptreact [:eslint]
                            :handlebars [:eslint]
                            :lua [:stylua]
                            :fennel [:fnlfmt]
                            :rust [:rust_fmt]
                            :markdown [:prettierd]}
         :format_on_save {:timeout_ms 3000 :lsp_format :fallback}})
