shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms skew;
uniform sampler2D source_texture : source_color, repeat_enable;
uniform bool example_1 = true;
uniform float speed = 0.2;
uniform float scale = 0.7;

void fragment() {
	vec2 scaled_uv = uv_scale(UV, vec2(0.5), vec2(scale));
	float skew_rotation = loop_0_1(TIME, speed);

	if (example_1) {
		float mask = uv_alpha_mask(scaled_uv, skew_rotation, 0.2, 0.0, 0.02);
		COLOR = vec4(vec3(1.0), mask);
	} else {
		vec2 skewed_uv = uv_skew(scaled_uv, skew_rotation, 0.2);
		COLOR = texture(source_texture, skewed_uv);
	}
}
