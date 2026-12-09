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
#if defined OVERWORLD && defined SHADOWS
uniform sampler2D shadowtex0;
#include "/lib/shadow.glsl"
#endif

uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D colortex3;
uniform sampler2D depthtex0;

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
	vec3 colour = lit(albedo, normal, lm, ao, shine, leaf, sunDir, shade);
	if (!hand) {
		colour = withMist(colour, rel, sunDir, lm.x);
	}
	gl_FragData[0] = vec4(colour, 1.0);
}

#endif
