shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms shape;
uniform float shape_scale = 0.65;
uniform float glow_max = 0.02;

group_uniforms inner_shape;
uniform float spacing = 0.3;
uniform vec3 fill_color_1 : source_color = vec3(0.196, 0.584, 1.0);
uniform vec3 fill_color_2 : source_color = vec3(0.184, 0.208, 0.373);

group_uniforms progress;
uniform float outline_thickness_empty = 0.08;
uniform float outline_thickness_full = 0.2;
uniform vec3 progress_color_start : source_color = vec3(0.0, 0.220, 0.949);
uniform vec3 progress_color_end : source_color = vec3(0.0, 0.835, 0.949);
uniform vec3 progress_bg_color : source_color = vec3(0.569, 0.573, 0.608);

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
	vec2 rotated_uv = uv_scale(uv_rotate(UV, vec2(0.5), 0.125), vec2(0.5), vec2(shape_scale));

	float sq_grad = square_gradient(rotated_uv);
	float fill_time = loop_0_1(TIME, 0.2);
	float progress_mask = ceil(clamp(fill_time - sq_grad, 0.0, 1.0));

	sdf_shape_params outline_params;
	outline_params.glow_min = 0.0;
	outline_params.glow_max = glow_max;
	outline_params.stroke_thickness = mix(outline_thickness_empty, outline_thickness_full, progress_mask);
	outline_params.is_stroke_thickness_relative_to_size = true;
	float box_outline = sdf_box(rotated_uv, vec2(1.0), outline_params, vec4(0.0), 0.0, true).outline;

	sdf_shape_params fill_params;
	fill_params.glow_min = 0.0;
	fill_params.glow_max = glow_max;
	fill_params.stroke_thickness = 0.1;
	fill_params.is_stroke_thickness_relative_to_size = true;
	float box_fill = sdf_box(rotated_uv, vec2(1.0 - spacing), fill_params, vec4(0.0), 0.0, true).fill;

	vec3 inner_col_lin = mix(
			_srgb_to_linear(fill_color_1),
			_srgb_to_linear(fill_color_2),
			UV.y);
	vec3 progress_grad_lin = mix(
			_srgb_to_linear(progress_color_start),
			_srgb_to_linear(progress_color_end),
			sq_grad);
	vec3 outline_col_lin = mix(
			_srgb_to_linear(progress_bg_color),
			progress_grad_lin,
			progress_mask);
	vec3 final_col_lin = mix(inner_col_lin, outline_col_lin, box_outline);

	COLOR = vec4(_linear_to_srgb(final_col_lin), max(box_fill, box_outline));
}
