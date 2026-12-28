shader_type canvas_item;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

// Catmull-Rom interpolation keeps fine lines sharp between source pixels.
vec4 weights(float t) {
	float s = 1.0 - t;
	return vec4(-t*s*s, 2.0 - 5.0*t*t + 3.0*t*t*t,
		2.0 - 5.0*s*s + 3.0*s*s*s, -s*t*t) * 0.5;
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE - 0.5;
	vec4 wx = weights(fract(p.x));
	vec4 wy = weights(fract(p.y));
	ivec2 base = ivec2(floor(p));
	ivec2 last = textureSize(TEXTURE, 0) - ivec2(1);
	vec4 sum = vec4(0.0);
	vec4 low = vec4(1.0);
	vec4 high = vec4(0.0);
	for (int y = 0; y < 4; y++) {
		for (int x = 0; x < 4; x++) {
			ivec2 pos = clamp(base + ivec2(x-1, y-1), ivec2(0), last);
			vec4 c = texelFetch(TEXTURE, pos, 0);
			// Interpolate in premultiplied alpha to avoid fringes on makeup.
			c.rgb *= c.a;
			sum += c * wx[x] * wy[y];
			if (x >= 1 && x <= 2 && y >= 1 && y <= 2) {
				low = min(low, c);
				high = max(high, c);
			}
		}
	}
	sum = clamp(sum, low, high);
	COLOR = tint * vec4(sum.rgb / max(sum.a, 0.00001), sum.a);
}
