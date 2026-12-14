source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

# Hide CachyOS's Fastfetch greeting in Kitty terminals only.
if set -q KITTY_WINDOW_ID
    function fish_greeting
    end
end

# Agnoster-style colored prompt blocks, adapted for the Kitty palette.
function fish_prompt
    set_color --bold brwhite --background cyan
    printf ' %s ' (whoami)

    # Powerline transition from the cyan username block into the directory block.
    set_color cyan --background brblack
    printf ''
    set_color --bold brwhite --background brblack
    printf ' %s ' (prompt_pwd)
    set_color normal
    printf ' '
end
