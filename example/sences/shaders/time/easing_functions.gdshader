shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms easing;
uniform int ease_type : hint_enum(
		"Linear",
		"EaseInSine",
		"EaseOutSine",
		"EaseInOutSine",
		"EaseInCubic",
		"EaseOutCubic",
		"EaseInOutCubic",
		"EaseInQuint",
		"EaseOutQuint",
		"EaseInOutQuint") = 0;
uniform float speed = 0.5;
uniform float circle_size = 0.1;

float evaluate_ease(float value, int mode) {
	switch (mode) {
		case 1:
			return ease_in_sine(value);
		case 2:
			return ease_out_sine(value);
		case 3:
			return ease_in_out_sine(value);
		case 4:
			return ease_in_cubic(value);
		case 5:
			return ease_out_cubic(value);
		case 6:
			return ease_in_out_cubic(value);
		case 7:
			return ease_in_quint(value);
		case 8:
			return ease_out_quint(value);
		case 9:
			return ease_in_out_quint(value);
		default:
			return value;
	}
}

void fragment() {
	float linear_time = loop_0_1(TIME, speed);
	float eased_time = evaluate_ease(linear_time, ease_type);

	vec2 start_pos = UV + vec2(0.5, -0.5);
	vec2 end_pos = UV + vec2(-0.5, 0.5);
	vec2 circle_uv = mix(start_pos, end_pos, vec2(linear_time, eased_time));

	sdf_shape_params circle_params;
	circle_params.glow_min = 0.0;
	circle_params.glow_max = 0.02;
	circle_params.stroke_thickness = 0.1;
	circle_params.is_stroke_thickness_relative_to_size = true;
	float circle = sdf_circle(circle_uv, circle_size, circle_params).fill;

	float curve_y = evaluate_ease(UV.x, ease_type);
	float inv_y = 1.0 - UV.y;
	float debug_line = smoothstep(curve_y - 0.01, curve_y, inv_y)
			- smoothstep(curve_y, curve_y + 0.01, inv_y);

	vec3 color = mix(vec3(1.0, 0.0, 0.648588), vec3(1.0), circle);
	float opacity = max(circle, debug_line);

	COLOR = vec4(color, opacity);
}
