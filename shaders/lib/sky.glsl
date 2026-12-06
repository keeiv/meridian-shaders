/**
 * The sky, the hour, and the colour of everything far away.
 * Needs: gbufferModelViewInverse, sunPosition, rainStrength, frameTimeCounter, fogColor.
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

#else

// the colour low on the horizon, which is also the colour of the mist
vec3 farColour(vec3 dir, vec3 sunDir) {
	vec3 t = hour(sunDir);
	vec2 flat_ = normalize(dir.xz + vec2(1e-5));
	vec2 sunFlat = normalize(sunDir.xz + vec2(1e-5));
	float side = pow(max(dot(flat_, sunFlat), 0.0), 2.0);
	// by day the air is blue-grey with the sun behind the eye and pale where the eye looks towards it
	vec3 day = mix(vec3(0.70, 0.96, 1.26), vec3(1.22, 1.30, 1.32), side * (1.0 - 0.5 * sunDir.y));
	vec3 col = mix(vec3(0.030, 0.050, 0.064), day, t.x);
	// the low sun warms the haze on its own side and leaves the other side slate
	vec3 low = mix(vec3(0.20, 0.25, 0.28), vec3(0.74, 0.47, 0.25), side);
	col = mix(col, low, t.y * (0.45 + 0.4 * side) * (1.0 - 0.6 * t.z));
	float grey = dot(col, vec3(0.3, 0.5, 0.2));
	col = mix(col, vec3(0.80, 0.92, 0.96) * grey * 0.75, rainStrength * 0.8);
	return col;
}

vec3 zenithColour(vec3 sunDir) {
	vec3 t = hour(sunDir);
	vec3 col = mix(vec3(0.0090, 0.0170, 0.030), vec3(0.180, 0.400, 0.780), t.x);
	col = mix(col, vec3(0.070, 0.095, 0.160), t.y * 0.55 * (1.0 - t.z));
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
		float band = valueNoise(plane * vec2(0.30, 0.85)) * 0.62 + valueNoise(plane * vec2(0.8, 2.3) + 13.0) * 0.38;
		band = smoothstep(0.46 - 0.18 * rainStrength, 0.92, band) * smoothstep(0.015, 0.26, dir.y);
		vec3 lit = mix(far_ * 1.25 + 0.01, vec3(0.92, 0.62, 0.40), t.y * 0.5 * (1.0 - t.z)) * (0.35 + 0.65 * max(t.x, t.y * 0.8));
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
		float star = step(0.978, hash12(cell)) * smoothstep(0.13, 0.03, length(fract(field) - 0.5 - place));
		star *= 0.35 + 0.65 * hash12(cell + 5.3);
		float twinkle = 0.55 + 0.45 * sin(frameTimeCounter * 1.7 + hash12(cell + 3.0) * 40.0);
		col += vec3(0.75, 0.85, 1.0) * star * twinkle * 0.9 * t.z * clear * smoothstep(0.08, 0.5, dir.y);
	}
	return col;
}

// the light of the sun or, at night, of the moon, as it reaches the ground
vec3 sunLight(vec3 sunDir) {
	vec3 t = hour(sunDir);
	// at noon the sun is some five times the sky: enough for shade to be shade
	vec3 day = mix(vec3(1.0, 0.50, 0.22) * 1.9, vec3(1.0, 0.91, 0.76) * 2.5, smoothstep(0.02, 0.40, sunDir.y));
	day *= smoothstep(-0.04, 0.08, sunDir.y);
	vec3 moon = vec3(0.33, 0.47, 0.62) * 0.24 * smoothstep(0.04, -0.12, sunDir.y);
	// rain and thick air leave little of it
	return (day + moon) * (1.0 - 0.88 * rainStrength);
}

// the light that comes from the whole sky
vec3 skyLight(vec3 sunDir) {
	vec3 t = hour(sunDir);
	// the open sky lights the shade, and it is blue
	vec3 col = mix(vec3(0.042, 0.064, 0.086), vec3(0.30, 0.46, 0.74), t.x);
	col = mix(col, vec3(0.34, 0.33, 0.42), t.y * 0.45 * (1.0 - t.z));
	return col * (1.0 - 0.35 * rainStrength);
}

#endif
