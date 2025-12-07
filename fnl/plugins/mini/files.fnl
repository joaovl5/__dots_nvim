(local {: now : add : later}
       {:now MiniDeps.now :add MiniDeps.add :later MiniDeps.later})

(import-macros {: do-req : let-req} :./lib/init-macros)

(local n (require :lib/nvim))

(later (fn []
         (let-req [files :mini.files] ;
                  (files.setup {:windows {:preview true
                                          :width_focus 40
                                          :width_nofocus 30}
                                ; mappings are derfined in keymaps.fnl
                                :mappings _G.MiniFilesMappings}))))

; customize window 

(n.autocmd :User
           {:pattern :MiniFilesWindowOpen
            :callback (fn [args]
                        (let [win_id args.data.win_id
                              config (vim.api.nvim_win_get_config win_id)]
                          (set config.border :rounded)
                          (set config.title_pos :center)
                          (vim.api.nvim_win_set_config win_id config)))})

(n.autocmd :User
           {:pattern :MiniFilesWindowUpdate
            :callback (fn [args]
                        (let [config (vim.api.nvim_win_get_config args.data.win_id)]
                          (local tn (length config.title))
                          ;; no title padding
                          (tset config.title 1 1
                                (: (. config.title 1 1) :gsub "^ " ""))
                          (tset config.title tn 1
                                (: (. config.title tn 1) :gsub " $" ""))))})
