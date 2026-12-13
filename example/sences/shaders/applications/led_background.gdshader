shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms lcd_grid;
uniform float pixel_tiling = 40.0;
uniform float pixel_size = 0.6;
uniform float pixel_glow_max = 0.3;
uniform float pixel_roundness = 0.1;
uniform float grid_opacity = 0.9;
uniform float additive_pixel_variation = 0.2;
uniform vec2 aberration_amount = vec2(0.16, 0.22);
uniform vec3 line_grid_color : source_color = vec3(0.345, 0.573, 0.604);
uniform vec3 pixel_color : source_color = vec3(0.553, 0.663, 0.792);

group_uniforms glow;
uniform vec3 glow_color_additive : source_color = vec3(0.878, 0.910, 0.949);
uniform float glow_size = 0.7;
uniform float glow_max = 0.5;
uniform float glow_power = 2.0;

group_uniforms numbers;
uniform sampler2D numbers_texture : source_color, repeat_disable;
uniform float show_texture : hint_range(0.0, 1.0) = 0.0;
uniform vec3 number_color : source_color = vec3(1.0, 0.553, 0.561);

group_uniforms shape;
uniform float container_feather = 0.03;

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

float _sample_pixel_grid(vec2 uv, vec2 tiling, sdf_shape_params params) {
	vec2 cell_uv = uv_pattern(uv, tiling).pattern_uvs;
	return sdf_box(cell_uv, vec2(pixel_size), params, vec4(pixel_roundness), 0.0, false).fill;
}

void fragment() {
	float container_ratio = get_aspect_ratio(UV).horizontal.x;
	vec2 tiling = vec2(pixel_tiling * container_ratio, pixel_tiling);

	sdf_shape_params pixel_params;
	pixel_params.glow_min = 0.0;
	pixel_params.glow_max = pixel_glow_max;
	pixel_params.stroke_thickness = 0.1;
	pixel_params.is_stroke_thickness_relative_to_size = true;

	float grid_r = _sample_pixel_grid(UV, tiling, pixel_params);
	float grid_g = _sample_pixel_grid(uv_translate_raw(UV, aberration_amount), tiling, pixel_params);
	float grid_b = _sample_pixel_grid(uv_translate_raw(UV, -aberration_amount), tiling, pixel_params);

	vec2 pix_uv = uv_pixelate(UV, tiling);
	float rand_1d = random(pix_uv, 0.0).d1;
	float rand_single = single_value(TIME * 0.001);
	float random_noise = clamp((fract(rand_1d + rand_single) - 0.95) * 5.0, 0.0, 1.0);

	vec2 num_uv = floor(UV * vec2(container_ratio, 1.0) * pixel_tiling) / pixel_tiling;
	vec3 num_tex = texture(numbers_texture, num_uv).rgb;
	float num_sdf = gradient_3_float(
			ping_pong_0_1(TIME, 0.1),
			num_tex.r,
			num_tex.g,
			num_tex.b,
			0.0,
			0.5,
			1.0);
	float numbers_mask = smoothstep(0.35, 0.40, num_sdf) * grid_r;

	vec3 line_col_lin = _srgb_to_linear(line_grid_color);
	vec3 pix_col_lin = mix(
			_srgb_to_linear(pixel_color),
			_srgb_to_linear(number_color),
			numbers_mask * show_texture);

	vec3 led_rgb_lin = vec3(
			mix(line_col_lin, pix_col_lin, grid_r).r,
			mix(line_col_lin, pix_col_lin, grid_g).g,
			mix(line_col_lin, pix_col_lin, grid_b).b);

	float noise_add = mix(0.0, additive_pixel_variation, random_noise * grid_r);
	vec3 lit_rgb_lin = clamp(led_rgb_lin + vec3(noise_add), vec3(0.0), vec3(1.0));

	sdf_shape_params glow_params;
	glow_params.glow_min = 0.0;
	glow_params.glow_max = glow_max;
	glow_params.stroke_thickness = 0.1;
	glow_params.is_stroke_thickness_relative_to_size = true;
	float glow_box = sdf_box(UV, vec2(glow_size), glow_params, vec4(0.0), 0.0, false).fill;
	float glow = pow(max(1.0 - glow_box, 0.0), glow_power);

	vec3 final_col_lin = clamp(
			lit_rgb_lin + _srgb_to_linear(glow_color_additive) * glow,
			vec3(0.0),
			vec3(1.0));

	sdf_shape_params container_params;
	container_params.glow_min = 0.0;
	container_params.glow_max = container_feather;
	container_params.stroke_thickness = 0.1;
	container_params.is_stroke_thickness_relative_to_size = true;
	float container_alpha = sdf_box(UV, vec2(0.95), container_params, vec4(0.0), 0.0, false).fill;
	float opacity = min(mix(grid_opacity, 1.0, grid_r), container_alpha);

	COLOR = vec4(_linear_to_srgb(final_col_lin), opacity);
}
