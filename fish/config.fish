if status --is-interactive; and type -q fastfetch
    fastfetch
end

set -l config_home "$HOME/.config"
if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
    set config_home "$XDG_CONFIG_HOME"
end

if test -f "$config_home/fish/config.local.fish"
    source "$config_home/fish/config.local.fish"
end

# set PATH so it includes user and tool-specific bin directories
fish_add_path "$HOME/.local/bin" "$HOME/.pixi/bin" "$HOME/.cargo/bin" "$HOME/.juliaup/bin" /usr/local/sbin

if type -q conda
    conda shell.fish hook | source
end

if type -q micromamba
    micromamba shell hook --shell fish | source
end
