if status --is-interactive
   fastfetch
end

if test -f "$HOME/.config/fish/config.local.fish"
    source "$HOME/.config/fish/config.local.fish"
end

# set PATH so it includes user and tool-specific bin directories
fish_add_path "$HOME/.local/bin" "$HOME/.pixi/bin" /usr/local/sbin

if type -q conda
    conda shell.fish hook | source
end

if type -q micromamba
    micromamba shell hook --shell fish | source
end

# asdf
if test -f "$HOMEBREW_PREFIX/opt/asdf/libexec/asdf.fish"
    source "$HOMEBREW_PREFIX/opt/asdf/libexec/asdf.fish"
else if test -d "$HOME/.asdf"
    source "$HOME/.asdf/asdf.fish"
end
