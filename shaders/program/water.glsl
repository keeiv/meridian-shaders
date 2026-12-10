/**
 * Water, ice and stained glass: lit where they are drawn, over the lit world behind them.
 */
#include "/lib/settings.glsl"

#ifdef VSH

out vec2 uv;
out vec2 lm;
out vec4 tint;
out vec3 rel;
out vec3 normal;
out float water;

uniform mat4 gbufferModelViewInverse;
in vec2 mc_Entity;

void main() {
	uv = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	lm = clamp(((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy - 1.0 / 32.0) * 32.0 / 30.0, 0.0, 1.0);
	tint = gl_Color;
	vec3 view = (gl_ModelViewMatrix * gl_Vertex).xyz;
	rel = mat3(gbufferModelViewInverse) * view;
	normal = normalize(mat3(gbufferModelViewInverse) * (gl_NormalMatrix * gl_Normal));
	water = int(mc_Entity.x + 0.5) == ID_WATER ? 1.0 : 0.0;
	gl_Position = gl_ProjectionMatrix * vec4(view, 1.0);
}

#else

in vec2 uv;
in vec2 lm;
in vec4 tint;
in vec3 rel;
in vec3 normal;
in float water;

#include "/lib/uniforms.glsl"
#include "/lib/woodland.glsl"
#include "/lib/sky.glsl"
#include "/lib/fog.glsl"
#include "/lib/light.glsl"
#if defined OVERWORLD && defined SHADOWS
uniform sampler2D shadowtex0;
#include "/lib/shadow.glsl"
#endif

uniform sampler2D gtexture;

/* RENDERTARGETS: 0 */

// the height of the water's surface at a place on it
float swell(vec2 at) {
	float time = frameTimeCounter;
#ifdef WATER_LINES
	// long and level: two sets of swell, each longer one way than across it, lying at an angle to each
	// other so that neither reads as lines running to one point
	vec2 turned = vec2(at.x * 0.5 - at.y * 0.866, at.x * 0.866 + at.y * 0.5);
	vec2 a = at * vec2(0.11, 0.40) + vec2(time * 0.012, time * 0.05);
	vec2 b = turned * vec2(0.24, 0.95) + vec2(-time * 0.02, time * 0.085) + 31.0;
	return valueNoise(a) * 0.65 + valueNoise(b) * 0.35;
#else
	vec2 a = at * 0.33 + vec2(time * 0.05, time * 0.04);
	vec2 b = at * 0.81 + vec2(-time * 0.07, time * 0.06) + 31.0;
	return valueNoise(a) * 0.65 + valueNoise(b) * 0.35;
#endif
}

void main() {
	vec4 colour = texture(gtexture, uv) * tint;
	vec3 sunDir = sunDirection();
	vec3 lightDir = sunDir.y > -0.04 ? sunDir : -sunDir;
	vec3 dir = normalize(rel);
	vec3 n = normalize(normal);
	float shade = 1.0;
#if defined OVERWORLD && defined SHADOWS
	shade = sunShadow(rel, n, lightDir, gl_FragCoord.xy);
#endif
	vec3 shaded;
	float alpha;
	if (water > 0.5) {
		vec2 at = rel.xz + cameraPosition.xz;
		if (n.y > 0.5) {
			float e = 0.18;
			float h = swell(at);
			vec2 slope = vec2(swell(at + vec2(e, 0.0)) - h, swell(at + vec2(0.0, e)) - h) / e;
			// far off the swell is smaller than a pixel: it flattens instead of glittering
			slope *= 0.16 / (1.0 + length(rel) * 0.012);
			n = normalize(vec3(-slope.x, 1.0, -slope.y));
		}
		float glance = pow(1.0 - max(dot(-dir, n), 0.0), 5.0);
		float mirror = 0.03 + 0.97 * glance;
		vec3 away = reflect(dir, n);
		away.y = abs(away.y);
		// the sky in the water: under a roof there is little of it to see
		vec3 seen = skyColour(away, sunDir) * smoothstep(0.1, 0.9, lm.y);
		// its own colour: dark slate teal, a little of the game's own tint for swamps and warm seas
		vec3 biome = pow(tint.rgb, vec3(2.2));
		vec3 body = mix(vec3(0.012, 0.050, 0.060), biome * 0.11, 0.30);
#if defined NETHER || defined END
		float under = 1.0;
#else
		float under = lm.y * lm.y;
#endif
		vec3 open = (sunLight(sunDir) * 0.30 * shade + skyLight(sunDir) * 1.15) * under;
		body *= open + lampColour(max(lm.x, heldLevel(rel))) * 0.55 + vec3(0.004, 0.007, 0.008);
		// the sun or moon lying on it in a long streak
		float streak = pow(max(dot(away, lightDir), 0.0), 220.0) * shade;
		shaded = mix(body, seen, mirror) + sunLight(sunDir) * streak * 2.4;
		alpha = mix(0.80, 1.0, mirror);
		if (isEyeInWater == 1) {
			// from below: the bright window of the surface
			shaded = mix(body * 2.0, skyColour(vec3(dir.x, abs(dir.y), dir.z), sunDir), 0.55 * (1.0 - glance));
			alpha = 0.75;
		}
	} else {
		vec3 albedo = pow(colour.rgb, vec3(2.2));
		shaded = lit(albedo, n, vec2(max(lm.x, heldLevel(rel)), lm.y), 1.0, 1.0, 0.0, 0.0, sunDir, shade);
		// glass keeps a thin sheen of sky
		float glance = pow(1.0 - max(dot(-dir, n), 0.0), 5.0);
		shaded += skyColour(reflect(dir, n), sunDir) * glance * 0.35 * lm.y;
		alpha = max(colour.a, glance * 0.6);
	}
	shaded = withMist(shaded, rel, sunDir, lm.x);
	gl_FragData[0] = vec4(shaded, alpha);
}

#endif
