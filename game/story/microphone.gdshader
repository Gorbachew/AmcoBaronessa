shader_type canvas_item;

uniform vec2 gaze = vec2(0.35, 1.0);
uniform float pull = 0.0;
uniform float slip = 0.0;

const vec2 SIZE = vec2(939.0, 1676.0);
const vec2 HEAD = vec2(535.0, 722.0);

void fragment() {
	vec2 p = UV * SIZE;
	if (p.y < 278.0) {
		float weight = 1.0 - smoothstep(151.0, 278.0, p.y);
		p -= weight * gaze * vec2(15.0, 11.0);
		p.y -= weight * (p.x - 430.0) * (0.09 * gaze.x + 0.14 * max(gaze.y, 0.0));
		vec2 eye = p.x < 455.0 ? vec2(426.0, 128.0) : vec2(487.0, 125.0);
		vec2 d = p - eye;
		d.y += d.x * 0.08;
		float mask = 1.0 - smoothstep(0.55, 1.0, length(d / vec2(14.0, 4.7)));
		p -= mask * gaze * vec2(5.0, 3.4);
	}
	vec4 base = texture(TEXTURE, p / SIZE);
	vec2 axis = normalize(vec2(-0.23, 1.0));
	vec2 across = vec2(axis.y, -axis.x);
	vec2 local = vec2(dot(p - HEAD, across), dot(p - HEAD, axis));
	float belt = 766.0 - 0.04 * (p.x - 535.0);
	if (pull > 0.0 && abs(local.x) < 33.0 && p.y < belt) {
		// Continue the jacket between the two sides of the original microphone.
		if (p.y > 692.0) {
			vec2 side = across * 32.0;
			vec2 center = HEAD + axis * local.y;
			vec4 cloth = mix(texture(TEXTURE, (center-side)/SIZE),
				texture(TEXTURE, (center+side)/SIZE), smoothstep(-32.0,32.0,local.x));
			float cover = (1.0-smoothstep(25.0,32.0,abs(local.x))) * smoothstep(692.0,698.0,p.y);
			base = mix(base,cloth,cover);
		}
		float y = local.y + pull + slip * 90.0;
		// Keep the original grille and collar, extending only the dark handle.
		float radius = max(length(vec2(local.x, max(y-1.0,0.0)+min(y+1.0,0.0))) - 22.5,
			abs(local.x) - 23.5);
		float edge = min(radius, max(abs(local.x)-15.0, 10.0-y));
		edge = max(edge, y-554.0);
		if (edge < 1.0) {
			float sample_y = min(y, 35.0);
			vec2 src = HEAD + across * local.x + axis * sample_y;
			vec4 mic = texture(TEXTURE, src/SIZE);
			float band = mod(y+12.0, 86.0);
			if (y > 40.0 && band < 4.0) {
				mic.rgb *= band < 2.0 ? 1.55 : 0.55;
			}
			base = mix(base, mic, 1.0-smoothstep(-1.0,1.0,edge));
		}
	}
	COLOR = base;
}
