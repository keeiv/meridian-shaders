/**
 * What a surface gives back besides its colour: the sun glancing off it, and the sky seen in it. Most of the world is
 * rough and gives back almost nothing; polished stone and glaze a soft sheen; metal takes its own colour into its shine.
 * Needs sky.glsl and light.glsl.
 */

// smoothness and metalness from the mark the gbuffers leave: 0 is rough matter, up to 0.5 smoother matter, from 0.5 metal
vec2 surfaceOf(float mark) {
	if (mark >= 0.5) {
		return vec2(clamp((mark - 0.5) * 2.0, 0.0, 1.0), 1.0);
	}
	return vec2(clamp(mark * 2.0, 0.0, 1.0), 0.0);
}

// the air in a direction, without the sun's disc or the stars: what a blurred reflection shows
vec3 airSeen(vec3 dir, vec3 sunDir) {
	vec3 far_ = farColour(dir, sunDir);
	if (dir.y < 0.0) {
		// the ground below a reflection is the land in shade, a little of the air on it
		return far_ * 0.30;
	}
#if defined NETHER || defined END || defined DUEL
	return far_;
#else
	return mix(zenithColour(sunDir), far_, pow(1.0 - dir.y, 3.0));
#endif
}

// albedo linear; dir from the eye; lm (lamp, sky); shade 1 in sun; corner 1 open
vec3 sheenOf(vec3 albedo, vec3 n, vec3 dir, vec3 sunDir, vec2 lm, float shade, float corner, float smooth_, float metal) {
	if (smooth_ <= 0.0 && metal <= 0.0) {
		return vec3(0.0);
	}
	float rough = max(1.0 - smooth_, 0.10);
	float a = rough * rough;
	vec3 lightDir = sunDir.y > -0.04 ? sunDir : -sunDir;
	vec3 v = -dir;
	vec3 h = normalize(v + lightDir);
	float nl = max(dot(n, lightDir), 0.0);
	float nv = max(dot(n, v), 0.001);
	float nh = max(dot(n, h), 0.0);
	float vh = max(dot(v, h), 0.0);
	vec3 f0 = mix(vec3(0.04), albedo, metal);
	vec3 glancing = f0 + (1.0 - f0) * pow(1.0 - vh, 5.0);
	float a2 = a * a;
	float spread = nh * nh * (a2 - 1.0) + 1.0;
	float lobe = a2 / (PI * spread * spread);
	float k = a * 0.5;
	float hidden = nv / (nv * (1.0 - k) + k) * nl / (nl * (1.0 - k) + k);
	vec3 sun = glancing * lobe * hidden / (4.0 * nv) * sunLight(sunDir) * shade * smoothstep(0.0, 0.25, lm.y);
	// the sky in it: rough things only catch it at a glance, and under a roof or in a corner there is little to catch
	vec3 seen = reflect(dir, n);
	vec3 edge = f0 + (1.0 - f0) * pow(1.0 - nv, 5.0) * smooth_ * smooth_;
	// a rough surface sees a blur of the air, more of the sky over it than of the one line it faces
	vec3 air = mix(airSeen(seen, sunDir), airSeen(normalize(seen + n), sunDir), rough * 0.8);
	vec3 sky = air * edge * lm.y * lm.y * corner * (0.25 + 0.75 * smooth_);
	// a lamp close by is seen in metal as a warm glint
	sky += lampColour(lm.x) * f0 * metal * 0.35 * corner;
	return min(sun, vec3(6.0)) + sky;
}
