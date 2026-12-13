shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms liquid_fill;
uniform float fill_amount : hint_range(0.0, 1.0) = 0.7;
uniform vec3 liquid_color_1 : source_color = vec3(0.0, 1.0, 0.525);
uniform vec3 liquid_color_2 : source_color = vec3(1.0, 0.808, 0.282);

group_uniforms background;
uniform vec3 bg_color : source_color = vec3(0.820, 1.0, 0.980);

group_uniforms bubbles;
uniform vec3 bubbles_additive_color : source_color = vec3(0.0, 1.0, 0.353);
uniform float bubbles_tiling = 10.0;
uniform float bubble_outline_thickness = 0.01;
uniform float bubble_fill_opacity = 0.2;
uniform float bubble_min_speed = 0.3;
uniform float bubble_max_speed = 1.0;
uniform float bubble_start_size = 0.2;
uniform float bubble_middle_size = 1.0;
uniform float bubble_end_size = 0.4;
uniform float bubble_horizontal_wiggle = 0.2;
uniform float bubble_start_opacity = 1.0;
uniform float bubble_end_opacity = 0.0;

vec3 _srgb_to_linear(vec3 srgb) {
	vec3 low = srgb / 12.92;
	vec3 high = pow((srgb + 0.055) / 1.055, vec3(2.4));
	return mix(low, high, step(vec3(0.04045), srgb));
}

vec3 _linear_to_srgb(vec3 linear_color) {
	vec3 low = linear_color * 12.92;
	vec3 high = 1.055 * pow(max(linear_color, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055;
	return mix(low, high, step(vec3(0.0031308), linear_color));
}

void fragment() {
	vec2 uv = uv_scale(UV, vec2(0.5), vec2(0.9));

	sdf_shape_params container_params;
	container_params.glow_min = 0.0;
	container_params.glow_max = 0.02;
	container_params.stroke_thickness = 0.1;
	container_params.is_stroke_thickness_relative_to_size = true;
	float circle_alpha = sdf_circle(uv, 1.0, container_params).fill;

	vec2 warped_uv = clamp(
			uv_wave_warp(uv, 0.0, loop_0_1(TIME, 0.3), 2.0, 0.0, 0.0, 0.02).warped_uvs,
			vec2(0.0),
			vec2(1.0));
	float fill_edge = 1.0 - fill_amount;
	float fill_alpha = smoothstep(fill_edge, fill_edge + 0.01, warped_uv.y);

	vec3 liquid_col_lin = mix(
			_srgb_to_linear(liquid_color_2),
			_srgb_to_linear(liquid_color_1),
			uv.y);
	vec3 base_col_lin = mix(_srgb_to_linear(bg_color), liquid_col_lin, fill_alpha);

	vec2 col_id = floor(uv * bubbles_tiling) * vec2(1.0, 0.0);
	float vertical_noise = random(col_id, 1.0).d1;
	float bubble_speed = mix(bubble_min_speed, bubble_max_speed, vertical_noise);
	float lifetime = loop_0_1(TIME, bubble_speed) * fill_amount;

	vec2 tiled_uv = uv_pattern(uv, vec2(bubbles_tiling, 1.0)).scaled_pattern_uvs;
	float wiggle = mix(
			bubble_horizontal_wiggle,
			-bubble_horizontal_wiggle,
			ping_pong(lifetime, 1.0, 1.0).result);
	float rise = mix(bubbles_tiling * -0.5, bubbles_tiling * 0.5, lifetime);
	vec2 moved_uv = uv_translate_raw(tiled_uv, vec2(wiggle, rise));

	float norm_life = lifetime / max(fill_amount, 0.0001);
	float bubble_size = gradient_3_float(
			norm_life,
			bubble_start_size,
			bubble_middle_size,
			bubble_end_size,
			0.0,
			0.5,
			1.0);
	vec2 bubble_uv = uv_scale(moved_uv, vec2(0.5), vec2(bubble_size));

	sdf_shape_params bubble_params;
	bubble_params.glow_min = 0.0;
	bubble_params.glow_max = 0.1;
	bubble_params.stroke_thickness = bubble_outline_thickness;
	bubble_params.is_stroke_thickness_relative_to_size = true;
	sdf_shape_result bubble_circle = sdf_circle(bubble_uv, 0.5, bubble_params);
	float bubbles_mask = max(bubble_circle.fill * bubble_fill_opacity, bubble_circle.outline);

	float bubble_opacity = mix(bubble_start_opacity, bubble_end_opacity, lifetime);
	vec3 final_col_lin = clamp(
			base_col_lin + bubbles_mask * _srgb_to_linear(bubbles_additive_color) * bubble_opacity,
			vec3(0.0),
			vec3(1.0));

	COLOR = vec4(_linear_to_srgb(final_col_lin), circle_alpha);
}
