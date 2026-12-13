shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms scale;
uniform int around_type : hint_enum("Center", "Point") = 0;

void fragment() {
	float ping_pong_animation = ping_pong_0_1(TIME, 0.3);
	
	vec2 uv_around_center = uv_scale(UV, vec2(0.5, 0.5), vec2(mix(0.2, 1.0, ping_pong_animation)));
	vec2 uv_around_point = uv_scale(UV, vec2(0.0, 0.5), vec2(mix(0.0, 1.0, ping_pong_animation), 0.5));
	
	vec2 uv_final = around_type == 0 ? uv_around_center : uv_around_point;
	
	sdf_shape_params params;
	params.glow_min = 0.0;
	params.glow_max = 0.1;
	params.is_stroke_thickness_relative_to_size = true;
	params.stroke_thickness = 0.1;
	
	sdf_shape_result box = sdf_box(uv_final, vec2(1.0), params, vec4(0.0), 0.0, true);
	COLOR = vec4(vec3(1.0), box.fill);
}
