shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms polar_coordinates;
uniform bool example_2 = false;
uniform float speed = 0.2;
uniform float grid_tiling = 6.0;
uniform float lerp_speed = 0.1;
uniform vec3 angle_line_color : source_color = vec3(1.0, 0.0, 0.0);
uniform vec3 grid_color : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 distance_line_color : source_color = vec3(0.0, 1.0, 0.0);

float generated_band(float coord, float width, float sharpness) {
	float dist = abs(fract(coord) - 0.5);
	float inv_norm = 1.0 - dist / max(width, 0.00001);
	return clamp(inv_norm / max(1.0 - sharpness, 0.00001), 0.0, 1.0);
}

void fragment() {
	if (example_2) {
		vec2 polar_uv = polar_coordinates(UV).radial_coordinates.yx;
		float morph_alpha = clamp(sine_time(TIME, lerp_speed) + 0.5, 0.0, 1.0);
		vec2 mixed_uv = mix(UV, polar_uv, morph_alpha);

		vec2 tiled = mixed_uv * grid_tiling;
		vec2 grid_wave = vec2(
				ping_pong(tiled.x, 1.0, 1.0).result,
				ping_pong(tiled.y, 1.0, 1.0).result);
		vec2 grid_lines = smoothstep(vec2(0.9), vec2(0.95), grid_wave);
		float grid = max(grid_lines.x, grid_lines.y);

		float scroll = loop_0_1(TIME, -0.5);
		float angle_line = generated_band(mixed_uv.x + scroll, 0.01, 0.8);
		float distance_line = generated_band(mixed_uv.y + scroll, 0.01, 0.8);

		vec3 color = mix(grid_color, angle_line_color, angle_line);
		color = mix(color, distance_line_color, distance_line);
		float opacity = max(max(grid, angle_line), distance_line);

		COLOR = vec4(color, opacity);
	} else {
		vec2 biased_uv = (UV - vec2(0.25)) * 2.0;
		vec2 polar_uv = polar_coordinates(biased_uv).radial_coordinates.yx;
		float morph_alpha = clamp(sine_time(TIME, speed) + 1.0, 0.0, 1.0);
		vec2 mixed_uv = mix(biased_uv, polar_uv, morph_alpha);

		float stripes = smoothstep(0.4, 0.44, ping_pong(mixed_uv.x * 5.0, 1.0, 1.0).result);

		const float thickness = 0.1;
		const float hardness = 0.02;
		float lower_edge = smoothstep(0.5 - thickness, 0.5 - thickness + hardness, mixed_uv.y);
		float upper_edge = 1.0 - smoothstep(0.5 + thickness - hardness, 0.5 + thickness, mixed_uv.y);
		float band = min(lower_edge, upper_edge);

		COLOR = vec4(vec3(1.0), min(stripes, band));
	}
}
