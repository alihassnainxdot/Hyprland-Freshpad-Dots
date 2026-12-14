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

# Segmented prompt using Kitty's active ANSI palette, so it follows the
# terminal theme without hard-coding separate RGB values.
function fish_prompt
    set -l path_parts (string split '/' -- (string replace -- "$HOME" '~' "$PWD"))
    set_color --bold brwhite --background brblue
    printf ' %s ' (whoami)
    set_color normal

    set -l color_index 1
    set -l path_colors brcyan brmagenta bryellow brgreen brblue

    for part in $path_parts
        test -z "$part"; and continue
        set_color --bold $path_colors[$color_index] --background brblack
        printf ' %s ' "$part"
        set color_index (math "$color_index % 5 + 1")
    end

    set_color --bold brwhite
    printf ' ❯ '
    set_color normal
end
