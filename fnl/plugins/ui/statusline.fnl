(local {: now : add : later}
       {:now MiniDeps.now :add MiniDeps.add :later MiniDeps.later})

(import-macros {: do-req : let-req} :./lib/init-macros)

(add :sschleemilch/slimline.nvim)
(do-req :slimline :setup
        {:style :fg
         :bold true
         :configs {:path {:hl {:primary :Label}}
                   :git {:hl {:primary :Function}}
                   :filetype_lsp {:hl {:primary :String}}}})
