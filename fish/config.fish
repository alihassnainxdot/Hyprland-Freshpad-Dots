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

# Kitty-colored name block followed by chevron-separated directory blocks.
function fish_prompt
    set_color --bold brwhite --background brcyan
    printf ' %s ' (whoami)

    # Powerline-style transition from the username block into the path.
    set_color brcyan --background normal
    printf ''

    set -l split_path (string split '/' -- (string replace -- "$HOME" '~' "$PWD"))
    set -l path_parts
    for part in $split_path
        test -z "$part"; or set -a path_parts "$part"
    end
    if test (count $path_parts) -eq 0
        set path_parts /
    end
    set -l path_colors brcyan brmagenta bryellow brgreen brblue
    set -l color_index 1
    for index in (seq (count $path_parts))
        set -l part $path_parts[$index]
        set_color --bold $path_colors[$color_index] --background brblack
        printf ' %s ' "$part"
        if test $index -lt (count $path_parts)
            set_color --bold brcyan --background normal
            printf ' > '
        end
        set_color normal
        set color_index (math "$color_index % 5 + 1")
    end

    set_color normal
    printf ' '
end
