shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms slant;
uniform int slant_type : hint_enum("Horizontal", "Vertical") = 0;

void fragment() {
	float ping_pong_animation = ping_pong_0_1(TIME, 0.3);
	float amount = mix(-0.5, 0.5, ping_pong_animation);
	vec2 slant_amount = (slant_type == 0) ? vec2(amount, 0.0) : vec2(0.0, amount);

	vec2 slanted_uv = uv_slant(UV, slant_amount);

	sdf_shape_params box_params;
	box_params.glow_min = 0.0;
	box_params.glow_max = 0.01;
	box_params.stroke_thickness = 0.1;
	box_params.is_stroke_thickness_relative_to_size = true;
	sdf_shape_result box = sdf_box(slanted_uv, vec2(0.5), box_params, vec4(0.0), 0.0, false);

	COLOR = vec4(vec3(1.0), box.fill);
}
