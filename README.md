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

## Synkaeon 17 (`cnb` / Android 17 QPR2) Build Guide

This branch (`synkaeon-17`) is configured for **Synkaeon 17 (`cnb`, `cp4a` / LineageOS 24.2)** with:
- Prebuilt Linux 5.15 kernel (`device_xiaomi_sapphire-kernel` @ `lineage-24.0`)
- Native Pico GApps (`WITH_GMS := true`, `TARGET_USES_PICO_GAPPS := true`)
- MiuiCamera, Dolby Atmos, XiaomiParts (`ClearSpeaker`, `Saturation`, `ThermalProfiles`)
- Bluetooth A2DP Software Audio fix and Android 17 QPR2 compatibility fixes

### 1. Initialize and sync sources

```bash
mkdir -p ~/synkaeon17 && cd ~/synkaeon17
repo init -u https://github.com/Synkaeon/manifest -b cnb --git-lfs
mkdir -p .repo/local_manifests
curl -fsSL https://raw.githubusercontent.com/Gamehacker271/device_xiaomi_sapphire/synkaeon-17/local_manifests/sapphire.xml -o .repo/local_manifests/sapphire.xml
repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags
```

### 2. Apply Android 17 QPR2 external patches

```bash
bash device/xiaomi/sapphire/patches/apply_a17_qpr2.sh
```

> Re-run this script after any future `repo sync` that updates `hardware/qcom-caf/sm6225/*`, `hardware/xiaomi`, or `hardware/dolby`.

### 3. Build (`user`)

```bash
. build/envsetup.sh
lunch lineage_sapphire-cp4a-user
m synk
```

### Optional: Private signing keys (`release-keys`)

For `Unofficial` builds, Synkaeon compiles out of the box using test keys. If you want `release-keys` inline signing, clone [`Synkaeon/vendor_synkaeon-priv_keys-template`](https://github.com/Synkaeon/vendor_synkaeon-priv_keys-template) into `vendor/synkaeon-priv/keys` and generate your keys before running `m synk`.
