shader_type canvas_item;
uniform vec4 top : source_color;
uniform vec4 bottom : source_color;
uniform float extent;
uniform bool tint_all = false;
varying float height_fraction;

void vertex() {
	height_fraction = VERTEX.y / extent;
}

void fragment() {
	if (tint_all || (COLOR.r < 0.7 && COLOR.b > 0.3)) {
		COLOR.rgb = mix(top.rgb, bottom.rgb, clamp(height_fraction, 0.0, 1.0));
	}
}
