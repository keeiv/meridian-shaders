/**
 * How shut in each place is by what stands close around it: the corner of a room, the foot of a wall, the ground
 * under a creature. The game's own shading only knows whole blocks; this looks at what is drawn. Kept apart from the
 * lighting so the next pass can smooth it.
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

uniform sampler2D colortex1;
uniform sampler2D colortex3;
uniform sampler2D depthtex0;

/*
const int colortex6Format = R8;
const vec4 colortex6ClearColor = vec4(1.0, 1.0, 1.0, 1.0);
*/

/* RENDERTARGETS: 6 */

vec3 viewAt(vec2 at, float depth) {
	vec4 clip = gbufferProjectionInverse * vec4(vec3(at, depth) * 2.0 - 1.0, 1.0);
	return clip.xyz / clip.w;
}

// an ordered pattern over four by four pixels: the next pass smooths over exactly that square, so it leaves no grain
float bayer4(vec2 p) {
	ivec2 i = ivec2(mod(p, 4.0));
	int[16] grid = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(grid[i.x + i.y * 4]) + 0.5) / 16.0;
}

void main() {
	float depth = texture(depthtex0, uv).r;
	float mark = floor(texture(colortex3, uv).g * 255.0 + 0.5);
	// the sky, the hand and what was finished where it was drawn are left open
	if (depth >= 1.0 || depth < 0.56 || mark == MAT_DONE || CORNER_SHADE <= 0.0) {
		gl_FragData[0] = vec4(1.0);
		return;
	}
	vec3 view = viewAt(uv, depth);
	float far_ = -view.z;
	if (far_ > 96.0) {
		gl_FragData[0] = vec4(1.0);
		return;
	}
	vec3 normal = mat3(gbufferModelView) * normalize(texture(colortex1, uv).rgb * 2.0 - 1.0);
	// a frame of the surface, turned a different way at each pixel of the pattern
	float turn = bayer4(gl_FragCoord.xy) * 6.2831853;
	vec3 side = normalize(cross(normal, abs(normal.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
	vec3 other = cross(normal, side);
	float reach = 0.85;
	float shut = 0.0;
	float weight = 0.0;
	for (int i = 0; i < 8; i++) {
		// spread over the half of space the surface faces, nearer ones counted more
		float angle = float(i) * 2.39996 + turn;
		float lean = (float(i) + 0.5) / 8.0;
		vec3 way = normalize(side * cos(angle) * sqrt(1.0 - lean) + other * sin(angle) * sqrt(1.0 - lean) + normal * (0.25 + 0.75 * lean));
		float length_ = reach * mix(0.15, 1.0, fract(float(i) * 0.618 + bayer4(gl_FragCoord.yx)));
		vec3 probe = view + way * length_;
		vec4 clip = gbufferProjection * vec4(probe, 1.0);
		vec2 at = clip.xy / clip.w * 0.5 + 0.5;
		if (at.x < 0.0 || at.x > 1.0 || at.y < 0.0 || at.y > 1.0) {
			continue;
		}
		float found = texture(depthtex0, at).r;
		if (found < 0.56) {
			// the hand is no wall
			continue;
		}
		vec3 surface = viewAt(at, found);
		float inFront = surface.z - probe.z;
		// only what is close behind the probe shuts the place in: a wall far in front of it does not
		float close = 1.0 - smoothstep(reach * 0.6, reach * 1.6, abs(surface.z - view.z));
		shut += smoothstep(0.02, 0.10, inFront) * close;
		weight += 1.0;
	}
	float open = weight > 0.0 ? 1.0 - shut / weight : 1.0;
	// a wider look as well, a few blocks out: the foot of a wall, the far side of a narrow lane and the inside of a room
	// sit a little deeper in than open ground, which is what keeps a shaded face from reading as one flat sheet
	float wide = 3.2;
	float shutWide = 0.0;
	float weightWide = 0.0;
	for (int i = 0; i < 5; i++) {
		float angle = float(i) * 2.39996 + turn + 1.3;
		float lean = (float(i) + 0.5) / 5.0;
		vec3 way = normalize(side * cos(angle) * sqrt(1.0 - lean) + other * sin(angle) * sqrt(1.0 - lean) + normal * (0.3 + 0.7 * lean));
		vec3 probe = view + way * wide * mix(0.35, 1.0, fract(float(i) * 0.618 + bayer4(gl_FragCoord.yx)));
		vec4 clip = gbufferProjection * vec4(probe, 1.0);
		vec2 at = clip.xy / clip.w * 0.5 + 0.5;
		if (at.x < 0.0 || at.x > 1.0 || at.y < 0.0 || at.y > 1.0) {
			continue;
		}
		float found = texture(depthtex0, at).r;
		if (found < 0.56) {
			continue;
		}
		vec3 surface = viewAt(at, found);
		float close = 1.0 - smoothstep(wide * 0.6, wide * 1.6, abs(surface.z - view.z));
		shutWide += smoothstep(0.05, 0.4, surface.z - probe.z) * close;
		weightWide += 1.0;
	}
	open *= weightWide > 0.0 ? 1.0 - 0.6 * shutWide / weightWide : 1.0;
	// it thins out with distance, where it would only be a smudge
	open = mix(open, 1.0, smoothstep(48.0, 96.0, far_));
	gl_FragData[0] = vec4(open, 0.0, 0.0, 1.0);
}

#endif
