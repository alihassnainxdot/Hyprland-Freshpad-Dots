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

# Two adjacent Kitty-colored blocks, matching the reference prompt.
function fish_prompt
    set_color --bold brwhite --background cyan
    printf ' %s ' (whoami)
    set_color --bold brwhite --background brblack
    printf ' %s ' (prompt_pwd)
    set_color normal
    printf ' '
end
