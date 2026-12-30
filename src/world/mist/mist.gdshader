shader_type fog;
// Cold mist that crawls over the floor.

uniform vec3 color : source_color = vec3(0.75, 0.85, 0.9);
uniform float density : hint_range(0.0, 8.0) = 4.0;
// How high it gets, in meters
uniform float height : hint_range(0.1, 2.0) = 0.6;
// How many meters the noise covers before it repeats
uniform float cloud_meters = 4.0;
// Clouds in three dimensions
uniform sampler3D clouds : repeat_enable;

void fog() {
	// The clouds go along the corridor, and slowly up
	vec3 wind = vec3(0.02, -0.01, 0.05) * TIME;
	float cloud = texture(clouds, WORLD_POSITION / cloud_meters + wind).r;
	// All of it on the floor, nothing at its height
	float low = 1.0 - smoothstep(0.0, height, WORLD_POSITION.y);

	DENSITY = density * low * smoothstep(0.35, 0.75, cloud);
	ALBEDO = color;
}
