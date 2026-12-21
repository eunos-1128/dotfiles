if status --is-interactive
   fastfetch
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

# Windsurf
if test -d "$HOME/.codeium/windsurf/bin"
    fish_add_path "$HOME/.codeium/windsurf/bin"
end

# Volta
if test -d "$HOME/.volta/bin"
    set -gx VOLTA_HOME "$HOME/.volta"
    fish_add_path "$VOLTA_HOME/bin"
end

# pnpm
if test -n "$PNPM_HOME"
    fish_add_path "$PNPM_HOME"
else if test -d "$HOME/.local/share/pnpm"
    set -gx PNPM_HOME "$HOME/.local/share/pnpm"
    fish_add_path "$PNPM_HOME"
else if test -d "$HOME/Library/pnpm"
    set -gx PNPM_HOME "$HOME/Library/pnpm"
    fish_add_path "$PNPM_HOME"
end

# perl local::lib
eval (perl -I$HOME/.perl5/lib/perl5 -Mlocal::lib=$HOME/.perl5)
set -x PERL_MM_OPT "INSTALL_BASE=$HOME/.perl5"
set -x PERL_MB_OPT "--install_base $HOME/.perl5"
set -x PERL5LIB "$HOME/.perl5/lib/perl5:$PERL5LIB"
set -x PATH "$HOME/.perl5/bin:$PATH"
