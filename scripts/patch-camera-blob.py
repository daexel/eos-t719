#!/usr/bin/env python3
"""Patcht camera.vendor.msm8952.so für Android 13 (Kamera-Fix, Teil 2).

Die Funktion bei 0x3aea0 (alter IQService-Binder-Helfer aus Android 7) legt zwei
android::Parcel-Objekte auf den Stack. Unter Android 13 ist Parcel größer, der
Stack-Canary wird überschrieben und die Kamera stürzt beim Öffnen ab.
Der Patch ersetzt den Funktionsanfang durch "movs r0, #0; bx lr" (00 20 70 47).

Quelle: https://github.com/retiredtab/msm8976-common/issues/1

Aufruf: patch-camera-blob.py <pfad/zu/camera.vendor.msm8952.so>
"""
import sys

ORIG = bytes.fromhex("2de9f04f9fb0384d0df10808814640467d442d688a4603ac")
PATCHED = bytes.fromhex("002070479fb0384d0df10808814640467d442d688a4603ac")


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    path = sys.argv[1]
    data = open(path, "rb").read()
    if data.count(PATCHED) == 1 and ORIG not in data:
        print(f"{path}: bereits gepatcht")
        return 0
    n = data.count(ORIG)
    if n != 1:
        print(f"{path}: Signatur {n}x gefunden, erwartet 1x. Nicht gepatcht.", file=sys.stderr)
        return 1
    offset = data.find(ORIG)
    open(path, "wb").write(data.replace(ORIG, PATCHED, 1))
    print(f"{path}: gepatcht bei Offset {offset:#x}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
