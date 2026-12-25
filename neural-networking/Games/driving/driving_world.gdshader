shader_type spatial;

uniform vec3 color_a : source_color = vec3(0.28, 0.28, 0.29);
uniform vec3 color_b : source_color = vec3(0.23, 0.23, 0.24);
uniform float tile_size = 4.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 tile = floor(world_pos.xz / tile_size);
	ALBEDO = mod(tile.x + tile.y, 2.0) < 1.0 ? color_a : color_b;
	ROUGHNESS = 0.9;
}