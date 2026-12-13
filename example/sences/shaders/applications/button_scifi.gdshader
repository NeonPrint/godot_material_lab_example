shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms controls;
uniform float hovered : hint_range(0.0, 1.0) = 1.0;

group_uniforms colors;
uniform vec3 button_color_1 : source_color = vec3(0.196, 0.914, 1.0);
uniform vec3 button_color_2 : source_color = vec3(0.710, 0.957, 1.0);
uniform vec3 button_color_3 : source_color = vec3(0.0, 0.820, 0.878);
uniform float pos_color_1 = 0.0;
uniform float pos_color_2 = 0.526667;
uniform float pos_color_3 = 0.72;

group_uniforms shape;
uniform float slant_amount = 0.1;
uniform float button_size_x = 0.7;
uniform float button_size_x_hovered = 0.6;
uniform float button_size_y = 0.6;
uniform float button_size_y_hovered = 0.8;
uniform float button_x_offset = 0.0;
uniform float wave_repetitions = 8.0;
uniform float wave_speed = 0.1;

group_uniforms outline;
uniform vec3 outline_glow_color : source_color = vec3(0.588, 1.0, 0.878);
uniform float outline_glow_min = 0.2;
uniform float outline_glow_max = 0.346667;
uniform float outline_thickness = -0.15;
uniform float outline_height = 0.03;
uniform float outline_height_hovered = 0.8;
uniform float outline_opacity = 0.0;
uniform float outline_opacity_hovered = 1.5;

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
	float hover_eased = ease_out_sine(hovered);

	vec2 slanted_uv = uv_slant(UV, vec2(slant_amount, 0.0));
	vec2 translated_uv = uv_translate_raw(slanted_uv, vec2(button_x_offset, 0.0));
	vec2 btn_size = vec2(
			mix(button_size_x, button_size_x_hovered, hover_eased),
			mix(button_size_y, button_size_y_hovered, hover_eased));

	sdf_shape_params box_params;
	box_params.glow_min = 0.0;
	box_params.glow_max = 0.01;
	box_params.stroke_thickness = 0.1;
	box_params.is_stroke_thickness_relative_to_size = true;
	sdf_shape_result btn_box = sdf_box(translated_uv, btn_size, box_params, vec4(0.0), 0.0, false);

	float vertical_bounds = sdf_box(slanted_uv, vec2(1.5, btn_size.y), box_params, vec4(0.0), 0.0, false).fill;

	float wave = sdf_wave(btn_box.sdf, wave_repetitions, loop_0_1(TIME, wave_speed)).ping_pong;
	float edge_min = mix(0.5, 1.0, clamp(btn_box.sdf * 3.0, 0.0, 1.0));
	float wave_mask = smoothstep(edge_min, edge_min + 0.1, wave);
	float hovered_alpha = min(max(btn_box.fill, wave_mask), vertical_bounds);

	sdf_shape_params outline_params;
	outline_params.glow_min = outline_glow_min;
	outline_params.glow_max = outline_glow_max;
	outline_params.stroke_thickness = outline_thickness;
	outline_params.is_stroke_thickness_relative_to_size = true;
	float cur_outline_h = mix(outline_height, outline_height_hovered, hover_eased);
	float outline_box = sdf_box(UV, vec2(1.5, cur_outline_h), outline_params, vec4(0.0), 0.0, true).outline;
	float glow_outline = outline_box
			* mix(outline_opacity, outline_opacity_hovered, hover_eased)
			* ping_pong(UV.x, 1.0, 1.0).result;

	float opacity = clamp(mix(btn_box.fill, hovered_alpha, hover_eased) + glow_outline, 0.0, 1.0);

	vec3 base_col_lin = gradient_3(
			slanted_uv.x,
			_srgb_to_linear(button_color_1),
			_srgb_to_linear(button_color_2),
			_srgb_to_linear(button_color_3),
			pos_color_1,
			pos_color_2,
			pos_color_3);
	vec3 final_col_lin = clamp(
			base_col_lin + glow_outline * _srgb_to_linear(outline_glow_color),
			vec3(0.0),
			vec3(1.0));

	COLOR = vec4(_linear_to_srgb(final_col_lin), opacity);
}
