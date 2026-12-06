/**
 * Spreads the glow: several widths of blur gathered into one soft halo.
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

uniform sampler2D colortex4;
uniform float viewWidth;
uniform float viewHeight;

const bool colortex4MipmapEnabled = true;

/* RENDERTARGETS: 5 */

// one width of blur: the smaller copy of the picture, read at nine places so its squares do not show
vec3 width(float level, float weight) {
	vec2 step_ = exp2(level) / vec2(viewWidth, viewHeight);
	vec3 sum = textureLod(colortex4, uv, level).rgb * 4.0;
	sum += textureLod(colortex4, uv + vec2(step_.x, 0.0), level).rgb * 2.0;
	sum += textureLod(colortex4, uv - vec2(step_.x, 0.0), level).rgb * 2.0;
	sum += textureLod(colortex4, uv + vec2(0.0, step_.y), level).rgb * 2.0;
	sum += textureLod(colortex4, uv - vec2(0.0, step_.y), level).rgb * 2.0;
	sum += textureLod(colortex4, uv + step_, level).rgb;
	sum += textureLod(colortex4, uv - step_, level).rgb;
	sum += textureLod(colortex4, uv + vec2(step_.x, -step_.y), level).rgb;
	sum += textureLod(colortex4, uv + vec2(-step_.x, step_.y), level).rgb;
	return sum / 16.0 * weight;
}

void main() {
	vec3 glow = width(2.0, 0.30) + width(3.0, 0.26) + width(4.0, 0.20) + width(5.0, 0.14) + width(6.0, 0.10);
	gl_FragData[0] = vec4(glow, 1.0);
}

#endif
