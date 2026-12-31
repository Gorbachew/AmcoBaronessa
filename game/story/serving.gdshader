shader_type canvas_item;

uniform bool lit = false;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 item = texture(TEXTURE, UV);
	float edge = 0.0;
	if (lit && item.a < 1.0) {
		for (int i = 0; i < 16; i++) {
			float angle = float(i) * TAU / 16.0;
			vec2 delta = vec2(cos(angle), sin(angle)) * TEXTURE_PIXEL_SIZE * 6.0;
			edge = max(edge, texture(TEXTURE, UV + delta).a);
		}
	}
	float shadow = texture(TEXTURE, UV - vec2(3.0, 9.0) * TEXTURE_PIXEL_SIZE).a * 0.25;
	vec4 under = mix(vec4(0.35, 0.08, 0.14, shadow), vec4(1.0, 0.95, 0.69, 1.0), edge);
	COLOR = vec4(mix(under.rgb, item.rgb, item.a), max(under.a, item.a)) * tint;
}
