shader_type canvas_item;

uniform vec2 center;
uniform float radius;
varying vec2 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	COLOR.a *= 1.0 - smoothstep(radius - 1.0, radius, distance(local_position, center));
}
