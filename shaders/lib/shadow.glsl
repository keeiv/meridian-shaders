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
	// how far above the surface the thing casting the shadow is: a shadow is sharp where it touches and softens with
	// the gap, so a post's foot is crisp and the shade of a crown of leaves is soft
	// the point itself first: a post or a torch is thinner than the ring around it, and its shadow must not be lost
	float middle = texture(shadowtex0, at.xy).r;
	float found = step(middle, at.z - 0.00016);
	float casters = middle * found;
	for (int i = 0; i < 6; i++) {
		float angle = float(i) * 1.0472 + 0.5;
		vec2 tap = spin * vec2(cos(angle), sin(angle)) * spread * 4.0;
		float d = texture(shadowtex0, at.xy + tap).r;
		if (d < at.z - 0.00016) {
			casters += d;
			found += 1.0;
		}
	}
	if (found < 0.5) {
		return 1.0;
	}
	float gap = at.z - casters / found;
	spread *= clamp(gap * 300.0, 0.7, 4.5);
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

// how much of the air between the eye and `rel` stands in the light, 0 to 1: walked in steps through the sun's view,
// so the gaps in a crown of leaves or between two walls send beams down through the mist
float litAir(vec3 rel, vec2 pixel) {
	float reach = min(length(rel), shadowDistance * 0.7);
	vec3 dir = normalize(rel);
	vec3 eye = gbufferModelViewInverse[3].xyz;
	float start = gradientNoise(pixel + 17.0);
	float lit = 0.0;
	float weight = 0.0;
	for (int i = 0; i < 10; i++) {
		// the steps crowd near the eye, where a beam is seen widest, and each counts for the stretch of air it stands for
		float t = (float(i) + start) / 10.0;
		vec3 at = dir * reach * t * t + eye;
		vec4 inShadow = shadowProjection * (shadowModelView * vec4(at, 1.0));
		vec3 s = shadowBend(inShadow.xyz / inShadow.w) * 0.5 + 0.5;
		lit += step(s.z - 0.0002, texture(shadowtex0, s.xy).r) * t;
		weight += t;
	}
	return lit / max(weight, 0.0001);
}
