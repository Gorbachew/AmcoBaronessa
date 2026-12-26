shader_type canvas_item;
render_mode unshaded;

uniform sampler2D silhouette : hint_screen_texture, repeat_disable, filter_linear_mipmap;

void fragment() {
	// CanvasGroup stores the assembled figure with premultiplied alpha.
	vec4 figure = textureLod(silhouette, SCREEN_UV, 0.0);
	vec2 offset = SCREEN_PIXEL_SIZE * vec2(12.0, 9.0);
	float shadow = textureLod(silhouette, SCREEN_UV - offset, 4.0).a;
	float near_shadow = textureLod(silhouette, SCREEN_UV - offset * 0.45, 2.5).a;
	float edge = 1.0 - textureLod(silhouette, SCREEN_UV + offset, 4.0).a;
	figure.rgb *= mix(vec3(1.0), vec3(0.90, 0.84, 0.87), edge);
	float behind = (0.21 * shadow + 0.11 * near_shadow) * (1.0 - figure.a);
	figure.rgb += vec3(0.19, 0.055, 0.12) * behind;
	figure.a += behind;
	figure.rgb /= max(figure.a, 0.0001);
	COLOR *= figure;
}
