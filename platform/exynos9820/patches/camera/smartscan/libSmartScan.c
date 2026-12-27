/*
 * The crop library of the source firmware calls MLSCDetection(), the scan library
 * of the S10/Note10 has the same function under the name of MLSCTracking().
 *
 * clang --target=aarch64-linux-android30 -shared -nostdlib -fPIC -O2 -fuse-ld=lld \
 *     -Wl,-soname,libSmartScan.camera.samsung.so -Wl,-z,max-page-size=16384 \
 *     libSmartScan.c libS10Detect.camera.samsung.so -o libSmartScan.camera.samsung.so
 */
int MLSCTracking(void *engine, const void *image, float *corners);

__attribute__((visibility("default")))
int MLSCDetection(void *engine, const void *image, float *corners) {
    return MLSCTracking(engine, image, corners);
}
