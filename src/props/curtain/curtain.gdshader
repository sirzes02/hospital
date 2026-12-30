shader_type spatial;
render_mode cull_disabled;
// A hospital curtain: the mesh is flat, and here it gets its folds and the wind.

uniform vec3 color : source_color = vec3(0.45, 0.55, 0.5);
// The size of the mesh, in meters
uniform vec2 size = vec2(2.4, 2.1);
uniform float folds = 14.0;
uniform float fold_depth : hint_range(0.0, 0.2) = 0.04;
// How far the wind pushes the bottom, in meters
uniform float wind : hint_range(0.0, 0.5) = 0.15;
// Old stains: a noise texture
uniform sampler2D stains : repeat_enable, filter_linear_mipmap;

// How far a point of the cloth is from the flat mesh, in meters
float shape(vec2 uv) {
	// The folds are not all the same: the sine inside moves them
	float fold = sin(uv.x * TAU * folds + sin(uv.x * 17.0) * 1.5) * fold_depth;
	// The wind comes and goes, and a wave goes down the cloth
	float gust = 0.6 + 0.4 * sin(TIME * 0.7) * sin(TIME * 0.31);
	float wave = sin(TIME * 1.6 - uv.y * 2.5 + uv.x * 4.0);
	// The top hangs from the rail: it does not move
	float loose = uv.y * uv.y;
	return fold * mix(0.6, 1.0, uv.y) + wave * gust * wind * loose;
}

void vertex() {
	// A bit to the right and a bit down, to know the slope here
	float step_size = 0.002;
	float here = shape(UV);
	float right = shape(UV + vec2(step_size, 0.0));
	float down = shape(UV + vec2(0.0, step_size));
	vec2 slope = vec2(right - here, here - down) / (step_size * size);

	VERTEX.z += here;
	NORMAL = normalize(vec3(-slope, 1.0));
}

void fragment() {
	// Dirty water climbs from the bottom, and the rest is only a bit gray
	float cloud = texture(stains, UV).r;
	float stain = smoothstep(0.6, 1.3, UV.y + cloud * 0.5);
	vec3 cloth = color * mix(0.8, 1.0, cloud) * mix(vec3(1.0), vec3(0.5, 0.36, 0.22), stain);

	ALBEDO = cloth;
	ROUGHNESS = 0.95;
	// The light that goes through the cloth from behind
	BACKLIGHT = cloth * 0.5;
}
