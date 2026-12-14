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

# Two-block prompt like the Kitty reference: username, then working directory.
function fish_prompt
    set_color --bold brwhite --background brcyan
    printf ' %s ' (whoami)
    set_color --bold brwhite --background brblack
    printf ' %s ' (prompt_pwd)
    set_color normal
    printf ' '
end
