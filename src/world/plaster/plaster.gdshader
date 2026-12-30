shader_type spatial;
// Old painted plaster, with damp stains that make it dark and shiny.

uniform sampler2D diffuse : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D normals : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
// Three maps in one picture: occlusion, roughness and metal
uniform sampler2D arm : repeat_enable, filter_linear_mipmap_anisotropic;
// Where the water is: a noise texture
uniform sampler2D damp : repeat_enable, filter_linear_mipmap;

// How many meters the pictures cover before they repeat
uniform float plaster_meters = 2.0;
uniform float damp_meters = 5.0;
uniform float relief : hint_range(0.0, 2.0) = 1.0;
// From 0, dry, to 1, all wet
uniform float wetness : hint_range(0.0, 1.0) = 0.4;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	// Which way is right and up in the picture, for a wall or for a floor
	vec3 side = abs(world_normal);
	vec3 right = side.x > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 up = side.y > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
	vec2 meters = vec2(dot(world_position, right), -dot(world_position, up));

	vec2 uv = meters / plaster_meters;
	vec3 maps = texture(arm, uv).rgb;

	// The damp comes from the ground: there is more of it near the floor
	float low = 1.0 - smoothstep(0.0, 1.5, world_position.y);
	float cloud = texture(damp, meters / damp_meters).r + low * 0.3;
	float dryness = 1.0 - wetness;
	float water = smoothstep(dryness - 0.1, dryness + 0.4, cloud);

	ALBEDO = texture(diffuse, uv).rgb * mix(1.0, 0.35, water);
	ROUGHNESS = mix(maps.g, 0.25, water);
	AO = maps.r;

	// The water fills the small holes: there is less relief under it
	vec2 slope = (texture(normals, uv).rg * 2.0 - 1.0) * relief * mix(1.0, 0.3, water);
	vec3 bumpy = normalize(world_normal + right * slope.x + up * slope.y);
	NORMAL = normalize((VIEW_MATRIX * vec4(bumpy, 0.0)).xyz);
}
