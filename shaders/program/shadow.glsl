/**
 * The world as the sun sees it, for shadows.
 */
#include "/lib/settings.glsl"

#ifdef VSH

out vec2 uv;
out float seen;

in vec2 mc_Entity;
in vec2 mc_midTexCoord;

uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;
uniform float rainStrength;

#include "/lib/wind.glsl"

vec3 shadowBend(vec3 clip) {
	float stretch = length(clip.xy) * 0.88 + 0.12;
	return vec3(clip.xy / stretch, clip.z * 0.2);
}

void main() {
	uv = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	// water casts no shadow: the sea floor would go black under it
	seen = int(mc_Entity.x + 0.5) == ID_WATER ? 0.0 : 1.0;
	int id = int(mc_Entity.x + 0.5);
	vec4 clip = ftransform();
	// what sways in the world sways in its shadow; the sky over it is not known here, so open ground is assumed
	vec3 place = (shadowModelViewInverse * (gl_ModelViewMatrix * gl_Vertex)).xyz;
	vec3 push = sway(place + cameraPosition, id, gl_MultiTexCoord0.y < mc_midTexCoord.y ? 1.0 : 0.0, 1.0);
	if (dot(push, push) > 0.0) {
		clip = gl_ProjectionMatrix * (shadowModelView * vec4(place + push, 1.0));
	}
	clip.xyz = shadowBend(clip.xyz);
	gl_Position = clip;
}

#else

in vec2 uv;
in float seen;

uniform sampler2D gtexture;

void main() {
	if (seen < 0.5 || texture(gtexture, uv).a < 0.1) {
		discard;
	}
	gl_FragData[0] = vec4(1.0);
}

#endif
