shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms controls;
uniform float is_hovered : hint_range(0.0, 1.0) = 0.0;

group_uniforms colors;
uniform vec3 button_color : source_color = vec3(0.286, 0.620, 0.949);
uniform vec3 button_color_hovered : source_color = vec3(0.0, 0.784, 1.0);
uniform vec3 outline_color : source_color = vec3(0.502, 0.694, 0.949);
uniform vec3 outline_color_hovered : source_color = vec3(0.286, 0.620, 0.949);

group_uniforms shape;
uniform float roundness = 0.5;
uniform float size_x = 0.8;
uniform float size_y = 0.5;
uniform float glow_max = 0.05;

group_uniforms outline;
uniform float vignette_size = 0.5;
uniform float wave_repetitions = 2.0;
uniform float outline_alpha = 0.5;
uniform float outline_wave_min = 0.1;
uniform float outline_wave_max = 0.6;
uniform float wave_speed = 0.15;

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
	sdf_shape_params box_params;
	box_params.glow_min = 0.0;
	box_params.glow_max = glow_max;
	box_params.stroke_thickness = 0.1;
	box_params.is_stroke_thickness_relative_to_size = true;
	sdf_shape_result box = sdf_box(UV, vec2(size_x, size_y), box_params, vec4(roundness), 0.0, true);

	float wave = sdf_wave(box.sdf, wave_repetitions, loop_0_1(TIME, wave_speed)).cosine;
	float wave_mask = 1.0 - smoothstep(outline_wave_min, outline_wave_max, wave);
	float vignette_mask = (vignette_size > 0.0)
			? (1.0 - smoothstep(0.0, vignette_size, box.sdf))
			: (1.0 - step(0.0, box.sdf));
	float outline_mask = wave_mask * vignette_mask * outline_alpha;

	float opacity = max(box.fill, outline_mask);

	vec3 btn_col_lin = mix(
			_srgb_to_linear(button_color),
			_srgb_to_linear(button_color_hovered),
			is_hovered);
	vec3 out_col_lin = mix(
			_srgb_to_linear(outline_color),
			_srgb_to_linear(outline_color_hovered),
			is_hovered);
	vec3 final_col_lin = mix(out_col_lin, btn_col_lin, box.fill);

	COLOR = vec4(_linear_to_srgb(final_col_lin), opacity);
}
