#!/usr/bin/env bash
# Safe, idempotent installer for EndeavourOS minimalist bspwm rice
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
DOTFILES_DIR="$SCRIPT_DIR/dotfiles"
PKG_FILE="$SCRIPT_DIR/packages.txt"
AUR_FILE="$SCRIPT_DIR/aur-packages.txt"

DRY_RUN=0
LINK_MODE=0
INSTALL_PKGS=0
RESTORE_DEFAULT=0

TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.config-backup-$TIMESTAMP"
BACKUP_USED=0

usage() {
    cat <<'EOF'
Usage: bash install.sh [OPTIONS]

Options:
  --dry-run           Preview all actions without modifying $HOME
  --link              Deploy dotfiles as symlinks instead of copies
  --install-pkgs      Install packages.txt (pacman) and aur-packages.txt (yay)
                      Opt-in only; never runs full system upgrade (pacman -Syu)
  --restore-default   Apply curated default-purple theme after deployment
  -h, --help          Show this help message
EOF
}

log() {
    printf '[install] %s\n' "$*"
}

warn() {
    printf '[install][warn] %s\n' "$*" >&2
}

run_cmd() {
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '[dry-run]'
        printf ' %q' "$@"
        printf '\n'
    else
        "$@"
    fi
}

parse_args() {
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --dry-run)
                DRY_RUN=1
                ;;
            --link)
                LINK_MODE=1
                ;;
            --install-pkgs)
                INSTALL_PKGS=1
                ;;
            --restore-default)
                RESTORE_DEFAULT=1
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                echo "Unknown option: $1" >&2
                usage >&2
                exit 1
                ;;
        esac
        shift
    done
}

read_pkg_list() {
    local file="$1"
    awk '!/^[[:space:]]*(#|$)/ { print $1 }' "$file"
}

install_packages() {
    if [ -f "$PKG_FILE" ]; then
        mapfile -t pkgs < <(read_pkg_list "$PKG_FILE")
        if [ "${#pkgs[@]}" -gt 0 ]; then
            if command -v pacman >/dev/null 2>&1; then
                log "Installing official packages via pacman (--needed)..."
                run_cmd sudo pacman -S --needed "${pkgs[@]}"
            else
                warn "pacman not found; skipping packages.txt"
            fi
        fi
    fi

    if [ -f "$AUR_FILE" ]; then
        mapfile -t aur_pkgs < <(read_pkg_list "$AUR_FILE")
        if [ "${#aur_pkgs[@]}" -gt 0 ]; then
            if command -v yay >/dev/null 2>&1; then
                log "Installing AUR packages via yay (--needed)..."
                run_cmd yay -S --needed "${aur_pkgs[@]}"
            else
                warn "yay not found; install AUR packages manually: ${aur_pkgs[*]}"
            fi
        fi
    fi
}

check_dependencies() {
    local missing=()
    local cmd
    for cmd in bspwm sxhkd polybar rofi dunst picom feh kitty wallust; do
        command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
    done

    if [ "${#missing[@]}" -gt 0 ]; then
        warn "Missing commands (install on EndeavourOS before login): ${missing[*]}"
        log "Official pkgs: sudo pacman -S --needed \$(grep -vE '^\\s*(#|$)' packages.txt)"
        log "AUR pkgs:      yay -S --needed \$(grep -vE '^\\s*(#|$)' aur-packages.txt)"
    fi
}

ensure_directories() {
    local dirs=(
        "$HOME/.cache/rice"
        "$HOME/Pictures/Wallpapers"
        "$HOME/Pictures/Screenshots"
        "$HOME/.local/bin"
        "$HOME/.config/bspwm"
        "$HOME/.config/sxhkd"
        "$HOME/.config/polybar"
        "$HOME/.config/picom"
        "$HOME/.config/rofi"
        "$HOME/.config/dunst"
        "$HOME/.config/kitty"
        "$HOME/.config/gtk-3.0"
        "$HOME/.config/gtk-4.0"
        "$HOME/.config/wallust/themes"
        "$HOME/.config/wallust/templates"
        "$HOME/.config/fastfetch"
        "$HOME/.config/cmus"
    )
    local d
    for d in "${dirs[@]}"; do
        run_cmd mkdir -p "$d"
    done
}

backup_existing() {
    local dst="$1"
    local rel="$2"
    local backup_target="$BACKUP_DIR/$rel"
    run_cmd mkdir -p "$(dirname "$backup_target")"
    run_cmd mv "$dst" "$backup_target"
    BACKUP_USED=1
}

deploy_file() {
    local src="$1"
    local rel="${src#"$DOTFILES_DIR"/}"
    local dst="$HOME/$rel"

    run_cmd mkdir -p "$(dirname "$dst")"

    if [ "$LINK_MODE" -eq 1 ]; then
        if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
            log "ok (link): ~/$rel"
            return 0
        fi
        if [ -e "$dst" ] || [ -L "$dst" ]; then
            log "backup: ~/$rel -> $BACKUP_DIR/$rel"
            backup_existing "$dst" "$rel"
        fi
        log "link: ~/$rel -> $src"
        run_cmd ln -s "$src" "$dst"
    else
        if [ -f "$dst" ] && [ ! -L "$dst" ] && cmp -s "$src" "$dst"; then
            log "ok (unchanged): ~/$rel"
            return 0
        fi
        if [ -e "$dst" ] || [ -L "$dst" ]; then
            log "backup: ~/$rel -> $BACKUP_DIR/$rel"
            backup_existing "$dst" "$rel"
        fi
        log "copy: ~/$rel"
        run_cmd cp -p "$src" "$dst"
    fi
}

deploy_dotfiles() {
    if [ ! -d "$DOTFILES_DIR" ]; then
        echo "Error: dotfiles directory not found at $DOTFILES_DIR" >&2
        exit 1
    fi

    local file
    while IFS= read -r -d '' file; do
        deploy_file "$file"
    done < <(find "$DOTFILES_DIR" -type f -print0 | sort -z)
}

set_executable_bits() {
    local scripts=(
        "$HOME/.config/bspwm/bspwmrc"
        "$HOME/.config/polybar/launch.sh"
        "$HOME/.local/bin/set-wall"
        "$HOME/.local/bin/apply-theme"
        "$HOME/.local/bin/power-menu"
        "$HOME/.local/bin/lock-screen"
    )
    local s
    for s in "${scripts[@]}"; do
        if [ "$DRY_RUN" -eq 1 ] || [ -e "$s" ]; then
            run_cmd chmod +x "$s"
        fi
    done
}

seed_fallback_cache() {
    local cache_file="$HOME/.cache/rice/colors.sh"
    if [ -f "$cache_file" ] && [ "$RESTORE_DEFAULT" -eq 0 ]; then
        return 0
    fi

    if [ "$DRY_RUN" -eq 1 ]; then
        log "[dry-run] seed fallback $cache_file (default-purple)"
        return 0
    fi

    cat > "$cache_file" <<'EOF'
#!/usr/bin/env bash
# Fallback default-purple cache (overwritten on first wallust run)
BG='#1b1924'
SURFACE='#23202e'
SURFACE_HI='#2d293b'
BORDER_DIM='#373247'
FG='#d8d2e1'
CURSOR='#c8b2dc'
MUTED='#8f87a0'
ACCENT='#b39bc8'
ACCENT_ALT='#8ebbc4'
URGENT='#c48292'
OK='#8fb39d'
WARN='#d6be96'
COLOR0='#1b1924'
COLOR1='#c48292'
COLOR2='#8fb39d'
COLOR3='#d6be96'
COLOR4='#8ba4c9'
COLOR5='#b39bc8'
COLOR6='#8ebbc4'
COLOR7='#d8d2e1'
COLOR8='#8f87a0'
COLOR9='#d498a7'
COLOR10='#a5c7b2'
COLOR11='#e3cfa8'
COLOR12='#a3badb'
COLOR13='#c8b2dc'
COLOR14='#a8d0d8'
COLOR15='#ede8f2'
EOF
}

initialize_theme() {
    local default_json="$HOME/.config/wallust/themes/default-purple.json"

    if command -v wallust >/dev/null 2>&1; then
        if [ "$RESTORE_DEFAULT" -eq 1 ] && [ -n "${DISPLAY:-}" ] && [ -x "$HOME/.local/bin/set-wall" ]; then
            log "Applying default-purple theme (live X11)..."
            run_cmd "$HOME/.local/bin/set-wall" --default-purple
        else
            log "Generating initial templates via wallust cs (default-purple)..."
            run_cmd wallust -q cs "$default_json"
        fi
    else
        log "wallust not installed yet; keeping shipped pre-rendered default-purple configs."
        seed_fallback_cache
    fi
}

main() {
    parse_args "$@"

    [ "$DRY_RUN" -eq 1 ] && log "DRY-RUN mode enabled — no changes will be made."

    if [ "$INSTALL_PKGS" -eq 1 ]; then
        install_packages
    else
        check_dependencies
    fi

    ensure_directories
    deploy_dotfiles
    set_executable_bits
    initialize_theme

    if [ "$BACKUP_USED" -eq 1 ]; then
        log "Previous files backed up to: $BACKUP_DIR"
        log "Rollback command: cp -a \"$BACKUP_DIR/.\" \"\$HOME/\""
    fi

    log "Done. Select the 'bspwm' X11 session in LightDM/SDDM to launch."
}

main "$@"
