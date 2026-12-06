/**
 * Shadows from the sun's own view of the world.
 * Needs shadowModelView, shadowProjection, shadowtex0, gbufferModelViewInverse.
 */

vec3 shadowBend(vec3 clip) {
	// more of the map goes to what is near
	float stretch = length(clip.xy) * 0.88 + 0.12;
	return vec3(clip.xy / stretch, clip.z * 0.2);
}

float gradientNoise(vec2 p) {
	return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

// rel: from the eye in world axes; returns 1 in light, 0 in shadow
float sunShadow(vec3 rel, vec3 normal, vec3 lightDir, vec2 pixel) {
	float len = length(rel);
	if (len > shadowDistance * 0.95) {
		return 1.0;
	}
	float lean = clamp(dot(normal, lightDir), 0.0, 1.0);
	vec3 from = rel + normal * (0.06 + 0.18 * (1.0 - lean) + len * 0.004);
	vec4 inShadow = shadowProjection * (shadowModelView * vec4(from + gbufferModelViewInverse[3].xyz, 1.0));
	vec3 clip = shadowBend(inShadow.xyz / inShadow.w);
	vec3 at = clip * 0.5 + 0.5;
	if (at.x < 0.0 || at.x > 1.0 || at.y < 0.0 || at.y > 1.0 || at.z > 1.0) {
		return 1.0;
	}
	float turn = gradientNoise(pixel) * 6.2831853;
	mat2 spin = mat2(cos(turn), -sin(turn), sin(turn), cos(turn));
	float spread = SHADOW_SOFTNESS * 1.6 / float(shadowMapResolution);
	float open = 0.0;
	for (int i = 0; i < 8; i++) {
		float ring = sqrt((float(i) + 0.5) / 8.0);
		float angle = float(i) * 2.39996;
		vec2 tap = spin * (vec2(cos(angle), sin(angle)) * ring) * spread;
		open += step(at.z - 0.00016, texture(shadowtex0, at.xy + tap).r);
	}
	open /= 8.0;
	return mix(open, 1.0, smoothstep(shadowDistance * 0.75, shadowDistance * 0.95, len));
}
