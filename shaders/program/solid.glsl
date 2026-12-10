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
out float matter;
#ifdef TERRAIN
out vec3 tangent;
out float handed;
out vec4 tile;
out vec3 place;
#endif

uniform mat4 gbufferModelViewInverse;
#ifdef TERRAIN
uniform mat4 gbufferModelView;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;
uniform float rainStrength;
in vec2 mc_Entity;
in vec4 at_tangent;
in vec2 mc_midTexCoord;
#include "/lib/wind.glsl"
#endif

void main() {
	uv = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	lm = clamp(((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy - 1.0 / 32.0) * 32.0 / 30.0, 0.0, 1.0);
	tint = gl_Color;
	normal = normalize(mat3(gbufferModelViewInverse) * (gl_NormalMatrix * gl_Normal));
	mark = MAT_LIT;
	glow = 0.0;
	matter = 0.0;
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
	if (id == ID_LEAF || id == ID_PLANT || id == ID_PLANT_UPPER || id == ID_STILL_GROWTH) {
		mark = MAT_LEAF;
	} else if (id == ID_METAL) {
		matter = 2.0;
	} else if (id == ID_POLISHED) {
		matter = 1.0;
	}
	tangent = normalize(mat3(gbufferModelViewInverse) * (gl_NormalMatrix * at_tangent.xyz));
	handed = at_tangent.w < 0.0 ? -1.0 : 1.0;
	// the block's own picture in the atlas: its middle and how far it reaches, the same at every corner of a face
	vec2 mid = (gl_TextureMatrix[0] * vec4(mc_midTexCoord, 0.0, 1.0)).xy;
	tile = vec4(mid, abs(uv - mid));
	place = mat3(gbufferModelViewInverse) * (gl_ModelViewMatrix * gl_Vertex).xyz;
	vec3 push = sway(place + gbufferModelViewInverse[3].xyz + cameraPosition, id, gl_MultiTexCoord0.y < mc_midTexCoord.y ? 1.0 : 0.0, lm.y);
#endif
#ifdef HAND
	mark = MAT_HAND;
#endif
	gl_Position = ftransform();
#ifdef TERRAIN
	if (dot(push, push) > 0.0) {
		gl_Position = gl_ProjectionMatrix * (gbufferModelView * vec4(place + gbufferModelViewInverse[3].xyz + push, 1.0));
	}
#endif
}

#else

in vec2 uv;
in vec2 lm;
in vec4 tint;
in vec3 normal;
in float mark;
in float glow;
in float matter;
#ifdef TERRAIN
in vec3 tangent;
in float handed;
in vec4 tile;
in vec3 place;
#endif

uniform sampler2D gtexture;
uniform float alphaTestRef;
#ifdef PBR_PACK
uniform sampler2D specular;
#endif
#ifdef TERRAIN
uniform ivec2 atlasSize;

float height(vec2 at) {
	// light is high and dark is low, read from the block's own picture and never from its neighbour's in the atlas
	at = clamp(at, tile.xy - tile.zw + 0.5 / vec2(atlasSize), tile.xy + tile.zw - 0.5 / vec2(atlasSize));
	vec4 c = textureLod(gtexture, at, 0.0);
	return dot(c.rgb, vec3(0.30, 0.55, 0.15)) * c.a;
}

// the face's normal tilted by the grain of its picture: mortar sinks, stones stand out, wood shows its rings
vec3 relief(vec3 n, float amount) {
	vec2 texel = 1.0 / vec2(atlasSize);
	// how many texels a pixel covers: past one the grain is finer than the screen and would only shimmer
	vec2 span = fwidth(uv) * vec2(atlasSize);
	float fade = 1.0 - smoothstep(0.6, 1.6, max(span.x, span.y));
	if (fade <= 0.0 || RELIEF <= 0.0 || tile.z <= 0.0) {
		return n;
	}
	float h = height(uv);
	float dx = height(uv + vec2(texel.x, 0.0)) - height(uv - vec2(texel.x, 0.0));
	float dy = height(uv + vec2(0.0, texel.y)) - height(uv - vec2(0.0, texel.y));
	vec3 t = normalize(tangent - n * dot(tangent, n));
	vec3 b = cross(n, t) * handed;
	// seen edge-on the grain would stand up like a carpet: it eases off as the face turns away from the eye
	float facing = abs(dot(n, normalize(-place)));
	float strength = 0.55 * RELIEF * fade * amount * mix(0.35, 1.0, smoothstep(0.08, 0.45, facing));
	return normalize(n - (t * dx + b * dy) * strength);
}
#endif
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
	vec3 n = normalize(normal);
	vec2 light = lm;
#ifdef TERRAIN
	// which way a lamp's light grows across the face, from how the game's light level changes over it: the grain
	// turned towards the lamp catches more of it, so a torch-lit wall shows its stones and not only its colours
	vec3 grows = dFdx(place) * dFdx(lm.x) + dFdy(place) * dFdy(lm.x);
	// lamps and leaves keep their faces flat: a lamp's grain is its light, and a leaf is too thin to have any
	if (glow < 0.5 && mark != MAT_LEAF) {
		vec3 flat_ = n;
		// worked metal is smooth, its picture's lines are colour more than depth, and a mirror shows every bump
		n = relief(n, matter > 1.5 ? 0.25 : 1.0);
		if (dot(grows, grows) > 1e-12) {
			vec3 towards = normalize(normalize(grows) + flat_ * 0.5);
			// held to a modest swing: with the grain, the lamp and the clarity all at work, more reads as gravel, not stone
			float side = clamp(dot(n, towards) / max(dot(flat_, towards), 0.25), 0.72, 1.28);
			light.x *= mix(1.0, side, 0.6 * LAMP_SIDE * smoothstep(0.05, 0.3, lm.x));
		}
	}
#endif
	gl_FragData[1] = vec4(n * 0.5 + 0.5, 1.0);
	// the third number holds either how much it shines (upper half) or what kind of matter it is (lower half)
	gl_FragData[2] = vec4(light, shine > 0.0 ? 0.5 + shine * 0.5 : kind * 0.4, 1.0);
	// how smooth it is and whether it is metal, packed as surface.glsl reads it
	float surface = matter > 1.5 ? 0.5 + 0.5 * (0.32 + 0.18 * bright) : matter > 0.5 ? 0.5 * 0.55 : 0.0;
#ifdef PBR_PACK
	// a resource pack that says what its blocks are made of is taken at its word
	vec4 told = texture(specular, uv);
	if (told.r > 0.0 || told.g > 0.0) {
		surface = told.g > 0.898 ? 0.5 + 0.5 * told.r : 0.5 * told.r;
	}
#endif
	gl_FragData[3] = vec4(ao, mark / 255.0, surface, 1.0);
}

#endif
