# Wird von vendor/lineage/config/common.mk automatisch eingebunden (inherit-product-if-exists).
#
# adb-Schlüssel des Entwicklungsrechners: adb funktioniert damit schon während des Starts,
# ohne Bestätigung auf dem Bildschirm (wichtig bei Bootschleifen).
# build.sh kopiert local/adbkey.pub nach vendor/extra/adbkey.pub, wenn vorhanden.
# Android übernimmt PRODUCT_ADB_KEYS nur in userdebug/eng-Builds.
ifneq ($(wildcard vendor/extra/adbkey.pub),)
PRODUCT_ADB_KEYS := vendor/extra/adbkey.pub
endif
