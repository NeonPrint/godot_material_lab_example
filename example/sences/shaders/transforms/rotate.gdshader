shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms rotate;
uniform int rotate_type : hint_enum("Center", "Edge", "Corner") = 0;

void fragment() {
	// Scale UVs
	vec2 scale_uv = uv_scale(UV, vec2(0.5), vec2(0.5));

	// Animation (0-1 loop at speed 0.3)
	float animation = loop_0_1(TIME, 0.3);

	// Draw a grid to visualize center of rotation
	vec2 constant_bias_scale = 2.0 * (UV - vec2(0.5));
	vec2 grid_coord = step(constant_bias_scale, vec2(0.02)) - step(constant_bias_scale, vec2(0.0));
	float grid = max(grid_coord.x, grid_coord.y);

	// Example 1: Rotate around center
	vec2 rotate_around_center = uv_rotate(scale_uv, vec2(0.5, 0.5), animation);

	// Example 2: Rotate around an edge (local point)
	vec2 rotate_around_edge = uv_rotate(scale_uv, vec2(0.5, 0.0), animation);

	// Example 3: Rotate around a corner (space point)
	// Move the corner of the square to the center, then rotate around that corner.
	vec2 translated_uv = uv_translate_raw(scale_uv, vec2(0.5, 0.5));
	vec2 rotate_around_corner = uv_rotate(translated_uv, vec2(0.0, 1.0), animation);

	vec2 uv_final = rotate_around_center;
	switch (rotate_type) {
		case 0:
			uv_final = rotate_around_center;
			break;
		case 1:
			uv_final = rotate_around_edge;
			break;
		case 2:
			uv_final = rotate_around_corner;
			break;
	}

	// Render box and grid
	sdf_shape_params shape_params;
	shape_params.glow_min = 0.0;
	shape_params.glow_max = 0.01;
	shape_params.stroke_thickness = 0.1;
	shape_params.is_stroke_thickness_relative_to_size = true;
	sdf_shape_result box = sdf_box(uv_final, vec2(1.0), shape_params, vec4(0.0), 0.0, true);

	vec3 grid_color = vec3(1.0, 0.0, 0.916252);
	vec3 color = mix(grid_color, vec3(1.0), box.fill);
	float opacity = max(box.fill, grid);

	COLOR = vec4(color, opacity);
}
