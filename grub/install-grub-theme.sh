#!/usr/bin/env bash
# Safe installer for the dark matte simple-bspwm GRUB2 theme (EndeavourOS / Arch)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
THEME_NAME="simple-bspwm"
THEME_SRC="$SCRIPT_DIR/themes/$THEME_NAME"
THEME_DST="/boot/grub/themes/$THEME_NAME"
GRUB_DEFAULT="/etc/default/grub"
GRUB_CFG="/boot/grub/grub.cfg"

DRY_RUN=0
UNINSTALL=0
GFXMODE="1920x1080x32,auto"

usage() {
    cat <<'EOF'
Usage: sudo bash grub/install-grub-theme.sh [OPTIONS]

Options:
  --dry-run             Show all actions without modifying /boot or /etc
  --resolution WxH      Set GRUB_GFXMODE (default: 1920x1080x32,auto)
  --uninstall           Disable theme in /etc/default/grub and rebuild grub.cfg
  -h, --help            Show this help message
EOF
}

log() {
    printf '[grub-theme] %s\n' "$*"
}

warn() {
    printf '[grub-theme][warn] %s\n' "$*" >&2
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
            --uninstall)
                UNINSTALL=1
                ;;
            --resolution)
                shift
                [ "$#" -gt 0 ] || { echo "Missing value for --resolution" >&2; exit 1; }
                GFXMODE="${1}x32,auto"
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

check_environment() {
    if [ "$DRY_RUN" -eq 0 ] && [ "${EUID:-$(id -u)}" -ne 0 ]; then
        echo "Run with sudo: sudo bash grub/install-grub-theme.sh" >&2
        exit 1
    fi

    if [ ! -d "/boot/grub" ] || ! command -v grub-mkconfig >/dev/null 2>&1; then
        warn "GRUB was not detected (/boot/grub or grub-mkconfig missing)."
        if [ -d "/efi/loader" ] || [ -d "/boot/efi/loader" ] || [ -d "/boot/loader" ]; then
            warn "This EndeavourOS system appears to use systemd-boot, not GRUB."
            warn "GRUB themes only apply when GRUB is installed as the bootloader."
        fi
        if [ "$DRY_RUN" -eq 0 ]; then
            exit 1
        fi
    fi

    if [ ! -f "$GRUB_DEFAULT" ] && [ "$DRY_RUN" -eq 0 ]; then
        echo "Missing $GRUB_DEFAULT" >&2
        exit 1
    fi
}

backup_grub_default() {
    local ts backup_path
    ts="$(date +%Y%m%d-%H%M%S)"
    backup_path="${GRUB_DEFAULT}.backup-${ts}"
    log "Backing up $GRUB_DEFAULT -> $backup_path"
    run_cmd cp -p "$GRUB_DEFAULT" "$backup_path"
}

upsert_grub_var() {
    local key="$1"
    local val="$2"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "[dry-run] set ${key}=\"${val}\" in $GRUB_DEFAULT"
        return 0
    fi

    local tmp="${GRUB_DEFAULT}.tmp.$$"
    awk -v k="$key" -v v="$val" '
        BEGIN { replaced = 0 }
        $0 ~ "^[[:space:]]*#?[[:space:]]*" k "=" {
            if (!replaced) {
                print k "=\"" v "\""
                replaced = 1
            }
            next
        }
        { print }
        END {
            if (!replaced) {
                print k "=\"" v "\""
            }
        }
    ' "$GRUB_DEFAULT" > "$tmp"
    mv -f "$tmp" "$GRUB_DEFAULT"
}

comment_grub_var() {
    local key="$1"
    if [ "$DRY_RUN" -eq 1 ]; then
        log "[dry-run] comment out ${key}= in $GRUB_DEFAULT"
        return 0
    fi

    local tmp="${GRUB_DEFAULT}.tmp.$$"
    awk -v k="$key" '
        $0 ~ "^[[:space:]]*" k "=" {
            print "#" $0
            next
        }
        { print }
    ' "$GRUB_DEFAULT" > "$tmp"
    mv -f "$tmp" "$GRUB_DEFAULT"
}

find_mono_ttf() {
    local candidates=(
        "/usr/share/fonts/liberation/LiberationMono-Regular.ttf"
        "/usr/share/fonts/TTF/LiberationMono-Regular.ttf"
        "/usr/share/fonts/IBM-Plex/IBMPlexMono-Regular.ttf"
        "/usr/share/fonts/TTF/IBMPlexMono-Regular.ttf"
        "/usr/share/fonts/TTF/DejaVuSansMono.ttf"
    )
    local f
    for f in "${candidates[@]}"; do
        if [ -r "$f" ]; then
            printf '%s\n' "$f"
            return 0
        fi
    done
    return 1
}

compile_fonts() {
    if ! command -v grub-mkfont >/dev/null 2>&1; then
        warn "grub-mkfont not found; GRUB will fall back to built-in unicode font."
        return 0
    fi

    local ttf=""
    ttf="$(find_mono_ttf || true)"
    if [ -z "$ttf" ]; then
        warn "No Liberation/IBM Plex/DejaVu Mono TTF found; install ttf-liberation for crisp monospace."
        return 0
    fi

    # ASCII + full Cyrillic + dashes + numero sign
    local ranges="0x0020-0x007E,0x0400-0x04FF,0x2010-0x2027,0x2116"
    log "Compiling GRUB .pf2 fonts (16px & 14px, Latin + Cyrillic) from: $ttf"

    if [ "$DRY_RUN" -eq 1 ]; then
        run_cmd grub-mkfont -s 16 -r "$ranges" -o "$THEME_DST/mono-16.pf2" "$ttf"
        run_cmd grub-mkfont -s 14 -r "$ranges" -o "$THEME_DST/mono-14.pf2" "$ttf"
        return 0
    fi

    local out16 out14 name16 name14
    out16="$(grub-mkfont -v -s 16 -r "$ranges" -o "$THEME_DST/mono-16.pf2" "$ttf" 2>&1 || true)"
    out14="$(grub-mkfont -v -s 14 -r "$ranges" -o "$THEME_DST/mono-14.pf2" "$ttf" 2>&1 || true)"

    name16="$(printf '%s\n' "$out16" | awk -F'Font name: ' 'NF>1 { print $2; exit }')"
    name14="$(printf '%s\n' "$out14" | awk -F'Font name: ' 'NF>1 { print $2; exit }')"

    if [ -n "$name16" ] && [ "$name16" != "Liberation Mono Regular 16" ]; then
        log "Binding theme 16px font name -> $name16"
        sed -i "s|Liberation Mono Regular 16|${name16}|g" "$THEME_DST/theme.txt"
    fi
    if [ -n "$name14" ] && [ "$name14" != "Liberation Mono Regular 14" ]; then
        log "Binding theme 14px font name -> $name14"
        sed -i "s|Liberation Mono Regular 14|${name14}|g" "$THEME_DST/theme.txt"
    fi
}

install_theme() {
    if [ ! -f "$THEME_SRC/theme.txt" ]; then
        echo "Theme source not found at $THEME_SRC" >&2
        exit 1
    fi

    log "Deploying theme files to $THEME_DST"
    run_cmd mkdir -p "$THEME_DST"
    local file
    for file in "$THEME_SRC"/*; do
        [ -f "$file" ] || continue
        run_cmd install -m 644 "$file" "$THEME_DST/$(basename "$file")"
    done

    compile_fonts
    backup_grub_default

    # Ensure gfxterm is enabled (disable forced text console if set)
    comment_grub_var "GRUB_TERMINAL_OUTPUT"
    upsert_grub_var "GRUB_GFXMODE" "$GFXMODE"
    upsert_grub_var "GRUB_GFXPAYLOAD_LINUX" "keep"
    upsert_grub_var "GRUB_THEME" "$THEME_DST/theme.txt"

    log "Regenerating $GRUB_CFG..."
    run_cmd grub-mkconfig -o "$GRUB_CFG"
    log "Done. Reboot to see the dark matte GRUB theme."
}

uninstall_theme() {
    backup_grub_default
    comment_grub_var "GRUB_THEME"
    log "Regenerating $GRUB_CFG..."
    run_cmd grub-mkconfig -o "$GRUB_CFG"
    log "Theme disabled in $GRUB_DEFAULT (files in $THEME_DST kept for reference)."
}

main() {
    parse_args "$@"
    [ "$DRY_RUN" -eq 1 ] && log "DRY-RUN mode enabled — no system files will be changed."
    check_environment

    if [ "$UNINSTALL" -eq 1 ]; then
        uninstall_theme
    else
        install_theme
    fi
}

main "$@"
