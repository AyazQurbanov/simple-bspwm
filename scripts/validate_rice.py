#!/usr/bin/env python3
r"""Static & security validator for the EndeavourOS bspwm minimalist rice repository.

Checks:
1. LF line endings (no CRLF) on shell scripts and Linux config files.
2. Valid `#!...` shebang on executable scripts (`install.sh`, `bspwmrc`, `launch.sh`, `.local/bin/*`).
3. No deprecated picom v12 options in `picom*.conf`.
4. Strict 0px corner-radius / border-radius / polybar radius enforcement.
5. Balanced `{{ ... }}` Jinja placeholders in `wallust/templates/*`.
6. No legacy wallust v2 `[[entry]]` syntax + template source existence in `wallust.toml`.
7. No accidental Windows drive paths (`C:\...`) inside Linux configs or scripts.
8. WCAG AA (>= 4.5:1) contrast verification for `default-purple.json`.
9. Secret & token leak scan across repository text files.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

LF_EXTS = {
    ".sh",
    ".ini",
    ".conf",
    ".rasi",
    ".toml",
    ".css",
    ".theme",
    ".json",
    ".jsonc",
    ".desktop",
    ".txt",
}
LF_NAMES = {"bspwmrc", "sxhkdrc", "dunstrc", "Xresources", ".Xresources"}

DEPRECATED_PICOM = (
    "experimental-backends",
    "glx-no-stencil",
    "glx-no-rebind-pixmap",
    "glx-fshader-win",
    "glx-swap-method",
    "glx-use-gpushader4",
    "menu-opacity",
    "vsync-aggressive",
    "respect-prop-shadow",
    "sw-opti",
    "clear-shadow",
    "resize-damage",
)

RADIUS_RE = re.compile(
    r"^\s*(?:corner-radius|corner_radius|border-radius|radius)\s*[:=]\s*([^;!\n#]+)",
    re.IGNORECASE,
)
SKIP_DIRS = {".git", ".agents", "__pycache__", "node_modules", "wallpapers", "preview"}
WIN_PATH_RE = re.compile(r"\b[A-Za-z]:\\")
SECRET_PATTERNS = (
    ("GH_TOKEN", re.compile(r"(?:ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9_]{20,}|github_pat_[A-Za-z0-9_]{20,}")),
    ("PRIVATE_KEY", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("API_KEY", re.compile(r"(?:AIza[0-9A-Za-z\-_]{35}|sk-[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|xox[baprs]-[A-Za-z0-9-]+)")),
)


def rel_luminance(hex_color: str) -> float:
    c = hex_color.lstrip("#")
    rgb = [int(c[i : i + 2], 16) / 255.0 for i in (0, 2, 4)]
    lin = [v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4 for v in rgb]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


def contrast_ratio(a: str, b: str) -> float:
    l1, l2 = sorted([rel_luminance(a), rel_luminance(b)], reverse=True)
    return (l1 + 0.05) / (l2 + 0.05)


def is_zero_radius(raw_value: str) -> bool:
    cleaned = raw_value.strip().strip('"').strip("'").lower()
    if cleaned in {"none", "inherit", "initial"}:
        return True
    parts = cleaned.split()
    for part in parts:
        num = re.match(r"^([0-9]+(?:\.[0-9]+)?)(?:px|pt|em|rem|%)?$", part)
        if not num or float(num.group(1)) != 0.0:
            return False
    return bool(parts)


def iter_files(root: Path):
    for p in sorted(root.rglob("*")):
        if not p.is_file():
            continue
        if any(part in SKIP_DIRS for part in p.relative_to(root).parts):
            continue
        yield p


def main() -> int:
    root = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path.cwd().resolve()
    if not root.exists():
        print(f"FAIL: root does not exist: {root}")
        return 1

    errors: list[str] = []
    warnings: list[str] = []
    checked_files = 0

    for path in iter_files(root):
        rel = path.relative_to(root).as_posix()
        parts = path.parts
        in_local_bin = ".local" in parts and "bin" in parts
        is_script = (
            path.suffix == ".sh"
            or path.name in {"bspwmrc", "install.sh"}
            or in_local_bin
        )
        check_lf = is_script or path.suffix in LF_EXTS or path.name in LF_NAMES

        if not check_lf and "wallust/templates/" not in rel:
            continue

        raw = path.read_bytes()
        checked_files += 1

        if b"\r" in raw:
            errors.append(f"[CRLF] {rel}: contains CR (\\r) line endings; convert to LF")

        try:
            text = raw.decode("utf-8")
        except UnicodeDecodeError as exc:
            errors.append(f"[UTF8] {rel}: invalid UTF-8 ({exc})")
            continue

        # Secret / token leak check
        for lineno, line in enumerate(text.splitlines(), 1):
            for tag, pat in SECRET_PATTERNS:
                if pat.search(line):
                    errors.append(f"[SECRET:{tag}] {rel}:{lineno}: potential credential/token detected")

        # Shebang check on scripts
        if is_script:
            first_line = text.splitlines()[0] if text.splitlines() else ""
            if not first_line.startswith("#!"):
                errors.append(f"[SHEBANG] {rel}: missing #! shebang on line 1")

        # Picom v12 deprecated option checks
        if "picom" in path.name and path.suffix == ".conf":
            for lineno, line in enumerate(text.splitlines(), 1):
                stripped = line.strip()
                if not stripped or stripped.startswith("#"):
                    continue
                for opt in DEPRECATED_PICOM:
                    if re.search(rf"\b{re.escape(opt)}\b", stripped):
                        errors.append(
                            f"[PICOM-V12] {rel}:{lineno}: deprecated/removed option '{opt}'"
                        )

        # Strict 0px corner-radius check
        if (
            ("picom" in path.name and path.suffix == ".conf")
            or path.suffix in {".rasi", ".css"}
            or path.name.startswith("dunstrc")
            or ("polybar/" in rel and path.suffix == ".ini")
        ):
            for lineno, line in enumerate(text.splitlines(), 1):
                stripped = line.strip()
                if not stripped or stripped.startswith(("#", "//", "/*", "*")):
                    continue
                m = RADIUS_RE.match(stripped)
                if m and not is_zero_radius(m.group(1)):
                    errors.append(
                        f"[RADIUS] {rel}:{lineno}: non-zero radius '{m.group(1).strip()}' (must be 0)"
                    )

        # Wallust template placeholder checks
        if "wallust/templates/" in rel:
            opens = text.count("{{")
            closes = text.count("}}")
            if opens != closes:
                errors.append(
                    f"[JINJA] {rel}: unbalanced placeholders ({{{{={opens}, }}}}}}={closes})"
                )

        # Wallust config checks
        if path.name == "wallust.toml":
            if re.search(r"^\s*\[\[entry\]\]", text, re.MULTILINE):
                errors.append(
                    f"[WALLUST] {rel}: legacy v2 [[entry]] syntax found; use v3 [templates]"
                )
            templates_dir = path.parent / "templates"
            for lineno, line in enumerate(text.splitlines(), 1):
                stripped = line.strip()
                if stripped.startswith("#"):
                    continue
                for m in re.finditer(r'(?:template|src)\s*=\s*["\']([^"\']+)["\']', stripped):
                    tpl_name = m.group(1)
                    if not (templates_dir / tpl_name).exists():
                        errors.append(
                            f"[WALLUST-TPL] {rel}:{lineno}: template '{tpl_name}' not found in {templates_dir.relative_to(root).as_posix()}"
                        )

        # Accidental Windows path check inside Linux files
        if rel.startswith("dotfiles/") or path.name == "install.sh" or rel.startswith("grub/"):
            for lineno, line in enumerate(text.splitlines(), 1):
                if WIN_PATH_RE.search(line):
                    errors.append(
                        f"[WIN-PATH] {rel}:{lineno}: Windows drive path leaked into Linux config/script"
                    )

        # Fallback palette contrast check
        if path.name == "default-purple.json":
            try:
                data = json.loads(text)
                special = data.get("special", {})
                colors = data.get("colors", {})
                bg = special.get("background")
                fg = special.get("foreground")
                if not bg or not fg:
                    errors.append(f"[PALETTE] {rel}: missing special.background or special.foreground")
                else:
                    fg_cr = contrast_ratio(fg, bg)
                    if fg_cr < 7.0:
                        warnings.append(
                            f"[CONTRAST] {rel}: foreground {fg} vs background {bg} is {fg_cr:.2f}:1 (< 7:1)"
                        )
                    for key in [
                        "color1", "color2", "color3", "color4", "color5", "color6",
                        "color8", "color9", "color10", "color11", "color12", "color13",
                        "color14", "color15",
                    ]:
                        if key not in colors:
                            errors.append(f"[PALETTE] {rel}: missing colors.{key}")
                            continue
                        ratio = contrast_ratio(colors[key], bg)
                        if ratio < 4.5:
                            errors.append(
                                f"[CONTRAST] {rel}: {key} ({colors[key]}) vs background ({bg}) is {ratio:.2f}:1 (< 4.5:1 AA)"
                            )
                    for accent_key in ("color5", "color6", "color1"):
                        if accent_key in colors:
                            on_acc = contrast_ratio(bg, colors[accent_key])
                            if on_acc < 4.5:
                                errors.append(
                                    f"[CONTRAST] {rel}: dark text ({bg}) on {accent_key} ({colors[accent_key]}) is {on_acc:.2f}:1 (< 4.5:1 AA)"
                                )
            except json.JSONDecodeError as exc:
                errors.append(f"[JSON] {rel}: invalid JSON ({exc})")

    print(f"Scanned {checked_files} file(s) under {root}")
    for w in warnings:
        print(f"WARN: {w}")
    for e in errors:
        print(f"ERROR: {e}")

    if errors:
        print(f"FAIL: {len(errors)} error(s), {len(warnings)} warning(s)")
        return 1
    print(f"PASS: 0 errors, {len(warnings)} warning(s)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
