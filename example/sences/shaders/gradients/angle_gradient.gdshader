shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms angle_gradient;
uniform bool remapped = false;

void fragment() {
	float angle = polar_coordinates(UV).angle_gradient;
	float grad = remapped ? clamp(angle - 0.5, 0.0, 1.0) : angle;

	float threshold = ping_pong_0_1(TIME, 0.2);
	float preview_mask = clamp(ceil(grad - threshold), 0.0, 1.0);
	float preview_blend = min(0.5, switch_0_1(TIME, 0.1));

	COLOR = vec4(vec3(1.0), mix(grad, preview_mask, preview_blend));
}
