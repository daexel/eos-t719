# libbfqio

Copy of the LineageOS 18.1 `libbfqio` (Apache-2.0, The LineageOS Project), taken from
loque036/athene-port-kit `overlay/vendor/athene-local/libbfqio`.

LineageOS 19.1 and later dropped it, but the msm8952 hwcomposer from
`hardware/qcom-caf/msm8952/display` (lineage-18.1-caf-msm8952) still links against it
(`android_set_rt_ioprio` in `libhwcomposer/hwc_vsync.cpp`).
