shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms linear_time;
uniform float speed = 0.5;
uniform float circle_size = 0.2;

void fragment() {
	vec2 start_pos = vec2(UV.x + 0.4, UV.y);
	vec2 end_pos = vec2(UV.x - 0.4, UV.y);

	float t_loop = loop_0_1(TIME, speed);
	float t_ping_pong = ping_pong_0_1(TIME, speed);
	float t_switch = switch_0_1(TIME, speed);

	sdf_shape_params circle_params;
	circle_params.glow_min = 0.0;
	circle_params.glow_max = 0.02;
	circle_params.stroke_thickness = 0.1;
	circle_params.is_stroke_thickness_relative_to_size = true;

	vec2 top_uv = uv_translate_raw(mix(start_pos, end_pos, t_loop), vec2(0.0, 0.333));
	vec2 middle_uv = mix(start_pos, end_pos, t_ping_pong);
	vec2 bottom_uv = uv_translate_raw(mix(start_pos, end_pos, t_switch), vec2(0.0, -0.333));

	float top_circle = sdf_circle(top_uv, circle_size, circle_params).fill;
	float middle_circle = sdf_circle(middle_uv, circle_size, circle_params).fill;
	float bottom_circle = sdf_circle(bottom_uv, circle_size, circle_params).fill;

	float top_section_mask = step(UV.y, 0.333);
	float middle_section_mask = step(UV.y, 0.666);
	float circles = mix(
			mix(bottom_circle, middle_circle, middle_section_mask),
			top_circle,
			top_section_mask);

	sdf_shape_params bounds_params;
	bounds_params.glow_min = 0.0;
	bounds_params.glow_max = 0.01;
	bounds_params.stroke_thickness = 0.1;
	bounds_params.is_stroke_thickness_relative_to_size = true;
	float grid_bounds_mask = sdf_box(UV, vec2(0.8, 1.0), bounds_params, vec4(0.0), 0.0, true).fill;

	vec2 scaled_grid_uv = uv_scale(UV, vec2(0.0), vec2(0.8, 0.66));
	vec2 grid_box_uvs = uv_translate_raw(scaled_grid_uv, vec2(0.12, 0.0));

	vec2 grid_uv = uv_pattern(grid_box_uvs, vec2(2.0)).pattern_uvs;
	vec2 grid_lines = ceil(grid_uv) - ceil(grid_uv - vec2(0.04));
	float grid_pattern = max(grid_lines.x, grid_lines.y * 0.3);

	float line_coord = grid_box_uvs.x - t_loop;
	float line_alpha = min(ceil(line_coord) - ceil(line_coord - 0.016), grid_bounds_mask);

	float vertical_fade = ping_pong(UV.y, 1.0, 1.0).result;
	float grid_alpha = clamp(
			vertical_fade * (grid_pattern + grid_bounds_mask * 0.1 + line_alpha),
			0.0,
			1.0);

	vec3 color = mix(vec3(1.0), vec3(1.0, 0.0, 0.916252), line_alpha);
	float opacity = max(circles, grid_alpha);

	COLOR = vec4(color, opacity);
}
