/**
 * Mist: thickest at the sea, thinning upwards, so far things stand in layers.
 * Needs woodland.glsl, sky.glsl, cameraPosition, isEyeInWater, eyeBrightnessSmooth, fogStart, fogEnd, far, blindness, darknessFactor.
 */

// how much of what lies at `rel` (from the eye, world axes) the air takes, 0 to 1
float mistAmount(vec3 rel, vec3 sunDir) {
	float len = length(rel);
#if defined NETHER
	return 1.0 - exp(-len * 0.0085 * FOG_AMOUNT);
#elif defined END
	return 1.0 - exp(-len * 0.0035 * FOG_AMOUNT);
#elif defined DUEL
	// thin close by, so the two who fight are clear to each other, and closing in around the place
	return 1.0 - exp(-len * len * 0.000055 * FOG_AMOUNT);
#else
	vec3 t = hour(sunDir);
	// the mist burns thin towards noon and comes back with the low sun and the night
	float thick = (0.0052 - 0.0026 * t.x * (1.0 - t.y) + 0.0050 * t.z + 0.0046 * t.y + 0.0105 * rainStrength) * FOG_AMOUNT;
	float eye = cameraPosition.y - SEA_LEVEL;
	float rise = rel.y / FOG_HEIGHT;
	// the mist thins by height, summed along the line of sight
	float along = abs(rise) < 0.001 ? 1.0 : (1.0 - exp(-rise)) / rise;
	float depth = thick * exp(-max(eye, -8.0) / FOG_HEIGHT) * len * along + 0.00042 * FOG_AMOUNT * len;
	// the valley draws its own mist where its land ends: inside it the air is only a light haze
	depth *= 1.0 - 0.45 * woodland();
	return 1.0 - exp(-depth);
#endif
}

// what the game itself says: close fog the world or a mod asks for, darkness, blindness
float gameFog(float len) {
	float amount = 0.0;
#ifdef DUEL
	// the place's own fog always holds here, however far the game draws
	if (true) {
#else
	// so does the valley's in Woodland, which closes the land in at its edge
	if (fogEnd < far * 0.75 || woodland() > 0.5) {
#endif
		amount = clamp((len - fogStart) / max(fogEnd - fogStart, 0.001), 0.0, 1.0);
	}
	amount = max(amount, blindness * clamp(len / 6.0, 0.0, 1.0));
	return amount;
}

// the colour of the valley's own mist in Woodland: the game's fog colour taking the hour's light, never brighter than the
// air around it
vec3 valleyMist(vec3 dir, vec3 sunDir) {
	vec3 air = farColour(dir, sunDir);
	return min(mix(pow(fogColor, vec3(2.2)), air, 0.45), air * 1.15);
}

// colour with the air between it and the eye
vec3 withMist(vec3 colour, vec3 rel, vec3 sunDir, float lampNear) {
	float len = length(rel);
	vec3 dir = rel / max(len, 0.0001);
	if (isEyeInWater == 1) {
		float skyOpen = eyeBrightnessSmooth.y / 240.0;
		vec3 deep = vec3(0.010, 0.060, 0.072) * (0.15 + 0.85 * skyOpen) * (0.25 + 0.75 * hour(sunDir).x) + vec3(0.002, 0.006, 0.008);
		return mix(colour, deep, 1.0 - exp(-len * 0.085));
	}
	if (isEyeInWater >= 2) {
		return mix(colour, pow(fogColor, vec3(2.2)), 1.0 - exp(-len * 0.9));
	}
	float amount = mistAmount(rel, sunDir);
#if !defined NETHER && !defined END
	// under a roof the mist of the open sky does not reach in as far
	float open = eyeBrightnessSmooth.y / 240.0;
	amount *= 0.25 + 0.75 * smoothstep(0.0, 0.6, open);
#endif
	vec3 air = farColour(dir, sunDir);
#if !defined NETHER && !defined END
	// below ground there is no sky in the air: what little mist there is is dark
	air *= 0.06 + 0.94 * smoothstep(0.0, 0.5, open);
	// mist scatters forwards: looking towards the sun it is bright, away from it it is only air
	float towards = pow(max(dot(dir, sunDir), 0.0), 6.0);
	air += sunLight(sunDir) * vec3(1.0, 0.88, 0.72) * towards * 0.16 * smoothstep(-0.05, 0.1, sunDir.y);
#endif
	// a lamp close by warms the mist around it
	air += vec3(1.0, 0.56, 0.22) * lampNear * lampNear * 0.05 * LAMP_GLOW;
	colour = mix(colour, air, min(amount, 0.985));
	float game = gameFog(len);
	if (game > 0.0) {
		// the close fog a world or a mod asks for keeps its own colour but takes the hour's light, so it is
		// never brighter than the air around it; it comes on gently, and what stands at its end is still a
		// shape, lost only further in
		vec3 own = min(mix(pow(fogColor, vec3(2.2)), air, 0.45), air * 1.15) * (1.0 - blindness);
		// in the valley of Woodland it thickens evenly, as the game's own fog does, so the edge reads as a wall of mist
		float closing = mix(game * game * (3.0 - 2.0 * game), game, woodland());
		float beyond = clamp(len / max(fogEnd, 0.001) - 1.0, 0.0, 1.0);
		// the valley's mist is a wall: past its end nothing at all shows through
		float most = min(0.90 + 0.08 * beyond + 0.10 * blindness + woodland() * (0.06 + 0.04 * smoothstep(0.0, 0.15, beyond)), 1.0);
		colour = mix(colour, own, min(closing, most));
	}
	return colour * (1.0 - 0.6 * darknessFactor);
}
