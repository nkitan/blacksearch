#!/usr/bin/env bash
# Install a `blacksearch` shell alias backed by the local pacman database.
# Run it (not source it):  ./scripts/blacksearch.sh [--help]

usage() {
    cat <<'EOF'
Usage: blacksearch.sh [--help]

Detects whether your shell is zsh or bash, asks you to confirm, then
installs a `blacksearch` alias in your ~/.zshrc or ~/.bashrc:

    blacksearch QUERY

which lists matching BlackArch tools from `pacman -Sgg`.

Options:
  -h, --help    Show this help and exit (nothing is installed)

Restart your shell (or source your rc file) afterwards to use the alias.
Requires a BlackArch system.
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
fi

# The exact alias line installed into the rc file.
ALIAS_LINE="alias blacksearch=\"sudo pacman -Sgg | grep blackarch | cut -d' ' -f2 | sort -u | grep\""

install_alias() {
    local rc_file="$1"
    touch "$rc_file"

    if grep -qxF "$ALIAS_LINE" "$rc_file"; then
        echo "blacksearch alias already installed in $rc_file"
        return 0
    fi

    # Replace any older blacksearch alias instead of piling up duplicates.
    if grep -q '^alias blacksearch=' "$rc_file"; then
        local tmp_file
        tmp_file="$(mktemp)"
        grep -v '^alias blacksearch=' "$rc_file" > "$tmp_file" || true
        cat "$tmp_file" > "$rc_file"
        rm -f "$tmp_file"
        echo "Replaced existing blacksearch alias in $rc_file"
    fi

    printf '%s\n' "$ALIAS_LINE" >> "$rc_file"
    echo "Installed blacksearch alias in $rc_file"
    echo "Restart your shell (or source $rc_file) to activate it."
}

validor()
{
    local decider=0

    if [ -n "$("$SHELL" -c 'echo $ZSH_VERSION')" ]; then          # Check sh version
        # assume Zsh
        echo "ZSH Detected! Confirm? [y/N]"
        read -r choice
        if [[ "$choice" == 'y' || "$choice" == 'Y' ]]; then
            decider=1
        fi
    elif [ -n "$("$SHELL" -c 'echo $BASH_VERSION')" ]; then
        # assume Bash
        echo "Bash Detected! Confirm? [y/N]"
        read -r choice
        if [[ "$choice" == 'y' || "$choice" == 'Y' ]]; then
            decider=2
        fi
    else
        # assume something else
        echo "Unknown SHELL!!! try contacting https://github.com/nkitan "      # you can try adding your own sh's, feel free.
        return 1
    fi

    # Validation Complete. Proceed to action.
    # Note: sourcing the rc file here would only affect this script's own
    # subshell, not your interactive shell, so we just tell you to do it.
    if [ "$decider" == '1' ]; then
        install_alias "$HOME/.zshrc"    # append alias to zshrc file
    elif [ "$decider" == '2' ]; then
        install_alias "$HOME/.bashrc"   # append alias to bashrc file
    else
        echo "Not confirmed; nothing installed."
    fi
}

validor
