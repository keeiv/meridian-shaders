/**
 * How a surface is lit: the sun or moon, the sky, lamps, and what glows by itself.
 * Needs woodland.glsl, sky.glsl, nightVision, heldBlockLightValue, heldBlockLightValue2; with SHADOWS in the overworld also
 * shadow.glsl.
 */

vec3 lampColour(float level) {
	// the game dims a lamp one step a block, so a torch-lit room never falls far: the curve is steep at the
	// top, where a room lives, so that the wall beside the torch and the far corner are not lit alike
	float reach = pow(level, 2.2) * (0.42 + 0.58 * level);
	// pale and warm beside the flame, deep amber where the light gives out
	vec3 warm = mix(vec3(1.0, 0.46, 0.15), vec3(1.0, 0.70, 0.40), level * level);
	// the valley's lamps are honey rather than flame
	warm = mix(warm, mix(vec3(1.0, 0.54, 0.24), vec3(1.0, 0.78, 0.52), level * level), woodland());
	warm = mix(vec3(dot(warm, vec3(0.33))), warm, LAMP_WARMTH);
	return warm * reach * 2.0;
}

// the lamp level a light held in the hand gives a place this far from the eye, a step a block as set down
float heldLevel(vec3 rel) {
	float held = float(max(heldBlockLightValue, heldBlockLightValue2));
	return clamp((held - length(rel)) / 15.0, 0.0, 1.0);
}

// albedo is linear; lm is (lamp, sky) in 0..1; sunShade is 1 in sun, 0 in shadow
vec3 lit(vec3 albedo, vec3 normal, vec2 lm, float ao, float glow, float leaf, vec3 sunDir, float sunShade) {
	vec3 lightDir = sunDir.y > -0.04 ? sunDir : -sunDir;
	float facing = dot(normal, lightDir);
	// leaves and grass let some light through from behind
	float lambert = mix(max(facing, 0.0), 0.55 + 0.45 * max(facing, 0.0), leaf);
#if defined NETHER || defined END
	// no sky here to be under or out from under: the place's own air lights everything alike
	float skyOpen = 1.0;
#elif defined DUEL
	// a place made to fight in: under a roof it still keeps half of the dusk
	float skyOpen = max(lm.y * lm.y, 0.5);
#else
	float skyOpen = lm.y * lm.y;
#endif
	vec3 direct = sunLight(sunDir) * lambert * sunShade * smoothstep(0.0, 0.25, lm.y);
	// the sky lights from above more than from below
	vec3 ambient = skyLight(sunDir) * skyOpen * (0.58 + 0.42 * normal.y);
	// sunlit ground throws a little warm light back up at walls and undersides
	ambient += sunLight(sunDir) * vec3(0.92, 0.80, 0.62) * 0.085 * skyOpen * (0.62 - 0.38 * normal.y);
	vec3 lamp = lampColour(lm.x);
#ifdef DUEL
	// the ember on the water lights one side of everything warm and the dusk fills the other cold, so a body
	// and a blade keep their shape against the dark
	vec3 ember = normalize(emberSide + vec3(0.0, 0.22, 0.0));
	ambient += vec3(0.560, 0.230, 0.095) * 0.34 * max(dot(normal, ember), 0.0);
	ambient += vec3(0.100, 0.150, 0.260) * 0.30 * max(dot(normal, -ember), 0.0);
#endif
	// lamp light has a side too: what faces down or sits in a corner takes less of it
	lamp *= 0.82 + 0.18 * normal.y;
	// never quite black: a cave keeps a breath of slate
	vec3 least = vec3(0.0105, 0.0135, 0.0150) + vec3(0.30, 0.34, 0.36) * nightVision;
	// nothing in the valley goes quite black, not even under a roof at night
	least += vec3(0.010, 0.013, 0.024) * woodland();
	// corners close in on the sky more than on the sun
	vec3 total = (direct * (0.55 + 0.45 * ao) + (ambient + least) * ao * ao) + lamp * (0.45 + 0.55 * ao);
	return albedo * total + albedo * glow * 2.6;
}
