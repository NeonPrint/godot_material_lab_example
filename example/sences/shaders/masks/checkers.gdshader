shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms checkers;
uniform int example_type : hint_enum("Checkers", "AlternatingRotation") = 0;

void fragment() {
	float opacity = 0.0;

	if (example_type == 0) {
		float stepped = stepped_gradient(loop_0_1(TIME, 0.3), 3.0).range;
		float subdivisions = gradient_3_float(stepped, 2.0, 6.0, 10.0, 0.0, 0.5, 1.0);
		opacity = uv_checkerboard_mask(UV, vec2(subdivisions));
	} else {
		vec2 rotated_uv = uv_rotate(UV, vec2(0.5), 0.125);
		float checker = uv_checkerboard_mask(rotated_uv, vec2(4.0));
		float ease = ease_in_out_sine(ping_pong_0_1(TIME, 0.3));
		float rotation = mix(ease, -ease, checker) * 0.5;

		vec2 cell_uv = fract(rotated_uv * 4.0);
		vec2 box_uv = uv_rotate(cell_uv, vec2(0.5), rotation);

		sdf_shape_params box_params;
		box_params.glow_min = 0.0;
		box_params.glow_max = 0.05;
		box_params.stroke_thickness = 0.1;
		box_params.is_stroke_thickness_relative_to_size = true;
		// keep_aspect_ratio = false because cell_uv is discontinuous (fract).
		opacity = sdf_box(box_uv, vec2(0.75), box_params, vec4(0.0), 0.0, false).fill;
	}

	COLOR = vec4(vec3(1.0), opacity);
}
