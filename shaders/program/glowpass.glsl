/**
 * Picks out what is bright enough to glow, and lets the mist in front of it widen the glow.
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

uniform sampler2D colortex0;
uniform sampler2D depthtex0;

/* RENDERTARGETS: 4 */

void main() {
	vec3 colour = texture(colortex0, uv).rgb;
	float depth = texture(depthtex0, uv).r;
	float bright = max(colour.r, max(colour.g, colour.b));
	float over = smoothstep(0.85, 2.6, bright);
	float veil = 0.0;
	if (depth < 1.0 && depth > 0.56) {
		vec4 clip = gbufferProjectionInverse * vec4(vec3(uv, depth) * 2.0 - 1.0, 1.0);
		vec3 rel = mat3(gbufferModelViewInverse) * (clip.xyz / clip.w);
		veil = mistAmount(rel, sunDirection());
	}
	// a light seen through mist spreads further than one seen through clear air
	vec3 glow = colour * over * (1.0 + 2.2 * veil);
	gl_FragData[0] = vec4(min(glow, vec3(12.0)), 1.0);
}

#endif
