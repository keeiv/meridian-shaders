/**
 * The game's own sky, sun, moon and stars are left out: the deferred pass paints the sky.
 * What a mod draws into the sky is kept and laid over it.
 */
#include "/lib/settings.glsl"

#ifdef VSH

out vec2 uv;
out vec4 tint;

void main() {
	uv = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	tint = gl_Color;
	gl_Position = ftransform();
}

#else

in vec2 uv;
in vec4 tint;

uniform sampler2D gtexture;
uniform int renderStage;

/* RENDERTARGETS: 0,3 */

void main() {
#ifdef SKY_TEXTURED
	if (renderStage != MC_RENDER_STAGE_CUSTOM_SKY) {
		discard;
	}
	vec4 colour = texture(gtexture, uv) * tint;
	if (colour.a < 0.01) {
		discard;
	}
	gl_FragData[0] = vec4(pow(colour.rgb, vec3(2.2)) * colour.a, 1.0);
	gl_FragData[1] = vec4(1.0, MAT_DONE / 255.0, 0.0, 1.0);
#else
	discard;
#endif
}

#endif
