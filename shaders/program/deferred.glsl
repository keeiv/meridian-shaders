/**
 * Lights everything solid at once, paints the sky behind it, and lays the mist between.
 */
#include "/lib/settings.glsl"

#ifdef VSH

out vec2 uv;

void main() {
	uv = gl_MultiTexCoord0.xy;
	gl_Position = ftransform();
}

#else

in vec2 uv;

#include "/lib/uniforms.glsl"
#include "/lib/woodland.glsl"
#include "/lib/sky.glsl"
#include "/lib/fog.glsl"
#include "/lib/light.glsl"
#include "/lib/surface.glsl"
#if defined OVERWORLD && defined SHADOWS
uniform sampler2D shadowtex0;
#include "/lib/shadow.glsl"
#endif

uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D colortex3;
uniform sampler2D colortex6;
uniform sampler2D depthtex0;
#ifdef OVERWORLD
uniform float wetness;
uniform int biome_precipitation;
#endif

// the shut-in-ness of the last pass, smoothed over the four by four square its pattern repeats in, but never across
// an edge: a near thing does not darken the far wall behind it
float corners(float depth) {
	vec2 pixel = 1.0 / vec2(viewWidth, viewHeight);
	vec4 here = gbufferProjectionInverse * vec4(vec3(uv, depth) * 2.0 - 1.0, 1.0);
	float own = here.z / here.w;
	float sum = 0.0;
	float weight = 0.0;
	for (int y = 0; y < 4; y++) {
		for (int x = 0; x < 4; x++) {
			vec2 at = uv + (vec2(x, y) - 1.5) * pixel;
			float d = texture(depthtex0, at).r;
			vec4 there = gbufferProjectionInverse * vec4(vec3(at, d) * 2.0 - 1.0, 1.0);
			float w = 1.0 - smoothstep(0.0, 0.25 + abs(own) * 0.02, abs(there.z / there.w - own));
			sum += texture(colortex6, at).r * w;
			weight += w;
		}
	}
	return weight > 0.0 ? sum / weight : 1.0;
}

// what the sun's light in the air between here and the eye is worth once the shade is counted: the air in a crown's or
// a wall's shadow gives back the light the mist would have taken, so beams stand out between darker air, while air
// that is all in the sun stays nearly as the mist left it; strongest looking towards the sun
vec3 beams(vec3 rel, vec3 dir, vec3 sunDir) {
#if defined OVERWORLD && defined SHADOWS
	vec3 lightDir = sunDir.y > -0.04 ? sunDir : -sunDir;
	float open = 0.5 + 0.5 * smoothstep(0.1, 0.7, eyeBrightnessSmooth.y / 240.0);
	if (LIGHT_SHAFTS <= 0.0 || isEyeInWater != 0) {
		return vec3(0.0);
	}
	float reach = min(length(rel), shadowDistance * 0.7);
	// clear air still scatters a little, so a beam shows even on a dry morning; the mist adds to it
	float mist = mistAmount(dir * reach, sunDir) + (1.0 - exp(-reach * 0.0035));
	float towards = max(dot(dir, lightDir), 0.0);
	float phase = 0.04 + 0.30 * pow(towards, 4.0) + 0.40 * pow(towards, 24.0);
	// what the game's own fog, blindness or darkness hides, it hides here too
	float hidden = (1.0 - gameFog(length(rel))) * (1.0 - blindness) * (1.0 - 0.6 * darknessFactor);
	return sunLight(sunDir) * vec3(1.0, 0.90, 0.76) * (litAir(rel, gl_FragCoord.xy) - 0.85) * mist * phase * open * hidden * LIGHT_SHAFTS;
#else
	return vec3(0.0);
#endif
}

/* RENDERTARGETS: 0 */

void main() {
	float depth = texture(depthtex0, uv).r;
	vec4 first = texture(colortex0, uv);
	vec4 extra = texture(colortex3, uv);
	float mark = floor(extra.g * 255.0 + 0.5);

	vec4 clip = gbufferProjectionInverse * vec4(vec3(uv, depth) * 2.0 - 1.0, 1.0);
	vec3 view = clip.xyz / clip.w;
	vec3 rel = mat3(gbufferModelViewInverse) * view;
	vec3 dir = normalize(rel);
	vec3 sunDir = sunDirection();

	if (depth >= 1.0) {
		vec3 sky = skyColour(dir, sunDir);
		if (isEyeInWater == 1) {
			sky = withMist(sky, dir * 256.0, sunDir, 0.0);
		} else if (woodland() > 0.5 && fogEnd < WOODLAND_MIST) {
			// the valley of Woodland closes its mist over the sky too, as the game draws it there: the sky is the
			// mist, coloured by the hour, and only a breath of the sky behind it is left
			sky = mix(sky, valleyMist(dir, sunDir), 0.96);
		}

		if (isEyeInWater == 0 && !(woodland() > 0.5 && fogEnd < WOODLAND_MIST)) {
			sky = max(sky + beams(dir * 256.0, dir, sunDir), vec3(0.0));
		}
		// whatever a mod drew into the sky stays on top of it
		gl_FragData[0] = vec4(sky + (mark == MAT_DONE ? first.rgb : vec3(0.0)), 1.0);
		return;
	}
	if (mark == MAT_DONE) {
		gl_FragData[0] = vec4(first.rgb, 1.0);
		return;
	}

	vec3 normal = normalize(texture(colortex1, uv).rgb * 2.0 - 1.0);
	vec3 data = texture(colortex2, uv).rgb;
	vec2 lm = data.rg;
	float shine = data.b > 0.5 ? (data.b - 0.5) * 2.0 : 0.0;
	float kind = data.b > 0.5 ? 0.0 : data.b / 0.4;
	float ao = extra.r;
	bool hand = mark == MAT_HAND || depth < 0.56;
	float leaf = mark == MAT_LEAF ? 1.0 : 0.0;

	vec3 lightDir = sunDir.y > -0.04 ? sunDir : -sunDir;
	float shade = 1.0;
#if defined OVERWORLD && defined SHADOWS
	if (!hand) {
		shade = sunShadow(rel, normal, lightDir, gl_FragCoord.xy);
	} else {
		shade = smoothstep(0.7, 0.95, lm.y);
	}
#else
	shade = smoothstep(0.7, 0.95, lm.y);
#endif

	vec3 albedo = first.rgb;
#ifdef MISTINN_FIT
	if (kind > 0.3 && kind < 0.75) {
		// salt: a soft white that holds its grain in full sun instead of burning to paper
		float grey = dot(albedo, vec3(0.3, 0.5, 0.2));
		albedo = mix(albedo, vec3(grey), 0.25) * 0.86;
	} else if (kind >= 0.75) {
		// rust: redder and deeper, so it reads in the flat light of the mist
		float grey = dot(albedo, vec3(0.3, 0.5, 0.2));
		albedo = mix(vec3(grey), albedo, 1.35) * vec3(1.06, 0.96, 0.90);
		albedo = max(albedo, vec3(0.0));
	}
#endif
	lm.x = max(lm.x, heldLevel(rel));
	float corner = hand ? 1.0 : corners(depth);
	vec2 surface = surfaceOf(extra.b);
#ifdef OVERWORLD
	// after rain the open ground is wet for a while: darker, and in its hollows the sky lies on it; not where rain
	// never falls, and not under a roof or on a wall
	float wet = wetness * WET * float(biome_precipitation == 1) * smoothstep(0.80, 0.95, lm.y) * smoothstep(0.55, 0.9, normal.y)
		* (1.0 - surface.y);
	if (wet > 0.0 && !hand) {
		vec2 ground = rel.xz + cameraPosition.xz;
		float pools = 0.5 + 0.5 * sin(ground.x * 0.31 + sin(ground.y * 0.23) * 2.0) * sin(ground.y * 0.27 + sin(ground.x * 0.19) * 2.0);
		albedo *= 1.0 - 0.32 * wet;
		surface.x = max(surface.x, wet * mix(0.30, 0.80, smoothstep(0.45, 0.75, pools)));
	}
#endif
	// metal has hardly any colour of its own beyond what it reflects
	vec3 colour = lit(albedo * (1.0 - 0.7 * surface.y), normal, lm, ao, corner, shine, leaf, sunDir, shade);
	colour += sheenOf(albedo, normal, dir, sunDir, lm, shade, corner, surface.x, surface.y) * ao;
	// a leaf with the sun behind it glows through, green and warm
	colour += albedo * sunLight(sunDir) * leaf * pow(max(dot(dir, lightDir), 0.0), 5.0) * 0.55 * shade * smoothstep(0.3, 0.8, lm.y);
	if (!hand) {
		colour = max(withMist(colour, rel, sunDir, lm.x) + beams(rel, dir, sunDir), vec3(0.0));
	}
	gl_FragData[0] = vec4(colour, 1.0);
}

#endif
