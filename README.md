# /e/OS-T für das Galaxy Tab S2 8.0 LTE (SM-T719)

Eigener Build von /e/OS (Android 13) für `gts28velte`, mit eigenen Forks der Geräte-Repos,
damit Fehler (zuerst die Kamera) selbst behoben und gebaut werden können.

## Auf einem neuen Rechner bauen

Voraussetzungen:

- Linux (x86_64) mit **Docker**; der eigene Benutzer muss Docker ohne `sudo` nutzen dürfen
  (Gruppe `docker`, danach neu anmelden)
- etwa **300 GB frei** auf einem Dateisystem mit Groß-/Kleinschreibung (ext4, btrfs, xfs; nicht NTFS/exFAT)
- **16 GB RAM** oder mehr, dazu Swap bzw. zram
- `git`

```
git clone https://github.com/daexel/eos-t719.git
cd eos-t719
scripts/build.sh
```

- Der erste Lauf lädt etwa 100 GB Quellcode und baut je nach Rechner 3-8 Stunden.
- Folgende Läufe sind dank ccache und `CLEAN_AFTER_BUILD=false` deutlich schneller.
- Ergebnis: `zips/gts28velte/e-…-UNOFFICIAL-gts28velte.zip`
- Protokoll: `logs/gts28velte/`
- Andere /e/OS-Version: `BRANCH_NAME=v4.4-t scripts/build.sh`
- Build-Daten auf einer anderen Platte: `WORK_DIR=/mnt/gross/eos scripts/build.sh`

Für den Build selbst ist kein GitHub-Login nötig; alle Repos werden öffentlich per HTTPS geholt.

## Repos

| Fork (github.com/daexel/…) | Upstream | Basis-Branch | Pfad im Quellbaum |
|---|---|---|---|
| `android_device_samsung_gts28velte` | Ronnz98 | `lineage-20.0` | `device/samsung/gts28velte` |
| `android_device_samsung_msm8976-common` | Ronnz98 | `lineage-20` | `device/samsung/msm8976-common` |
| `android_kernel_samsung_msm8976` | Ronnz98 | `lineage-16.0` | `kernel/samsung/msm8976` |
| `proprietary_vendor_samsung_msm8976` | retiredtab | `lineage-20` | `vendor/samsung` |
| `android_hardware_samsung` (kein Fork) | LineageOS | `lineage-20` | `hardware/samsung` |

Gebaut wird in jedem Fork der Branch **`t719`** (siehe `local_manifests/t719.xml`).
Die Upstream-Branches bleiben unverändert, damit Updates übernommen werden können.

## Änderungen im Branch `t719`

- **msm8976-common**: Kamera-Fix aus [Ronnz98 PR #1](https://github.com/Ronnz98/android_device_samsung_msm8976-common/pull/1)
  (blob_fixup in `extract-files.sh`); ungültiges Komma in `lineage.dependencies` entfernt
  (sonst bricht `breakfast` ab).
- **vendor**: `msm8976-common/proprietary/lib/hw/camera.vendor.msm8952.so` gepatcht mit
  `scripts/patch-camera-blob.py`. Nötig, weil der Build die Blobs aus diesem Repo kopiert
  und den blob_fixup aus `extract-files.sh` nie ausführt.
- **gts28velte**, **kernel**: unverändert.

Teil 1 des Kamera-Fixes (32-Bit-Kameradienst, `hwbinder` im Manifest) ist schon in
msm8976-common enthalten (Commits `cb95ce8`, `1b9fe8b`).

## Selbst Änderungen machen

Zum Ändern einen Fork klonen, im Branch `t719` committen und pushen. Der nächste Build
holt den neuen Stand automatisch. Pushen braucht Schreibrechte auf die Forks (SSH-Schlüssel
oder Token des Kontos `daexel`).

```
git clone -b t719 git@github.com:daexel/android_device_samsung_msm8976-common.git
cd android_device_samsung_msm8976-common
git remote add upstream https://github.com/Ronnz98/android_device_samsung_msm8976-common.git
# … ändern, committen …
git push origin t719
```

Updates vom Original übernehmen:

```
git fetch upstream
git merge upstream/lineage-20      # bzw. den Basis-Branch aus der Tabelle
git push origin t719
```

## Nach dem Build prüfen (Kamera)

- `/vendor/etc/vintf/manifest.xml`: `android.hardware.camera.provider` mit `<transport>hwbinder</transport>`
- `/vendor/bin/hw/android.hardware.camera.provider@2.4-service` vorhanden
- `/system/lib/hw/camera.vendor.msm8952.so`: bei `0x3aea0` die Bytes `00 20 70 47`
- Auf dem Tablet: `adb shell dumpsys media.camera | grep "Number of camera devices"` → `2`

## Installieren

Zip auf die microSD-Karte kopieren, SHA-1 auf der Karte prüfen, in TWRP installieren,
**ohne Format Data** (Apps und Daten bleiben). Vorher in TWRP ein Backup anlegen.
Der eigene Build ist mit anderen Schlüsseln signiert als der von Ronnz98. Lehnt TWRP oder
das System das Update deshalb ab, ist einmal eine Neuinstallation mit Format Data nötig.

## Hinweise

- Der Build ist inoffiziell und mit Test-Schlüsseln signiert.
- `TARGET_PROCESS_SDK_VERSION_OVERRIDE` in `BoardConfigCommon.mk` wirkt unter LineageOS 20
  nicht mehr (nur bis 18.1 unterstützt).
- SELinux läuft in diesem Gerätebaum auf `permissive`.
