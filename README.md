Copyright (C) 2024 The LineageOS Project

Device configuration for Xiaomi Redmi Note 13 4G/13 4G NFC
=========================================

The Xiaomi Redmi Note 13 4G/13 4G NFC (codenamed _"sapphire/sapphiren"_) is a mid-range smartphone from Xiaomi.

Redmi Note 13 4G was announced and released in January 2024.

## Device specifications

| Device                  | Xiaomi Redmi Note 13 4G                             |
| :---------------------- | :-------------------------------------------------- |
| SoC                     | Qualcomm SM6225 Snapdragon 685 (6 nm)               |
| CPU                     | 4x2.8 GHz Cortex-A73 & 4x1.9 GHz Cortex-A53         |
| GPU                     | Adreno 610                                          |
| Memory                  | 6GB/8GB RAM (LPDDR4X)                               |
| Storage                 | 128GB/256GB UFS 2.2 flash storage                   |
| Shipped Android version | 13.0 with MIUI 14                                   |
| Battery                 | Non-removable Li-Po 5000 mAh                        |
| Dimensions              | 162.3 x 75.6 x 8 mm                                 |
| Display                 | 1080 x 2400 pixels, 20:9 ratio 6.67" inch           |
| Type                    | AMOLED, 120Hz, 1800 nits (peak)                     |
| NFC                     | Yes ( Redmi Note 13 4G NFC )                        |
| Rear camera 1           | 108 MP, f/1.8, 24mm (wide), 1/1.67", 0.64µm, PDAF   |
| Rear camera 2           | 8 MP, f/2.2, 120˚ (ultrawide)                       |
| Rear camera 3           | 2 MP, f/2.4, (macro)                                |
| Front camera            | 16 MP, f/2.4, (wide)                                |

## Device picture

![Xiaomi Redmi Note 13 4G](https://i02.appmifile.com/282_operator_sg/02/01/2024/3ed59552a4950465a43d4f3f9598d8b4.png?f=webp "Xiaomi Redmi Note 13 4G")

## Build Guide (PixelOS Android 17 QPR2)

- **ROM:** PixelOS (`seventeen-qpr2` / Android 17 QPR2)
- **Kernel:** Prebuilt Linux 5.15 (`device_xiaomi_sapphire-kernel` @ `lineage-24.0`)
- **Vendor:** `vendor_xiaomi_sapphire` @ `lineage-24.0`

### 1. Initialize PixelOS source

```bash
mkdir -p ~/pixelos && cd ~/pixelos
repo init -u https://github.com/PixelOS-AOSP/android_manifest.git -b seventeen-qpr2 --git-lfs
```

### 2. Download local manifest

```bash
mkdir -p .repo/local_manifests
curl -fsSL https://raw.githubusercontent.com/Gamehacker271/device_xiaomi_sapphire/pixelos-17/local_manifests/sapphire.xml -o .repo/local_manifests/sapphire.xml
```

### 3. Sync sources

```bash
repo sync -c --no-clone-bundle --no-tags --optimized-fetch --prune --force-sync -j$(nproc --all)
```

### 4. Apply Android 17 QPR2 patches

```bash
bash device/xiaomi/sapphire/patches/apply_a17_qpr2.sh
```

### 5. Build

```bash
source build/envsetup.sh
breakfast sapphire       # userdebug (or: breakfast sapphire user)
m pixelos
```

### Notes

- Always build from a fresh terminal session without leftover `ANDROID_*` or `OUT` environment variables from another ROM tree.
- Re-run `bash device/xiaomi/sapphire/patches/apply_a17_qpr2.sh` after any `repo sync --force-sync` (the script is idempotent).
- The output ZIP is generated at `out/target/product/sapphire/PixelOS_sapphire-*.zip`.

## Credits

- [The-Angel-Place-Sapphire](https://github.com/The-Angel-Place-Sapphire)
- [SM6225-Android-Playground](https://github.com/SM6225-Android-Playground)
- [PixelOS-AOSP](https://github.com/PixelOS-AOSP)
