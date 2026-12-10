/**
 * Meridian: what the player can change, and the numbers the look hangs on.
 */

#define FOG_AMOUNT 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]
#define FOG_HEIGHT 34.0 // [20.0 26.0 34.0 44.0 60.0]
#define SEA_LEVEL 63.0 // [48.0 56.0 63.0 70.0 80.0]
#define SHADOWS
#define SHADOW_SOFTNESS 1.0 // [0.5 1.0 1.5 2.0]
#define CORNER_SHADE 1.0 // [0.0 0.5 1.0 1.5]
#define RELIEF 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define LAMP_SIDE 1.0 // [0.0 0.5 1.0 1.5]
#define CLARITY 0.30 // [0.00 0.15 0.30 0.45 0.60]
#define WET 1.0 // [0.0 0.5 1.0]
#define WAVING
#define LIGHT_SHAFTS 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define LAMP_WARMTH 1.0 // [0.6 0.8 1.0 1.2]
#define LAMP_GLOW 1.0 // [0.0 0.5 1.0 1.5 2.0]
#define WATER_LINES
#define GRAIN 1.0 // [0.0 0.5 1.0 1.5]
#define GRADE 1.0 // [0.0 0.5 1.0]
#define VIGNETTE 1.0 // [0.0 0.5 1.0]
#define MISTINN_FIT
#define WOODLAND_FIT
//#define PBR_PACK

// an on/off choice is only offered when something asks for it by name on a line of its own
#ifdef SHADOWS
#endif
#ifdef WATER_LINES
#endif
#ifdef MISTINN_FIT
#endif
#ifdef WOODLAND_FIT
#endif
#ifdef PBR_PACK
#endif
#ifdef WAVING
#endif

const int shadowMapResolution = 2048; // [1024 2048 3072 4096]
const float shadowDistance = 128.0; // [64.0 96.0 128.0 160.0 192.0]
const float shadowDistanceRenderMul = 1.0;
const float sunPathRotation = -28.0;
const float ambientOcclusionLevel = 1.0;
const bool shadowHardwareFiltering = false;

const float PI = 3.14159265;

// material marks written by the gbuffers, read by the deferred pass
#define MAT_LIT 1.0
#define MAT_DONE 2.0
#define MAT_HAND 3.0
#define MAT_LEAF 5.0

// block marks from block.properties
#define ID_GLOW 10001
#define ID_LAVA 10002
#define ID_FLAME 10003
#define ID_WATER 10010
#define ID_LEAF 10020
#define ID_PLANT 10021
#define ID_STILL_GROWTH 10022
#define ID_PLANT_UPPER 10023
#define ID_SALT 10030
#define ID_RUST 10031
#define ID_METAL 10040
#define ID_POLISHED 10041
