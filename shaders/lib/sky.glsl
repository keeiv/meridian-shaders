/**
 * The sky, the hour, and the colour of everything far away.
 * Needs: gbufferModelViewInverse, sunPosition, rainStrength, frameTimeCounter, fogColor, woodland.glsl.
 */

float hash12(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float valueNoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), f.x), mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 sunDirection() {
	return normalize(mat3(gbufferModelViewInverse) * sunPosition);
}

// x: day, y: the low sun of dawn and dusk, z: night
vec3 hour(vec3 sunDir) {
	float h = sunDir.y;
	return vec3(smoothstep(-0.10, 0.28, h), exp(-(h * h) / 0.035), 1.0 - smoothstep(-0.28, 0.04, h));
}

#if defined NETHER

vec3 farColour(vec3 dir, vec3 sunDir) {
	// what the place itself says its air looks like, kept low so embers and lamps stand out of it
	vec3 air = pow(fogColor, vec3(2.2));
	return air * 0.90 + vec3(0.085, 0.040, 0.026);
}

vec3 skyColour(vec3 dir, vec3 sunDir) {
	return farColour(dir, sunDir);
}

vec3 sunLight(vec3 sunDir) {
	return vec3(0.0);
}

vec3 skyLight(vec3 sunDir) {
	return pow(fogColor, vec3(2.2)) * 1.50 + vec3(0.460, 0.320, 0.250);
}

#elif defined END

vec3 farColour(vec3 dir, vec3 sunDir) {
	float low = pow(1.0 - abs(dir.y), 3.0);
	return mix(vec3(0.012, 0.010, 0.020), vec3(0.070, 0.038, 0.034), low);
}

vec3 skyColour(vec3 dir, vec3 sunDir) {
	vec3 col = farColour(dir, sunDir);
	vec2 field = dir.xz / (abs(dir.y) + 0.35) * 90.0;
	vec2 cell = floor(field);
	vec2 place = (vec2(hash12(cell + 1.7), hash12(cell + 9.1)) - 0.5) * 0.6;
	float star = step(0.975, hash12(cell)) * (0.4 + 0.6 * hash12(cell + 7.0)) * smoothstep(0.13, 0.03, length(fract(field) - 0.5 - place));
	return col + vec3(0.55, 0.50, 0.62) * star * 0.5;
}

vec3 sunLight(vec3 sunDir) {
	return vec3(0.0);
}

vec3 skyLight(vec3 sunDir) {
	return vec3(0.260, 0.205, 0.245);
}

#elif defined DUEL

// the side of the sea the last of the day lies on
const vec3 emberSide = vec3(-0.906, 0.0, 0.423);

// a late dusk that does not move on: slate all round, and one low band of ember where the sun went down
vec3 farColour(vec3 dir, vec3 sunDir) {
	vec2 flat_ = normalize(dir.xz + vec2(1e-5));
	float side = pow(max(dot(flat_, emberSide.xz), 0.0), 3.0);
	vec3 air = pow(fogColor, vec3(2.2)) * 1.6 + vec3(0.016, 0.024, 0.040);
	return air + vec3(0.300, 0.105, 0.040) * side;
}

vec3 skyColour(vec3 dir, vec3 sunDir) {
	vec3 far_ = farColour(dir, sunDir);
	float up = max(dir.y, 0.0);
	vec2 flat_ = normalize(dir.xz + vec2(1e-5));
	float side = pow(max(dot(flat_, emberSide.xz), 0.0), 3.0);
	// the ember is a thin band on the water: above it the sky is already night
	vec3 low = far_ + vec3(0.520, 0.170, 0.050) * side * exp(-up * 14.0);
	vec3 col = mix(vec3(0.0050, 0.0085, 0.0190), low, pow(1.0 - up, 5.0));
	if (dir.y < 0.0) {
		col = mix(low, far_ * 0.70, clamp(-dir.y * 3.0, 0.0, 1.0));
	}
	if (dir.y > 0.015) {
		// long bands of cloud, their undersides catching what is left of the light
		vec2 plane = dir.xz / (dir.y + 0.07);
		plane.x += frameTimeCounter * 0.003;
		float band = valueNoise(plane * vec2(0.42, 0.80)) * 0.62
			+ valueNoise(vec2(plane.x * 0.6 - plane.y, plane.x + plane.y * 0.6) * vec2(0.7, 1.6) + 13.0) * 0.38;
		band = smoothstep(0.50, 0.92, band) * smoothstep(0.015, 0.26, dir.y);
		vec3 lit = vec3(0.020, 0.028, 0.044) + vec3(0.340, 0.120, 0.050) * side * exp(-up * 5.0);
		col = mix(col, lit, band * 0.50);
	}
	if (dir.y > 0.0) {
		vec2 field = dir.xz / (dir.y + 0.45) * 110.0;
		vec2 cell = floor(field);
		vec2 place = (vec2(hash12(cell + 1.7), hash12(cell + 9.1)) - 0.5) * 0.6;
		float star = step(0.982, hash12(cell)) * smoothstep(0.13, 0.03, length(fract(field) - 0.5 - place));
		star *= 0.35 + 0.65 * hash12(cell + 5.3);
		col += vec3(0.75, 0.85, 1.0) * star * 0.7 * smoothstep(0.10, 0.5, dir.y) * (1.0 - 0.8 * side);
	}
	return col;
}

// what comes down from overhead: cold, and enough to stand in
vec3 sunLight(vec3 sunDir) {
	return vec3(0.34, 0.46, 0.72) * 0.31;
}

vec3 skyLight(vec3 sunDir) {
	return vec3(0.060, 0.082, 0.132);
}

#else

// the colour low on the horizon, which is also the colour of the mist
vec3 farColour(vec3 dir, vec3 sunDir) {
	vec3 t = hour(sunDir);
	vec2 flat_ = normalize(dir.xz + vec2(1e-5));
	vec2 sunFlat = normalize(sunDir.xz + vec2(1e-5));
	float side = pow(max(dot(flat_, sunFlat), 0.0), 2.0);
	// by day the air is blue-grey with the sun behind the eye and pale where the eye looks towards it
	vec3 day = mix(vec3(0.56, 0.80, 1.10), vec3(1.02, 1.08, 1.08), side * (1.0 - 0.5 * sunDir.y));
	float wood = woodland();
	// in the valley the day air is milkier and greener, and the night a deep blue that never goes black
	day = mix(day, mix(vec3(0.66, 0.84, 1.00), vec3(1.04, 1.03, 0.96), side * (1.0 - 0.5 * sunDir.y)), wood);
	vec3 col = mix(mix(vec3(0.028, 0.046, 0.062), vec3(0.034, 0.052, 0.110), wood), day, t.x);
	// the low sun warms the haze on its own side and leaves the other side slate; in the valley, rose and lavender
	vec3 shadeSide = mix(vec3(0.20, 0.25, 0.28), vec3(0.30, 0.27, 0.40), wood);
	vec3 sunSide = mix(vec3(0.74, 0.47, 0.25), vec3(0.96, 0.58, 0.44), wood);
	vec3 low = mix(shadeSide, sunSide, side);
	col = mix(col, low, t.y * (0.45 + 0.4 * side) * (1.0 - 0.6 * t.z));
	float grey = dot(col, vec3(0.3, 0.5, 0.2));
	col = mix(col, vec3(0.80, 0.92, 0.96) * grey * 0.75, rainStrength * 0.8);
	return col;
}

vec3 zenithColour(vec3 sunDir) {
	vec3 t = hour(sunDir);
	float wood = woodland();
	vec3 night = mix(vec3(0.0075, 0.0140, 0.027), vec3(0.010, 0.020, 0.058), wood);
	vec3 col = mix(night, mix(vec3(0.150, 0.350, 0.740), vec3(0.200, 0.420, 0.800), wood), t.x);
	col = mix(col, mix(vec3(0.070, 0.095, 0.160), vec3(0.140, 0.120, 0.230), wood), t.y * 0.55 * (1.0 - t.z));
	float grey = dot(col, vec3(0.3, 0.5, 0.2));
	return mix(col, vec3(0.78, 0.90, 0.95) * grey * 1.4 + 0.004, rainStrength * 0.85);
}

vec3 skyColour(vec3 dir, vec3 sunDir) {
	vec3 t = hour(sunDir);
	vec3 far_ = farColour(dir, sunDir);
	float up = max(dir.y, 0.0);
	vec3 col = mix(zenithColour(sunDir), far_, pow(1.0 - up, 4.0));
	if (dir.y < 0.0) {
		col = mix(far_, far_ * 0.72, clamp(-dir.y * 3.0, 0.0, 1.0));
	}
	float clear = 1.0 - rainStrength;

	// long, level bands of thin cloud, drifting
	if (dir.y > 0.015) {
		// a flat layer high above: towards the horizon it is seen edge on, and its bands lie level
		vec2 plane = dir.xz / (dir.y + 0.07);
		plane.x += frameTimeCounter * 0.004;
		float band = valueNoise(plane * vec2(0.42, 0.80)) * 0.62
			+ valueNoise(vec2(plane.x * 0.6 - plane.y, plane.x + plane.y * 0.6) * vec2(0.7, 1.6) + 13.0) * 0.38;
		band = smoothstep(0.46 - 0.18 * rainStrength, 0.92, band) * smoothstep(0.015, 0.26, dir.y);
		vec3 dusk = mix(vec3(0.92, 0.62, 0.40), vec3(0.98, 0.62, 0.58), woodland());
		vec3 lit = mix(far_ * 1.25 + 0.01, dusk, t.y * 0.5 * (1.0 - t.z)) * (0.35 + 0.65 * max(t.x, t.y * 0.8));
		lit += vec3(0.012, 0.018, 0.024) * t.z;
		col = mix(col, lit, band * 0.42);
	}

	// the sun: a pale disc with a wide halo, as seen through mist
	float toSun = max(dot(dir, sunDir), 0.0);
	vec3 sunTint = mix(vec3(1.0, 0.56, 0.28), vec3(1.0, 0.95, 0.86), smoothstep(0.0, 0.35, sunDir.y));
	float above = smoothstep(-0.06, 0.02, sunDir.y);
	col += sunTint * (smoothstep(0.9992, 0.9997, toSun) * 3.2 + pow(toSun, 90.0) * 0.55 + pow(toSun, 9.0) * 0.14) * clear * above;

	// the moon: a thin bright sickle
	vec3 moonDir = -sunDir;
	float toMoon = dot(dir, moonDir);
	if (toMoon > 0.99) {
		vec3 side = normalize(cross(moonDir, vec3(0.0, 1.0, 0.0)));
		vec3 upM = cross(side, moonDir);
		vec2 m = vec2(dot(dir, side), dot(dir, upM)) / 0.030;
		float disc = smoothstep(1.0, 0.92, length(m));
		float bite = smoothstep(1.0, 0.92, length(m - vec2(0.36, 0.16)) / 0.98);
		col += vec3(0.80, 0.90, 1.0) * disc * (1.0 - bite) * 1.6 * t.z * clear;
	}
	col += vec3(0.30, 0.42, 0.55) * pow(max(toMoon, 0.0), 40.0) * 0.045 * t.z * clear;

	// a few stars, fewer near the haze
	if (dir.y > 0.0 && t.z > 0.01) {
		vec2 field = dir.xz / (dir.y + 0.45) * 110.0;
		vec2 cell = floor(field);
		// each star is a small round point somewhere in its own cell, not the cell itself
		vec2 place = (vec2(hash12(cell + 1.7), hash12(cell + 9.1)) - 0.5) * 0.6;
		// the valley's nights are clear and kind: more stars, and brighter
		float star = step(0.978 - 0.010 * woodland(), hash12(cell)) * smoothstep(0.13, 0.03, length(fract(field) - 0.5 - place));
		star *= (0.35 + 0.65 * hash12(cell + 5.3)) * (1.0 + 0.4 * woodland());
		float twinkle = 0.55 + 0.45 * sin(frameTimeCounter * 1.7 + hash12(cell + 3.0) * 40.0);
		col += vec3(0.75, 0.85, 1.0) * star * twinkle * 0.9 * t.z * clear * smoothstep(0.08, 0.5, dir.y);
	}
	return col;
}

// the light of the sun or, at night, of the moon, as it reaches the ground
vec3 sunLight(vec3 sunDir) {
	vec3 t = hour(sunDir);
	// at noon the sun is some five times the sky: enough for shade to be shade
	// the low sun comes through a great deal of air: it is warm, and weak until it has climbed a little
	float wood = woodland();
	// in the valley the sun is softer against the sky, so shade stays gentle, and the moon gives more
	vec3 noon = mix(vec3(1.0, 0.91, 0.76) * 2.5, vec3(1.0, 0.90, 0.74) * 1.95, wood);
	vec3 day = mix(mix(vec3(1.0, 0.60, 0.34), vec3(1.0, 0.62, 0.44), wood), noon, smoothstep(0.02, 0.42, sunDir.y));
	day *= smoothstep(-0.04, 0.16, sunDir.y);
	vec3 moon = mix(vec3(0.30, 0.45, 0.66) * 0.20, vec3(0.42, 0.55, 0.86) * 0.30, wood) * smoothstep(-0.10, -0.24, sunDir.y);
	// rain and thick air leave little of it
	return (day + moon) * (1.0 - 0.88 * rainStrength);
}

// the light that comes from the whole sky
vec3 skyLight(vec3 sunDir) {
	vec3 t = hour(sunDir);
	// the open sky lights the shade, and it is blue
	float wood = woodland();
	// the valley's open sky fills shade more, and its night is moonlit blue that still shows the way
	vec3 night = mix(vec3(0.030, 0.050, 0.076), vec3(0.052, 0.074, 0.140), wood);
	vec3 col = mix(night, mix(vec3(0.33, 0.47, 0.70), vec3(0.36, 0.50, 0.76), wood), t.x);
	// after sunset the sky's light goes down with the sun: twilight is dimmer than day at every step
	col = mix(col, mix(vec3(0.20, 0.21, 0.30), vec3(0.26, 0.22, 0.34), wood), t.y * 0.40 * (1.0 - t.z));
	return col * (1.0 - 0.35 * rainStrength);
}

#endif
