

fish_config theme choose 'Bay Cruise'

set -g fish_greeting ""
set -g fish_key_bindings fish_vi_key_bindings

set -U tide_character_icon '🐠'
set -U tide_character_vi_icon_default '🐡'
set -U tide_character_vi_icon_visual '🖌️'

# Set fish prompt
if not set -q _tide_left_items
#  tide configure --auto --style=Rainbow --prompt_colors='True color' --show_time=No --rainbow_prompt_separators=Round --powerline_prompt_heads=Round --powerline_prompt_tails=Round --powerline_prompt_style='Two lines, character and frame' --prompt_connection=Dotted --powerline_right_prompt_frame=No --prompt_connection_andor_frame_color=Dark --prompt_spacing=Sparse --icons='Few icons' --transient=Yes
  tide configure --auto --style=Classic --prompt_colors='True color' --classic_prompt_color=Dark --show_time='24-hour format' --classic_prompt_separators=Slanted --powerline_prompt_heads=Slanted --powerline_prompt_tails=Slanted --powerline_prompt_style='Two lines, character and frame' --prompt_connection=Solid --powerline_right_prompt_frame=No --prompt_connection_andor_frame_color=Dark --prompt_spacing=Sparse --icons='Few icons' --transient=No
end

# Aliases
set -gx EDITOR nvim
alias vim nvim
alias vi nvim
# Render a single markdown file with glow when printing to a terminal, otherwise bat
function cat --wraps bat
    if isatty stdout; and test (count $argv) -eq 1; and string match -qi -- '*.md' $argv[1]
        glow $argv[1]
    else
        bat $argv
    end
end
alias ls eza
alias tree 'eza --tree -I ".git"'
alias grep rg

source (dirname (status filename))/claude.fish

# nix aliases
alias nb "sudo nixos-rebuild switch --flake git+file://$HOME/nixconf?submodules=1"
alias fastfetch 'nix run nixpkgs#fastfetch -- --logo NixOS --logo-color-1 "#FF0018" --logo-color-2 "#FF8C00" --logo-color-3 "#FFFF41" --logo-color-4 "#008018" --logo-color-5 "#0000F9" --logo-color-6 "#86007D"'

direnv hook fish | source

function ns
    NIXPKGS_ALLOW_UNFREE=1 nix shell --impure nixpkgs#{ $argv }
end

function nr
    NIXPKGS_ALLOW_UNFREE=1 nix run --impure nixpkgs#$argv[1] -- $argv[2..]
end

function __nr_packages
    set -l query (commandline -ct)
    test -n "$query" || return
    nix search nixpkgs $query 2>/dev/null \
        | sed 's/\x1b\[[0-9;]*m//g' \
        | awk '/^\* /{split($2,a,".");n=a[length(a)]} /^  /{if(n){print n"\t"substr($0,3);n=""}}'
end
complete -c nr -f -a '(__nr_packages)'
complete -c ns -f -a '(__nr_packages)'

# function fish_command_not_found
#     set -l cmd $argv[1]
#     set -l args $argv[2..-1]
#     if not NIXPKGS_ALLOW_UNFREE=1 nix run --impure nixpkgs#$cmd -- $args
#         echo "fish: Unknown command: $cmd"
#     end
# end
