/**
 * Whether the picture is of 霧宿：森語 (Woodland). Its valley and its isles keep their clouds at a height no other world
 * uses, and the pack reads that to give them a gentler air: soft sun, deep blue nights that are never black, warm
 * lamps, and the valley's own closing mist kept whole. Everywhere else the factor is exactly 0 and nothing changes.
 */
uniform float cloudHeight;

// the height the Woodland mod sets, far from any height a world is likely to choose
const float WOODLAND_CLOUDS = 150.33;

float woodland() {
#if defined WOODLAND_FIT && !defined NETHER && !defined END && !defined DUEL
	return abs(cloudHeight - WOODLAND_CLOUDS) < 0.05 ? 1.0 : 0.0;
#else
	return 0.0;
#endif
}
