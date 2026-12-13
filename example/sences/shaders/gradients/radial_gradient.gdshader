shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms radial_gradient;
uniform bool ring = true;

void fragment() {
	sdf_shape_params shape_params;
	shape_params.glow_min = 0.0;
	shape_params.glow_max = 0.5;
	shape_params.stroke_thickness = 0.1;
	shape_params.is_stroke_thickness_relative_to_size = true;

	sdf_shape_result circle = sdf_circle(UV, 0.5, shape_params);
	float grad = ring ? circle.outline : circle.fill;

	float threshold = ping_pong_0_1(TIME, 0.2);
	float preview_mask = clamp(ceil(grad - threshold), 0.0, 1.0);
	float preview_blend = min(0.5, switch_0_1(TIME, 0.1));

	COLOR = vec4(vec3(1.0), mix(grad, preview_mask, preview_blend));
}
