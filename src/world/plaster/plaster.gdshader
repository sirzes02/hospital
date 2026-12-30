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

// How far the dirt has run down, from 0, clean, to 1
uniform float dirt : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dirt_color : source_color = vec3(0.4, 0.22, 0.12);
// The dirt starts here, in meters from the ground
uniform float ceiling_height = 3.0;
// Many thin columns: a noise texture that is read along one line
uniform sampler2D streaks : repeat_enable, filter_linear_mipmap;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

// How much dirt there is at a point of a wall, from 0 to 1
float dirt_at(vec2 meters, float fallen) {
	// The drops do not fall in a straight line
	float x = meters.x + (texture(damp, meters / 2.0).r - 0.5) * 0.04;
	// The same number in all the column: how far its drop gets
	float luck = texture(streaks, vec2(x / 3.0, 0.5)).r;
	float reach = smoothstep(0.3, 1.0, luck) * dirt * ceiling_height;
	// 1 at the ceiling, 0 where the drop is now
	float trail = 1.0 - smoothstep(0.0, reach + 0.01, fallen);
	// The long drops carry more dirt than the short ones
	return trail * smoothstep(0.0, 1.2, reach);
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

	// Only the walls: on the floor and the ceiling nothing runs down
	float wall = 1.0 - step(0.5, side.y);
	float stain = dirt_at(meters, ceiling_height - world_position.y) * wall;
	ALBEDO *= mix(vec3(1.0), dirt_color, stain);
	ROUGHNESS = mix(ROUGHNESS, 0.35, stain);

	// The water fills the small holes: there is less relief under it
	vec2 slope = (texture(normals, uv).rg * 2.0 - 1.0) * relief * mix(1.0, 0.3, water);
	vec3 bumpy = normalize(world_normal + right * slope.x + up * slope.y);
	NORMAL = normalize((VIEW_MATRIX * vec4(bumpy, 0.0)).xyz);
}
