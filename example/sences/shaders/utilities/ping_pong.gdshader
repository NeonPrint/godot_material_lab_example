shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms ping_pong_demo;
uniform int mode : hint_enum("LinearGradient", "AngleGradient") = 0;

void fragment() {
	float anim = stepped_gradient(ping_pong_0_1(TIME, 0.1), 4.0).range;

	float val = 0.0;
	if (mode == 0) {
		float g0 = UV.x;
		float g1 = ping_pong(UV.x, 1.0, 1.0).result;
		float g2 = ping_pong(UV.x, 2.0, 1.0).result;
		float g3 = ping_pong(UV.x, 4.0, 1.0).result;
		val = gradient_4_float(anim, g0, g1, g2, g3, 0.0, 1.0 / 3.0, 2.0 / 3.0, 1.0);
	} else {
		float angle = polar_coordinates(UV).angle_gradient;
		float g1 = ping_pong(angle, 1.0, 1.0).result;
		float g2 = ping_pong(angle, 3.0, 1.0).result;
		float g3 = ping_pong(angle, 6.0, 1.0).result;
		val = gradient_4_float(anim, angle, g1, g2, g3, 0.0, 1.0 / 3.0, 2.0 / 3.0, 1.0);
	}

	COLOR = vec4(vec3(val), 1.0);
}
