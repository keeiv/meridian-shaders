/**
 * How a surface is lit: the sun or moon, the sky, lamps, and what glows by itself.
 * Needs sky.glsl, nightVision; with SHADOWS in the overworld also shadow.glsl.
 */

vec3 lampColour(float level) {
	// lamp light falls off fast and stays amber: the only warm thing in a cold picture
	float reach = pow(level, 1.75) * (0.45 + 0.55 * level);
	vec3 warm = mix(vec3(1.0, 0.60, 0.26), vec3(1.0, 0.44, 0.13), 1.0 - level);
	warm = mix(vec3(dot(warm, vec3(0.33))), warm, LAMP_WARMTH);
	return warm * reach * 2.5;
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
#else
	float skyOpen = lm.y * lm.y;
#endif
	vec3 direct = sunLight(sunDir) * lambert * sunShade * smoothstep(0.0, 0.25, lm.y);
	// the sky lights from above more than from below
	vec3 ambient = skyLight(sunDir) * skyOpen * (0.58 + 0.42 * normal.y);
	// sunlit ground throws a little warm light back up at walls and undersides
	ambient += sunLight(sunDir) * vec3(0.92, 0.80, 0.62) * 0.085 * skyOpen * (0.62 - 0.38 * normal.y);
	vec3 lamp = lampColour(lm.x);
	// never quite black: a cave keeps a breath of slate
	vec3 least = vec3(0.0105, 0.0135, 0.0150) + vec3(0.30, 0.34, 0.36) * nightVision;
	// corners close in on the sky more than on the sun
	vec3 total = (direct * (0.55 + 0.45 * ao) + (ambient + least) * ao * ao) + lamp * (0.6 + 0.4 * ao);
	return albedo * total + albedo * glow * 3.4;
}
