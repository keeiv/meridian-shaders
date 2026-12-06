/**
 * Everything solid: the ground, blocks with their own models, creatures, the hand.
 * It only writes down what a surface is; the deferred pass lights it.
 */
#include "/lib/settings.glsl"

#ifdef VSH

out vec2 uv;
out vec2 lm;
out vec4 tint;
out vec3 normal;
out float mark;
out float glow;

uniform mat4 gbufferModelViewInverse;
#ifdef TERRAIN
in vec2 mc_Entity;
#endif

void main() {
	uv = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	lm = clamp(((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy - 1.0 / 32.0) * 32.0 / 30.0, 0.0, 1.0);
	tint = gl_Color;
	normal = normalize(mat3(gbufferModelViewInverse) * (gl_NormalMatrix * gl_Normal));
	mark = MAT_LIT;
	glow = 0.0;
#ifdef TERRAIN
	int id = int(mc_Entity.x + 0.5);
	if (id == ID_GLOW || id == ID_LAVA) {
		glow = 1.0;
	} else if (id == ID_FLAME) {
		glow = 0.6;
	} else if (id == ID_SALT) {
		glow = 0.3;
	} else if (id == ID_RUST) {
		glow = 0.2;
	}
	if (id == ID_LEAF) {
		mark = MAT_LEAF;
	}
#endif
#ifdef HAND
	mark = MAT_HAND;
#endif
	gl_Position = ftransform();
}

#else

in vec2 uv;
in vec2 lm;
in vec4 tint;
in vec3 normal;
in float mark;
in float glow;

uniform sampler2D gtexture;
uniform float alphaTestRef;
#ifdef ENTITY
uniform vec4 entityColor;
#endif

/* RENDERTARGETS: 0,1,2,3 */

void main() {
	vec4 colour = texture(gtexture, uv);
#ifdef TERRAIN
	// the ground's own shading rides in the alpha of its tint
	colour.rgb *= tint.rgb;
	float ao = tint.a;
#else
	colour *= tint;
	float ao = 1.0;
#endif
	if (colour.a < alphaTestRef) {
		discard;
	}
#ifdef ENTITY
	colour.rgb = mix(colour.rgb, entityColor.rgb, entityColor.a);
#endif
	vec3 albedo = pow(colour.rgb, vec3(2.2));
	float bright = max(albedo.r, max(albedo.g, albedo.b));
	float shine = 0.0;
	float kind = 0.0;
	if (glow > 0.9) {
		// lamps and lava: all of it shines
		shine = 0.55 + 0.45 * bright;
	} else if (glow > 0.5) {
		// flames and wicks: only their bright parts
		shine = smoothstep(0.30, 0.85, bright);
	} else if (glow > 0.25) {
		// salt: it does not shine, but the deferred pass keeps its white from burning out
		kind = 0.5;
	} else if (glow > 0.15) {
		// rust: keeps its red in dull light
		kind = 1.0;
	}
	// every alpha is 1: some of these are drawn with blending on, and a mark must not be blended away
	gl_FragData[0] = vec4(albedo, 1.0);
	gl_FragData[1] = vec4(normalize(normal) * 0.5 + 0.5, 1.0);
	// the third number holds either how much it shines (upper half) or what kind of matter it is (lower half)
	gl_FragData[2] = vec4(lm, shine > 0.0 ? 0.5 + shine * 0.5 : kind * 0.4, 1.0);
	gl_FragData[3] = vec4(ao, mark / 255.0, 0.0, 1.0);
}

#endif
