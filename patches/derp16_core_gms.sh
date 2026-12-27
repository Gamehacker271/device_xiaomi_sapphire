#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f "build/envsetup.sh" || ! -f "vendor/gms/common/common-vendor.mk" ]]; then
    echo "[ERROR] Ejecuta este script desde la raiz del arbol DerpFest 16.2 (donde estan build/envsetup.sh y vendor/gms/common/common-vendor.mk)." >&2
    exit 1
fi

python3 - <<'EOF'
import re
from pathlib import Path

mk_path = Path("vendor/gms/common/common-vendor.mk")
text = mk_path.read_text(encoding="utf-8")
newline = "\r\n" if "\r\n" in text else "\n"
lines = text.splitlines()

# Exact package names or prefixes to remove from PRODUCT_PACKAGES
# Keeps Core GMS/Play Store/GSF/SetupWizard/Restore/Sync/WebView/Carrier + GoogleDialer + GoogleContacts
REMOVE_PACKAGES = (
    "Chrome-Stub",
    "Photos",
    "Velvet",
    "GeminiShell",
    "AICorePrebuilt",
    "DevicePersonalizationPrebuiltPixel",
    "PrebuiltPixelCoreServices",
    "WeatherPixelPrebuilt",
    "WellbeingPrebuilt",
    "SafetyHubPrebuilt",
    "arcore",
    "AndroidAutoStubPrebuilt",
    "FilesPrebuilt",
    "CalculatorGooglePrebuilt",
    "CalendarGooglePrebuilt",
    "PrebuiltDeskClockGoogle",
    "LatinIMEGooglePrebuilt",
    "PrebuiltBugle",
    "GoogleTTS",
    "LocationHistoryPrebuilt",
    "MarkupGoogle",
    "NgaResources",
    "RelationshipsPrebuilt",
    "ScribePrebuilt",
    "SoundAmplifierPrebuilt",
    "SoundPickerPrebuilt",
    "SwitchAccessPrebuilt",
    "talkback",
    "AccessibilityMenu",
    "Flipendo",
)

REMOVE_COPY_PREFIXES = (
    "vendor/gms/common/proprietary/product/app/Chrome/Chrome.apk.gz:",
)


def should_remove_package(pkg: str) -> bool:
    for entry in REMOVE_PACKAGES:
        if pkg == entry or pkg.startswith(entry):
            # Guard against accidental prefix collision (e.g., none in current list, kept strict for clarity)
            return True
    return False


out_lines = []
removed = []
i = 0
n = len(lines)

while i < n:
    line = lines[i]
    # Detect multi-line PRODUCT_PACKAGES / PRODUCT_COPY_FILES assignment block
    m_hdr = re.match(r"^(PRODUCT_PACKAGES|PRODUCT_COPY_FILES)\s*\+=\s*\\\s*$", line)
    if not m_hdr:
        out_lines.append(line)
        i += 1
        continue

    block_type = m_hdr.group(1)
    header = line
    items = []
    i += 1
    while i < n:
        cur = lines[i]
        has_cont = cur.rstrip().endswith("\\")
        stripped = cur.strip().rstrip("\\").strip()
        if not stripped:
            break
        items.append((cur, stripped))
        i += 1
        if not has_cont:
            break

    kept = []
    for raw_line, token in items:
        if block_type == "PRODUCT_PACKAGES" and should_remove_package(token):
            removed.append(token)
            continue
        if block_type == "PRODUCT_COPY_FILES" and any(token.startswith(p) for p in REMOVE_COPY_PREFIXES):
            removed.append(token.split(":")[0])
            continue
        kept.append((raw_line, token))

    if not kept:
        # Entire block emptied; drop it cleanly
        continue

    out_lines.append(header)
    for idx, (raw_line, _) in enumerate(kept):
        clean = raw_line.rstrip()
        if idx < len(kept) - 1:
            if not clean.endswith("\\"):
                clean = clean + " \\"
        else:
            if clean.endswith("\\"):
                clean = clean[:-1].rstrip()
        out_lines.append(clean)

if not removed:
    print("[OK] already trimmed: vendor/gms/common/common-vendor.mk")
else:
    mk_path.write_text(newline.join(out_lines) + newline, encoding="utf-8")
    print(f"[TRIMMED] Eliminadas {len(removed)} entradas de vendor/gms/common/common-vendor.mk:")
    for item in removed:
        print(f"  - {item}")
EOF
