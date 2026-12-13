shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms sectors;
uniform int example_type : hint_enum("Spinner", "DynamicSectors") = 0;

void fragment() {
	float opacity = 0.0;

	if (example_type == 0) {
		float motion = ease_out_cubic(ping_pong_0_1(TIME, 0.3));
		opacity = uv_sectors_mask(UV, 2.0, 0.8, 0.95, 0.05, 3.0, motion, false).sectors;
	} else {
		float value = mix(0.0, 12.0, sine_time_0_1(TIME, 0.15));
		opacity = uv_sectors_mask(UV, value, 0.8, 0.97, 0.05, 2.0, value, false).sectors;
	}

	COLOR = vec4(vec3(1.0), opacity);
}
