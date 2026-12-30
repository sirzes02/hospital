shader_type canvas_item;
// The eyes of the player: it takes the finished picture, and makes it worse.

// What is already drawn on the screen
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
// From 0, calm, to 1, terrified
uniform float fear : hint_range(0.0, 1.0) = 0.0;
// How much the center comes closer, like in a round glass
uniform float bulge : hint_range(0.0, 0.5) = 0.06;
// How far red and blue get from each other at the corners
uniform float color_split : hint_range(0.0, 0.05) = 0.006;
uniform float grain : hint_range(0.0, 0.3) = 0.04;
uniform float vignette : hint_range(0.0, 1.0) = 0.5;

// A number from 0 to 1 that looks random. The same point always gives the same
float random(vec2 point) {
	return fract(sin(dot(point, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 center = SCREEN_UV - 0.5;
	// 0 at the center of the screen, 1 at the corners
	float edge = dot(center, center) * 2.0;
	// The heart: short beats, only with fear
	float beat = pow(abs(sin(TIME * 3.0)), 8.0) * fear;

	vec2 uv = 0.5 + center * (1.0 - (bulge + beat * 0.05) * (1.0 - edge));
	vec2 split = center * edge * color_split * (1.0 + fear * 3.0);
	vec3 color;
	color.r = texture(screen, uv - split).r;
	color.g = texture(screen, uv).g;
	color.b = texture(screen, uv + split).b;

	// The grain changes 24 times each second, like in the cinema
	float frame = mod(floor(TIME * 24.0), 100.0);
	float noise = random(floor(FRAGCOORD.xy / 2.0) + frame * 7.0) - 0.5;
	color += noise * grain * (1.0 + fear * 2.0);

	// With fear, the dark comes from the corners to the center
	float dark = min(vignette + fear * 0.5, 1.0);
	color *= 1.0 - dark * smoothstep(0.1 - fear * 0.1, 0.9 - fear * 0.5 - beat * 0.1, edge);

	COLOR = vec4(color, 1.0);
}
