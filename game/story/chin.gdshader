shader_type canvas_item;

uniform float amount : hint_range(0, 1);
uniform sampler2D locks : source_color;

// Portrait coordinates in the 939 × 1675 wardrobe base.
void fragment() {
	vec2 p = vec2(455.0, 167.0) + (UV - 0.5) * 334.0;
	float jaw = 1.0 - smoothstep(0.0, 77.0, abs(p.x - 456.0));
	float lift = smoothstep(222.0, 261.0, p.y) * (1.0 - smoothstep(274.0, 316.0, p.y));
	p.xy -= vec2((p.x - 456.0) * 0.18, 14.0) * jaw * lift * amount;
	vec4 face = texture(TEXTURE, p * TEXTURE_PIXEL_SIZE);
	vec4 hair = texture(locks, p * TEXTURE_PIXEL_SIZE);
	face.rgb = mix(face.rgb, hair.rgb, hair.a);
	face.a += (1.0 - face.a) * hair.a;
	vec3 glass = mix(vec3(1.0, 0.89, 0.82), vec3(0.72, 0.48, 0.58), UV.y);
	float mask = 1.0 - smoothstep(0.498, 0.5, distance(UV, vec2(0.5)));
	COLOR = vec4(mix(glass, face.rgb, face.a), mask);
}
