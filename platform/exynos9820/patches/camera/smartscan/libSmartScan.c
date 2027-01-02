/*
 * The apps and libraries of the newer source firmwares call functions which the scan
 * library of the S10/Note10 does not have, or has under another name:
 * - MLSCDetection(): crop library
 * - MLSCTrackingScan(): live page detection of the document scanner (vexfwk_service)
 * - VZGalleryScan: finds the page corners in a picture (SamsungCamera)
 *
 * clang --target=aarch64-linux-android30 -shared -nostdlib -ffreestanding -fPIC -O2 -fuse-ld=lld \
 *     -Wl,-soname,libSmartScan.camera.samsung.so -Wl,-z,max-page-size=16384 \
 *     libSmartScan.c libS10Detect.camera.samsung.so libc.so -o libSmartScan.camera.samsung.so
 */
#include <stddef.h>
#include <stdint.h>

#define EXPORT __attribute__((visibility("default")))
#define CORNERS 8
#define STABLE_DISTANCE 0.015f

typedef struct {
    int width;
    int height;
    int format; /* 1: NV21 */
    const void *data;
    int stride; /* In pixels */
    int height_stride;
} MLSCImg;

void *MLCreateSCEngine(void);
int MLDestroySCEngine(void *engine);
int MLSCTracking(void *engine, const MLSCImg *image, float *corners);
int MLSCDetectWithoutTracking(void *engine, const MLSCImg *image, int mode, float *corners);

void *malloc(size_t size);
void free(void *ptr);

EXPORT int MLSCDetection(void *engine, const MLSCImg *image, float *corners) {
    return MLSCTracking(engine, image, corners);
}

/* Same as MLSCTracking(), it also tells if the page did not move since the last frame */
EXPORT int MLSCTrackingScan(void *engine, const MLSCImg *image, float *corners, int *stable) {
    static float last[CORNERS];
    static int has_last;
    int ret = MLSCTracking(engine, image, corners);
    int still = has_last;

    for (int i = 0; ret == 0 && i < CORNERS; i++) {
        float distance = corners[i] - last[i];
        if (distance > STABLE_DISTANCE || distance < -STABLE_DISTANCE)
            still = 0;
        last[i] = corners[i];
    }
    has_last = ret == 0;
    *stable = ret == 0 && still;
    return ret;
}

/* JNI, only the functions which are needed */
typedef void *jobject;
typedef const void *const *const *JNIEnv;
#define JNI(index, type) ((type) (*env)[index])
#define GetObjectClass JNI(31, jobject (*)(JNIEnv, jobject))
#define GetFieldID JNI(94, void *(*)(JNIEnv, jobject, const char *, const char *))
#define GetLongField JNI(101, int64_t (*)(JNIEnv, jobject, void *))
#define SetLongField JNI(110, void (*)(JNIEnv, jobject, void *, int64_t))
#define SetFloatArrayRegion JNI(213, void (*)(JNIEnv, jobject, int, int, const float *))
#define GetDirectBufferAddress JNI(230, void *(*)(JNIEnv, jobject))
#define GetDirectBufferCapacity JNI(231, int64_t (*)(JNIEnv, jobject))

static void *reference(JNIEnv env, jobject thiz) {
    return GetFieldID(env, GetObjectClass(env, thiz), "gallery_scan_reference", "J");
}

EXPORT uint8_t Java_vizinsight_atl_gallery_1scan_VZGalleryScan_initializeJNI(
        JNIEnv env, jobject thiz, int mode, jobject path) {
    void *engine = MLCreateSCEngine();

    (void) mode;
    (void) path;
    SetLongField(env, thiz, reference(env, thiz), (int64_t) engine);
    return engine != NULL;
}

EXPORT uint8_t Java_vizinsight_atl_gallery_1scan_VZGalleryScan_executeJNI(
        JNIEnv env, jobject thiz, jobject buffer, int width, int height, int rotation, int format,
        jobject result) {
    void *engine = (void *) GetLongField(env, thiz, reference(env, thiz));
    const uint8_t *rgba = GetDirectBufferAddress(env, buffer);
    float corners[CORNERS];
    int ret;

    (void) rotation;
    /* The camera always sends RGBA (2) */
    if (!engine || !rgba || format != 2 || width < 2 || height < 2 ||
            GetDirectBufferCapacity(env, buffer) < (int64_t) width * height * 4)
        return 0;

    /* Same format as the live detection, it needs an even size */
    int w = width & ~1;
    int h = height & ~1;
    uint8_t *nv21 = malloc((size_t) w * h * 3 / 2);
    if (!nv21)
        return 0;
    uint8_t *luma = nv21;
    uint8_t *chroma = nv21 + (size_t) w * h;
    for (int y = 0; y < h; y++) {
        const uint8_t *p = rgba + (size_t) y * width * 4;
        for (int x = 0; x < w; x++, p += 4) {
            int r = p[0], g = p[1], b = p[2];
            *luma++ = ((66 * r + 129 * g + 25 * b + 128) >> 8) + 16;
            if (!(y & 1) && !(x & 1)) {
                *chroma++ = ((112 * r - 94 * g - 18 * b + 128) >> 8) + 128;
                *chroma++ = ((-38 * r - 74 * g + 112 * b + 128) >> 8) + 128;
            }
        }
    }

    MLSCImg image = { w, h, 1, nv21, w, h };
    ret = MLSCDetectWithoutTracking(engine, &image, 0, corners);
    free(nv21);
    if (ret != 0)
        return 0;

    SetFloatArrayRegion(env, result, 0, CORNERS, corners);
    return 1;
}

EXPORT void Java_vizinsight_atl_gallery_1scan_VZGalleryScan_releaseJNI(JNIEnv env, jobject thiz) {
    void *field = reference(env, thiz);
    void *engine = (void *) GetLongField(env, thiz, field);

    if (engine)
        MLDestroySCEngine(engine);
    SetLongField(env, thiz, field, 0);
}
