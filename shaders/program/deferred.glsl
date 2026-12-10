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

// the net of light a rippled surface throws on what lies under it: two drifting layers of rings, brightest where they
// cross; `at` is in the world, taken along the sun so the net lies the way the light falls
float caustics(vec3 at, vec3 lightDir) {
	vec2 p = at.xz - lightDir.xz / max(lightDir.y, 0.2) * at.y;
	float t = frameTimeCounter * 0.6;
	float net = 0.0;
	for (int i = 0; i < 2; i++) {
		vec2 q = p * (0.55 + 0.35 * float(i)) + vec2(t, -t * 0.7) * (1.0 - 0.4 * float(i));
		q += vec2(sin(q.y * 1.3 + t), cos(q.x * 1.1 - t)) * 0.6;
		net += pow(1.0 - abs(sin(q.x) * sin(q.y)), 6.0);
	}
	return net * 0.5;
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
#if defined OVERWORLD
	if (isEyeInWater == 1 && !hand && CAUSTICS > 0.0) {
		// under water the sun comes down in a moving net: the ripples gather its light into bright lines and leave the
		// meshes between a little darker, so the light on the floor is moved about rather than added
		vec3 world = rel + gbufferModelViewInverse[3].xyz + cameraPosition;
		float net = caustics(world, lightDir) * 2.2 - 0.5;
		// water takes a step of the sky's light for every block of it, so the sea floor reads as nearly roofed: the
		// sun's own view says where its light gets down, and only a place quite cut off from the sky is left out
		vec3 sun = albedo * sunLight(sunDir) * max(dot(normal, lightDir), 0.0) * shade * smoothstep(0.0, 0.15, lm.y);
		colour = max(colour + sun * net * 0.75 * CAUSTICS, vec3(0.0));
	}
#endif
	// a leaf with the sun behind it glows through, green and warm
	colour += albedo * sunLight(sunDir) * leaf * pow(max(dot(dir, lightDir), 0.0), 5.0) * 0.55 * shade * smoothstep(0.3, 0.8, lm.y);
	if (!hand) {
		colour = withMist(colour, rel, sunDir, lm.x);
	}
	gl_FragData[0] = vec4(colour, 1.0);
}

#endif
