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

# perl local::lib
if type -q perl; and test -d "$HOME/.perl5/lib/perl5"
    eval (perl -I$HOME/.perl5/lib/perl5 -Mlocal::lib=$HOME/.perl5)
    set -x PERL_MM_OPT "INSTALL_BASE=$HOME/.perl5"
    set -x PERL_MB_OPT "--install_base $HOME/.perl5"
    set -x PERL5LIB "$HOME/.perl5/lib/perl5:$PERL5LIB"
    set -x PATH "$HOME/.perl5/bin:$PATH"
end
