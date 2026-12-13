shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms controls;
uniform float is_active : hint_range(0.0, 1.0) = 0.0;
uniform float is_hovered : hint_range(0.0, 1.0) = 0.0;

group_uniforms textures;
uniform sampler2D item_texture : source_color, repeat_disable;
uniform sampler2D noise_texture : repeat_enable;
uniform float texture_scale = 0.75;
uniform float texture_scale_active = 1.0;
uniform float texture_hovered_additional_scale = 0.1;
uniform vec2 texture_offset = vec2(0.0, 0.0);
uniform vec2 texture_offset_active = vec2(0.0, 0.0);

group_uniforms background;
uniform float box_scale = 0.85;
uniform float box_fill_opacity = 1.0;
uniform float noise_intensity = 0.02;
uniform float glow_min = 0.006;
uniform float glow_max = 0.12;
uniform float frame_thickness = -0.06;

group_uniforms background_gradient;
uniform vec2 noise_panning_speed = vec2(0.01, 0.02);
uniform float bg_gradient_noise_intensity = 0.4;
uniform float bg_gradient_size = 0.25;
uniform float bg_gradient_glow_min = 0.0;
uniform float bg_gradient_glow_max = 1.0;
uniform float bg_gradient_pos_color_1 = 0.0;
uniform float bg_gradient_pos_color_2 = 0.5;
uniform float bg_gradient_pos_color_3 = 1.0;
uniform vec3 bg_gradient_color_1 : source_color = vec3(0.0, 0.122, 0.259);
uniform vec3 bg_gradient_color_2 : source_color = vec3(0.325, 0.408, 0.753);
uniform vec3 bg_gradient_color_3 : source_color = vec3(0.322, 0.612, 0.831);
uniform vec3 bg_gradient_color_3_active : source_color = vec3(0.443, 0.843, 1.0);

group_uniforms frame;
uniform vec3 base_frame_color : source_color = vec3(0.682, 0.796, 1.0);
uniform vec3 hovered_gradient_color : source_color = vec3(0.773, 0.976, 1.0);
uniform float frame_speed = -0.2;
uniform float frame_subdivisions = 4.0;
uniform float frame_contrast = 2.0;
uniform float frame_alpha_intensity = 3.0;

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
	float active = ease_out_cubic(is_active);
	float noise = texture(noise_texture, UV + TIME * noise_panning_speed).r;

	vec2 scaled_uv = uv_scale(UV, vec2(0.5), vec2(box_scale));
	vec2 warped_box_uv = scaled_uv + vec2(mix(-noise_intensity, noise_intensity, noise));

	sdf_shape_params box_params;
	box_params.glow_min = glow_min;
	box_params.glow_max = glow_max;
	box_params.stroke_thickness = frame_thickness;
	box_params.is_stroke_thickness_relative_to_size = true;
	sdf_shape_result box = sdf_box(warped_box_uv, vec2(1.0), box_params, vec4(0.0), 0.0, true);

	float sq = square_gradient(scaled_uv);
	float frame_wave = fract(fract(sq + loop_0_1(TIME, frame_speed)) * frame_subdivisions);
	float frame_mask = clamp(
			box.outline * pow(frame_wave, frame_contrast) * frame_alpha_intensity,
			0.0,
			1.0);

	vec2 bg_uv = UV + vec2(mix(-bg_gradient_noise_intensity, bg_gradient_noise_intensity, noise));
	sdf_shape_params bg_circle_params;
	bg_circle_params.glow_min = bg_gradient_glow_min;
	bg_circle_params.glow_max = bg_gradient_glow_max;
	bg_circle_params.stroke_thickness = 0.1;
	bg_circle_params.is_stroke_thickness_relative_to_size = true;
	float bg_circle = sdf_circle(bg_uv, bg_gradient_size, bg_circle_params).fill;

	vec3 bg_col_3_lin = mix(
			_srgb_to_linear(bg_gradient_color_3),
			_srgb_to_linear(bg_gradient_color_3_active),
			active);
	vec3 bg_col_lin = gradient_3(
			bg_circle,
			_srgb_to_linear(bg_gradient_color_1),
			_srgb_to_linear(bg_gradient_color_2),
			bg_col_3_lin,
			bg_gradient_pos_color_1,
			bg_gradient_pos_color_2,
			bg_gradient_pos_color_3);

	vec2 cur_tex_offset = mix(texture_offset, texture_offset_active, active);
	float cur_tex_scale = mix(texture_scale, texture_scale_active, active)
			+ texture_hovered_additional_scale * is_hovered;
	vec2 tex_uv = uv_scale(uv_translate_raw(UV, cur_tex_offset), vec2(0.5), vec2(cur_tex_scale));
	vec2 in_bounds = step(vec2(0.0), tex_uv) * step(tex_uv, vec2(1.0));
	vec4 tex_sample = texture(item_texture, clamp(tex_uv, vec2(0.0), vec2(1.0)));
	float tex_alpha = tex_sample.a * in_bounds.x * in_bounds.y;

	vec3 base_col_lin = mix(bg_col_lin, _srgb_to_linear(tex_sample.rgb), min(tex_alpha, box.fill));
	vec3 hover_add_lin = _srgb_to_linear(hovered_gradient_color) * pow(UV.y, 4.0) * is_hovered;
	vec3 lit_col_lin = clamp(base_col_lin + hover_add_lin, vec3(0.0), vec3(1.0));
	vec3 frame_add_lin = active * (_srgb_to_linear(base_frame_color) * frame_mask * frame_alpha_intensity);
	vec3 final_col_lin = clamp(lit_col_lin + frame_add_lin, vec3(0.0), vec3(1.0));

	float opacity = max(box.fill * box_fill_opacity, frame_mask);

	COLOR = vec4(_linear_to_srgb(final_col_lin), opacity);
}
