/**
 * The last step: glow laid over the picture, light pressed into what a screen can show, and the print-like finish.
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

uniform sampler2D colortex0;
uniform sampler2D colortex5;
uniform sampler2D colortex7;
uniform float viewWidth;
uniform float viewHeight;
uniform float frameTimeCounter;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
uniform ivec2 eyeBrightnessSmooth;

// the picture shrunk down, for what lies around a point
const bool colortex0MipmapEnabled = true;

#include "/lib/woodland.glsl"

/*
const int colortex0Format = RGBA16F;
const int colortex1Format = RGB10_A2;
const int colortex2Format = RGBA8;
const int colortex3Format = RGBA8;
const int colortex4Format = RGBA16F;
const int colortex5Format = RGBA16F;
const vec4 colortex0ClearColor = vec4(0.0, 0.0, 0.0, 1.0);
const vec4 colortex3ClearColor = vec4(0.0, 0.0, 0.0, 1.0);
*/

// bright things roll off softly; nothing clips hard
vec3 press(vec3 x) {
	return (x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14);
}

float bayer4(vec2 p) {
	ivec2 i = ivec2(mod(p, 4.0));
	int index = i.x + i.y * 4;
	int[16] grid = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(grid[index]) + 0.5) / 16.0;
}

void main() {
	vec3 colour = texture(colortex0, uv).rgb;
	// each thing set a little apart from what lies around it, as the eye does: grass shows its blades and soil its
	// clods instead of one smooth colour, and nothing is outlined, since only the ratio to the surroundings moves
	vec2 step_ = 8.0 / vec2(viewWidth, viewHeight);
	vec3 weigh = vec3(0.2126, 0.7152, 0.0722);
	float around = 0.25 * (dot(textureLod(colortex0, uv + vec2(step_.x, step_.y), 4.0).rgb, weigh)
		+ dot(textureLod(colortex0, uv + vec2(-step_.x, step_.y), 4.0).rgb, weigh)
		+ dot(textureLod(colortex0, uv + vec2(step_.x, -step_.y), 4.0).rgb, weigh)
		+ dot(textureLod(colortex0, uv + vec2(-step_.x, -step_.y), 4.0).rgb, weigh));
	float here = dot(colour, weigh);
	float wood = woodland();
	// the valley is soft-edged by nature, and keeps a little more of its haze
	float ratio = (here + 0.002) / (around + 0.002);
	colour *= pow(clamp(ratio, 0.6, 1.7), CLARITY * mix(1.0, 0.75, wood));
	// the valley's lamps glow a little wider
	colour += texture(colortex5, uv).rgb * (0.36 + 0.12 * wood) * LAMP_GLOW;

	// the eye closes down in open daylight and among many lamps; in the dark it stays as it is, never
	// wider, or night and a room gone dark would not be dark
#if defined NETHER || defined END
	float exposure = 0.95;
#elif defined DUEL
	// fixed: when a lamp dies here the place is darker, and stays so
	float exposure = 0.95;
#else
	float height = normalize(mat3(gbufferModelViewInverse) * sunPosition).y;
	float bright = smoothstep(-0.10, 0.28, height) * smoothstep(0.0, 0.75, float(eyeBrightnessSmooth.y) / 240.0);
	float exposure = mix(0.74, 0.40, bright);
	exposure *= 1.0 - 0.20 * smoothstep(0.55, 1.0, float(eyeBrightnessSmooth.x) / 240.0);
	// a whole view of white sand, salt or snow closes the eye a little more, so the pale ground keeps its grain instead
	// of reading as paper; an ordinary view is never touched, and a dark one never opened
	float whole_ = texture(colortex7, vec2(0.5)).r * exposure;
	exposure *= clamp(pow(0.22 / max(whole_, 0.0001), 0.5), 0.75, 1.0);
#endif
	colour *= exposure;
	// pressed partly by brightness alone, so a bright surface keeps its own colour instead of bleaching
	float lum = dot(colour, vec3(0.2126, 0.7152, 0.0722));
	vec3 whole = colour * (press(vec3(lum)).r / max(lum, 0.0001));
	colour = clamp(mix(press(colour), whole, 0.55), 0.0, 1.0);

	// slate in the shadows, a little warmth kept in the lights, colour held back overall
	float grey = dot(colour, vec3(0.30, 0.56, 0.14));
	// colour is held back in the dark, where the eye sees little of it, and left whole in the light
	float held = mix(mix(0.84, 0.94, wood), mix(1.04, 1.08, wood), smoothstep(0.05, 0.55, grey));
	vec3 graded = mix(vec3(grey), colour, held);
	// in the valley the shadows are lifted towards lavender rather than slate, and the lights are a touch warmer
	vec3 slate = graded * vec3(0.93, 0.97, 1.03) + vec3(0.002, 0.004, 0.010);
	vec3 lavender = graded * vec3(0.98, 0.97, 1.04) + vec3(0.008, 0.007, 0.016);
	vec3 shade = mix(slate, lavender, wood);
	graded = mix(graded, shade, (1.0 - smoothstep(0.0, 0.5, grey)));
	graded = mix(graded, graded * mix(vec3(1.03, 1.00, 0.95), vec3(1.04, 1.01, 0.94), wood), smoothstep(0.55, 1.0, grey));
	colour = mix(colour, graded, GRADE);

	colour = pow(max(colour, vec3(0.0)), vec3(1.0 / 2.2));
	// a little more separation between light and shade than the curve alone gives
	colour = mix(colour, colour * colour * (3.0 - 2.0 * colour), mix(0.22, 0.12, wood) * GRADE);
	// the curve's shoulder flattens what is nearly white, and snow, sand and pale stone came out as one smooth sheet:
	// near the top the grain of the surface is laid back on, held small so the edge of a shadow never rings
	colour *= pow(clamp(ratio, 0.86, 1.14), 1.6 * CLARITY * smoothstep(0.55, 0.92, dot(colour, weigh)));

	vec2 mid = uv - 0.5;
#ifdef DUEL
	// the edges fall away a little more: the eye stays on the one in front
	colour *= 1.0 - dot(mid, mid) * 0.62 * VIGNETTE;
#else
	colour *= 1.0 - dot(mid, mid) * mix(0.34, 0.22, wood) * VIGNETTE;
#endif

	// a fine ordered grain, as on a printed plate; it also hides banding in the mist
	float grain = bayer4(gl_FragCoord.xy) - 0.5;
	colour += grain * (1.6 / 255.0) * GRAIN;

	gl_FragData[0] = vec4(colour, 1.0);
}

#endif
