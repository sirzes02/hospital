shader_type spatial;
// The glass of an old lamp: gas that moves inside, and two burnt ends.

uniform vec3 color : source_color = vec3(0.4, 1.0, 0.6);
uniform float brightness : hint_range(0.0, 16.0) = 1.2;
// Gray clouds: a noise texture that repeats without a seam
uniform sampler2D gas : repeat_enable;
// How much electricity gets here, from 0 to 1. Each lamp has its own
instance uniform float power : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	float cloud = texture(gas, UV + vec2(TIME * 0.3, 0.0)).r;
	float left = smoothstep(0.0, 0.15, UV.x);
	float right = 1.0 - smoothstep(0.85, 1.0, UV.x);

	ALBEDO = vec3(0.05);
	ROUGHNESS = 0.2;
	EMISSION = color * brightness * power * left * right * mix(0.3, 1.0, cloud);
}
