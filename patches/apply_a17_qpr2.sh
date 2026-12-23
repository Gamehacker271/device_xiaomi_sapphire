#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f "build/envsetup.sh" ]]; then
    echo "[ERROR] Ejecuta este script desde la raiz del arbol AOSP (donde esta build/envsetup.sh)." >&2
    exit 1
fi

python3 - <<'EOF'
import re
import sys
from pathlib import Path

errors = []


def ensure_file(rel_path: str) -> Path | None:
    p = Path(rel_path)
    if not p.is_file():
        print(f"[ERROR] Archivo no encontrado: {rel_path}", file=sys.stderr)
        errors.append(rel_path)
        return None
    return p


def add_include_after(rel_path: str, include_line: str, anchor_line: str, fallback_top: bool = False) -> None:
    p = ensure_file(rel_path)
    if p is None:
        return
    text = p.read_text(encoding="utf-8")
    if include_line in text:
        print(f"[OK] already patched: {rel_path}")
        return
    newline = "\r\n" if "\r\n" in text else "\n"
    if anchor_line in text:
        updated = text.replace(anchor_line, f"{anchor_line}{newline}{include_line}", 1)
    elif fallback_top:
        updated = f"{include_line}{newline}{text}"
    else:
        print(f"[ERROR] No se encontro '{anchor_line}' en {rel_path}", file=sys.stderr)
        errors.append(rel_path)
        return
    p.write_text(updated, encoding="utf-8")
    print(f"[PATCHED] {rel_path}")


# 1. C++23 / libc++ missing standard headers
add_include_after(
    "hardware/qcom-caf/sm6225/audio/primary-hal/hal/AudioStream.h",
    "#include <memory>",
    "#include <set>",
)
add_include_after(
    "hardware/qcom-caf/sm6225/audio/pal/ipc/HwBinders/pal_ipc_client/src/pal_client_wrapper.cpp",
    "#include <mutex>",
    "#include <log/log.h>",
)
add_include_after(
    "hardware/qcom-caf/sm6225/display/services/config/src/device_impl.h",
    "#include <mutex>",
    "#include <map>",
)
add_include_after(
    "hardware/qcom-caf/sm6225/data-ipa-cfg-mgr/ipacm/inc/IPACM_OffloadManager.h",
    "#include <vector>",
    "#include <list>",
)
add_include_after(
    "hardware/xiaomi/aidl/fingerprint/Session.cpp",
    "#include <functional>",
    "#include <thread>",
    fallback_top=True,
)

# 2. Material 3 API changes in hardware/dolby/LunarisDolby
nav_path = "hardware/dolby/LunarisDolby/src/org/lunaris/dolby/ui/components/FloatingNavToolbar.kt"
p_nav = ensure_file(nav_path)
if p_nav is not None:
    text = p_nav.read_text(encoding="utf-8")
    pattern = re.compile(
        r"^[ \t]*shapes\s*=\s*ToggleButtonDefaults\.shapes\([^)]*\),[ \t]*\r?\n",
        re.MULTILINE | re.DOTALL,
    )
    updated, count = pattern.subn("", text, count=1)
    if count > 0:
        p_nav.write_text(updated, encoding="utf-8")
        print(f"[PATCHED] {nav_path}")
    elif "ToggleButtonDefaults.shapes" not in text:
        print(f"[OK] already patched: {nav_path}")
    else:
        print(f"[ERROR] No se pudo parchear ToggleButtonDefaults.shapes en {nav_path}", file=sys.stderr)
        errors.append(nav_path)

eq_path = "hardware/dolby/LunarisDolby/src/org/lunaris/dolby/ui/screens/ModernEqualizerScreen.kt"
p_eq = ensure_file(eq_path)
if p_eq is not None:
    text = p_eq.read_text(encoding="utf-8")
    old_anchor = ".menuAnchor(),"
    new_anchor = ".menuAnchor(ExposedDropdownMenuAnchorType.PrimaryNotEditable),"
    if old_anchor in text:
        p_eq.write_text(text.replace(old_anchor, new_anchor, 1), encoding="utf-8")
        print(f"[PATCHED] {eq_path}")
    elif new_anchor in text:
        print(f"[OK] already patched: {eq_path}")
    else:
        print(f"[ERROR] No se encontro .menuAnchor() en {eq_path}", file=sys.stderr)
        errors.append(eq_path)

if errors:
    print(f"[FAIL] {len(errors)} archivo(s) fallaron: {', '.join(errors)}", file=sys.stderr)
    sys.exit(1)

print("[DONE] Todos los parches de Android 17 QPR2 estan aplicados.")
EOF
