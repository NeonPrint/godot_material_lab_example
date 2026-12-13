shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms pip_sdf;
uniform int shape_type : hint_enum("Circle", "Box", "Triangle") = 0;
uniform float num_steps = 10.0;
uniform float corner_roundness = 0.0;
uniform float pip_size_x = 2.5;
uniform float pip_size_y = 2.5;
uniform float glow_max = 0.3;
uniform float is_empty_pip_only_outline : hint_range(0.0, 1.0) = 0.0;
uniform float empty_pip_alpha = 1.0;
uniform float filled_pip_alpha = 1.0;
uniform float outline_thickness = 0.02;
uniform float flipped_triangles_y_offset = 0.1;
uniform float shear_slant = 0.0;

group_uniforms colors;
uniform vec3 empty_pip_color : source_color = vec3(0.812, 0.859, 0.855);
uniform vec3 filled_pip_color : source_color = vec3(0.231, 0.925, 0.584);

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
	vec2 base_uv = (shear_slant != 0.0) ? uv_slant(UV, vec2(shear_slant, 0.0)) : UV;

	float progress = loop_0_1(TIME, 0.3);
	float stepped = stepped_gradient(base_uv.x, num_steps).difference;
	float progress_mask = clamp(ceil(progress - stepped), 0.0, 1.0);

	vec2 grid_uv = uv_pattern(base_uv, vec2(num_steps, 1.0)).scaled_pattern_uvs;
	vec2 pattern_uv = uv_scale(grid_uv, vec2(0.5), vec2(pip_size_x, pip_size_y));

	sdf_shape_params shape_params;
	shape_params.glow_min = 0.0;
	shape_params.glow_max = glow_max;
	shape_params.stroke_thickness = outline_thickness;
	shape_params.is_stroke_thickness_relative_to_size = true;

	sdf_shape_result pip;
	if (shape_type == 0) {
		pip = sdf_circle(pattern_uv, pip_size_x, shape_params);
	} else if (shape_type == 1) {
		pip = sdf_box(pattern_uv, vec2(pip_size_x, pip_size_y), shape_params, vec4(corner_roundness), 0.0, false);
	} else {
		float alt_col = uv_alternate_mask(UV, num_steps).columns;
		vec2 flipped_uv = uv_translate_raw(uv_mirror_y(pattern_uv), vec2(0.0, -flipped_triangles_y_offset));
		vec2 tri_uv = mix(pattern_uv, flipped_uv, alt_col);
		pip = sdf_triangle(tri_uv, pip_size_x, shape_params, 0.0);
	}

	float shape_alpha = mix(
			pip.fill,
			mix(pip.outline, pip.fill, progress_mask),
			is_empty_pip_only_outline);
	float step_alpha = mix(empty_pip_alpha, filled_pip_alpha, progress_mask);
	float opacity = shape_alpha * step_alpha;

	vec3 final_col_lin = mix(
			_srgb_to_linear(empty_pip_color),
			_srgb_to_linear(filled_pip_color),
			progress_mask);

	COLOR = vec4(_linear_to_srgb(final_col_lin), opacity);
}
