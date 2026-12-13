shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms controls;
uniform float hovered : hint_range(0.0, 1.0) = 0.0;

group_uniforms colors;
uniform vec3 button_color_default : source_color = vec3(0.0, 0.0, 0.0);
uniform vec3 button_color_hovered : source_color = vec3(0.984, 1.0, 0.0);
uniform vec3 outline_color : source_color = vec3(0.0, 0.0, 0.0);

group_uniforms box;
uniform float roundness = 0.5;
uniform float size_x = 0.92;
uniform float size_y = 0.4;
uniform float glow_max = 0.3;
uniform float skew_amount = 0.113333;
uniform float skew_rotation = 0.24;

group_uniforms warp;
uniform float amplitude_x = 0.0;
uniform float amplitude_y = 0.052;
uniform float frequency_x = 1.0;
uniform float frequency_y = 12.0;
uniform float wave_warp_speed = 0.1;
uniform float phase = 0.1;

group_uniforms outline;
uniform float vignette_size_default = 0.0;
uniform float vignette_size_hovered = 0.6;
uniform float outline_alpha = 1.0;
uniform float outline_wave_min = 0.1;
uniform float outline_wave_max = 0.4;

group_uniforms side_cut;
uniform float cut_angle_left = 0.02;
uniform float cut_angle_right = 0.49;
uniform float cut_amount = 0.12;
uniform float cut_feather = 0.05;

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
	vec2 skewed_uv = uv_skew(UV, skew_rotation, skew_amount);
	float motion = loop_0_1(TIME, wave_warp_speed);
	vec2 warped_uv = uv_wave_warp(
			skewed_uv,
			phase,
			motion,
			frequency_x,
			frequency_y,
			amplitude_x,
			amplitude_y).warped_uvs;

	sdf_shape_params box_params;
	box_params.glow_min = 0.0;
	box_params.glow_max = glow_max;
	box_params.stroke_thickness = 0.1;
	box_params.is_stroke_thickness_relative_to_size = true;
	sdf_shape_result box = sdf_box(warped_uv, vec2(size_x, size_y), box_params, vec4(roundness), 0.0, get_aspect_ratio(UV).ratio);

	float vignette_size = mix(vignette_size_default, vignette_size_hovered, hovered);
	float wave_mask = 1.0 - smoothstep(outline_wave_min, outline_wave_max, box.sdf_outline);
	float vignette_mask = (vignette_size > 0.0)
			? (1.0 - smoothstep(0.0, vignette_size, box.sdf_outline))
			: (1.0 - step(0.0, box.sdf_outline));
	float outline_mask = wave_mask * vignette_mask * outline_alpha;

	float cut_angle = mix(cut_angle_left, cut_angle_right, round(UV.x));
	float side_cut_mask = uv_blind_mask(UV, cut_angle, cut_amount, 1.0, cut_feather).symmetrical;

	float opacity = min(max(box.fill, outline_mask), side_cut_mask);

	vec3 btn_col_lin = mix(
			_srgb_to_linear(button_color_default),
			_srgb_to_linear(button_color_hovered),
			hovered);
	vec3 final_col_lin = mix(_srgb_to_linear(outline_color), btn_col_lin, box.fill);

	COLOR = vec4(_linear_to_srgb(final_col_lin), opacity);
}
