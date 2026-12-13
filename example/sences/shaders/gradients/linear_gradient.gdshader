shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms linear_gradient;
uniform bool vertical = false;
uniform bool mirrored = false;

void fragment() {
	float base_gradient = vertical ? UV.y : UV.x;
	float grad = mirrored ? ping_pong(base_gradient, 1.0, 1.0).result : base_gradient;

	// Alternate between raw gradient and a 50% threshold-wipe preview.
	float threshold = ping_pong_0_1(TIME, 0.2);
	float preview_mask = clamp(ceil(grad - threshold), 0.0, 1.0);
	float preview_blend = min(0.5, switch_0_1(TIME, 0.1));

	COLOR = vec4(vec3(1.0), mix(grad, preview_mask, preview_blend));
}
