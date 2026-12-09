/**
 * What is lit where it is drawn: particles, lines, beams, rain, glass and other things seen through.
 * Each takes its light from the game's own light levels and the mist between it and the eye.
 */
#include "/lib/settings.glsl"

#ifdef VSH

out vec2 uv;
out vec2 lm;
out vec4 tint;
out vec3 rel;

uniform mat4 gbufferModelViewInverse;

void main() {
	uv = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	lm = clamp(((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy - 1.0 / 32.0) * 32.0 / 30.0, 0.0, 1.0);
	tint = gl_Color;
	vec3 view = (gl_ModelViewMatrix * gl_Vertex).xyz;
	rel = mat3(gbufferModelViewInverse) * view;
	gl_Position = gl_ProjectionMatrix * vec4(view, 1.0);
}

#else

in vec2 uv;
in vec2 lm;
in vec4 tint;
in vec3 rel;

#include "/lib/uniforms.glsl"
#include "/lib/woodland.glsl"
#include "/lib/sky.glsl"
#include "/lib/fog.glsl"
#include "/lib/light.glsl"

uniform sampler2D gtexture;
uniform float alphaTestRef;
#ifdef ENTITY
uniform vec4 entityColor;
#endif

#ifdef ONLY_COLOUR
/* RENDERTARGETS: 0 */
#else
/* RENDERTARGETS: 0,3 */
#endif

void main() {
#ifdef NO_TEXTURE
	vec4 colour = tint;
#else
	vec4 colour = texture(gtexture, uv) * tint;
#endif
	if (colour.a < alphaTestRef) {
		discard;
	}
#ifdef ENTITY
	colour.rgb = mix(colour.rgb, entityColor.rgb, entityColor.a);
#endif
	vec3 albedo = pow(colour.rgb, vec3(2.2));
	vec3 sunDir = sunDirection();
#if defined RAW
	// the cracks of a block being broken multiply what is under them: they pass as they are
	vec3 shaded = colour.rgb;
#elif defined GLOWING
	vec3 shaded = albedo * 1.7;
#elif defined WEATHER
	// rain and snow are pale and thin: they are part of the mist
	vec3 shaded = (farColour(normalize(rel), sunDir) * 1.5 + lampColour(lm.x) * 0.25) * (0.5 + 0.5 * albedo);
	colour.a *= 0.42;
#else
#if defined NETHER || defined END
	float under = 1.0;
#else
	float under = lm.y * lm.y;
#endif
	float open = smoothstep(0.55, 1.0, lm.y);
	vec3 light = sunLight(sunDir) * 0.42 * open + skyLight(sunDir) * under + lampColour(max(lm.x, heldLevel(rel)))
		+ vec3(0.0105, 0.0135, 0.0150) + vec3(0.30, 0.34, 0.36) * nightVision;
	vec3 shaded = albedo * light;
#endif
#ifdef NO_TEXTURE
	// what the valley of Woodland draws into its sky with no texture, its rainbow and its winter curtains, is light
	// itself, and the game draws it through no fog: it keeps its own colour and stands in front of the mist
	float own = woodland();
	shaded = mix(shaded, albedo * 1.6, own);
#else
	float own = 0.0;
#endif
#if !defined NO_MIST && !defined WEATHER && !defined RAW
	shaded = mix(withMist(shaded, rel, sunDir, lm.x), shaded, own);
#endif
	gl_FragData[0] = vec4(shaded, colour.a);
#ifndef ONLY_COLOUR
	gl_FragData[1] = vec4(1.0, MAT_DONE / 255.0, 0.0, 1.0);
#endif
}

#endif
