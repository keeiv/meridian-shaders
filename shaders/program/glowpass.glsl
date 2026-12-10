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
uniform sampler2D colortex7;
uniform sampler2D depthtex0;
uniform float frameTime;

/*
const bool colortex0MipmapEnabled = true;
const int colortex7Format = R16F;
const bool colortex7Clear = false;
*/

/* RENDERTARGETS: 4,7 */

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
	// how bright the whole view is, as the eye has come to feel it: it follows the view over a second or so instead of
	// jumping when the head turns
	float now = dot(textureLod(colortex0, vec2(0.5), 12.0).rgb, vec3(0.2126, 0.7152, 0.0722));
	float felt = texture(colortex7, vec2(0.5)).r;
	felt = felt > 0.0 && felt < 60000.0 ? mix(felt, now, 1.0 - exp(-frameTime * 1.6)) : now;
	gl_FragData[1] = vec4(felt, 0.0, 0.0, 1.0);
}

#endif
