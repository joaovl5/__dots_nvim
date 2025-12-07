(local {: now : add : later}
       {:now MiniDeps.now :add MiniDeps.add :later MiniDeps.later})

(import-macros {: do-req : let-req} :./lib/init-macros)

(add :folke/which-key.nvim)
(do-req :which-key :setup
       {:keys {}
        :preset :helix
        :plugins {:spelling {:enabled false}}
        :win {:title true :title_pos :center}
        :layout {:spacing 6}
        :delay 150})
