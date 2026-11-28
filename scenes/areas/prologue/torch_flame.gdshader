shader_type canvas_item;
// Turns the saturated (flame) pixels of a torch sprite from orange to blue by swapping red and blue.
// `blue` 0 = untouched orange, 1 = full blue. Greys and stone stay as they are.
uniform float blue : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 c = COLOR;
	float sat = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
	float w = smoothstep(0.18, 0.45, sat) * blue;
	vec3 swapped = vec3(c.b * 0.7 + c.g * 0.1, c.g * 0.95 + c.r * 0.08, min(c.r * 1.05 + c.g * 0.2, 1.0));
	COLOR = vec4(mix(c.rgb, swapped, w), c.a);
}
