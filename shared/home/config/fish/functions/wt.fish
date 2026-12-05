# Prefix for the kitty menu-bar title of this OS window; `wt` clears it.
function wt
    kitty @ set-user-vars "title_prefix=$argv"
end
