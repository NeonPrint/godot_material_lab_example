shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms pixelate_demo;
uniform int mode : hint_enum("BaseUV", "OxoImage", "NumbersSDF") = 0;
uniform sampler2D oxo_texture : source_color, repeat_enable;
uniform sampler2D numbers_texture : source_color, repeat_enable;

void fragment() {
	if (mode == 0) {
		float blend = clamp(mix(-0.2, 1.2, ping_pong_0_1(TIME, 0.3)), 0.0, 1.0);
		vec2 puv = mix(UV, uv_pixelate(UV, 6.0), blend);
		COLOR = vec4(puv.x, puv.y, 0.0, 1.0);
	} else if (mode == 1) {
		float blend = clamp(mix(-0.5, 1.5, ping_pong_0_1(TIME, 0.2)), 0.0, 1.0);
		vec2 puv = mix(UV, uv_pixelate(UV, 40.0), blend);
		COLOR = texture(oxo_texture, puv);
	} else {
		float blend = clamp(switch_0_1(TIME, 0.2), 0.0, 1.0);
		vec2 puv = mix(UV, uv_pixelate(UV, 28.0), blend);
		vec4 tex = texture(numbers_texture, puv);

		float step_alpha = stepped_gradient(loop_0_1(TIME, 0.4), 3.0).range;
		float sdf_val = gradient_3_float(step_alpha, tex.r, tex.g, tex.b, 0.0, 0.5, 1.0);
		COLOR = vec4(vec3(1.0), smoothstep(0.2, 0.3, sdf_val));
	}
}
