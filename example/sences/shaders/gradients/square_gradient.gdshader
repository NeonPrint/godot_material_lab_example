shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms square_gradient;
uniform bool frame = true;

void fragment() {
	float base_gradient = square_gradient(UV);

	sdf_shape_params shape_params;
	shape_params.glow_min = 0.0;
	shape_params.glow_max = 0.01;
	shape_params.stroke_thickness = 0.15;
	shape_params.is_stroke_thickness_relative_to_size = true;
	sdf_shape_result box = sdf_box(UV, vec2(1.0), shape_params, vec4(0.0), 0.0, true);

	float grad = frame ? min(base_gradient, box.outline) : base_gradient;

	float threshold = ping_pong_0_1(TIME, 0.2);
	float preview_mask = clamp(ceil(grad - threshold), 0.0, 1.0);
	float preview_blend = min(0.5, switch_0_1(TIME, 0.1));

	COLOR = vec4(vec3(1.0), mix(grad, preview_mask, preview_blend));
}
