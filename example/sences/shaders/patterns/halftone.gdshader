shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms halftone;
uniform int example_type : hint_enum("Skewed Blind Halftone", "Pulsing Shape Halftone", "Image Halftone") = 0;
uniform sampler2D source_texture : source_color;

group_uniforms halftone_dots;
uniform float dot_density = 30.0;
uniform float dot_min_size = -0.2;
uniform float dot_max_size = 1.0;
uniform float dot_glow_min = 0.0;
uniform float dot_glow_max = 0.5;
uniform float dot_roundness = 0.0;
uniform vec2 halftone_pan_speed = vec2(-0.01, 0.01);
uniform float halftone_pattern_rotation = 0.0;

group_uniforms colors;
uniform vec3 gradient_color_1 : source_color = vec3(0.659, 0.988, 0.525);
uniform vec3 gradient_color_2 : source_color = vec3(0.984, 1.0, 0.0);
uniform vec3 bg_box_color : source_color = vec3(0.988, 0.0, 0.424);
uniform float radial_gradient_size = 0.5;

group_uniforms example_1_layout;
uniform float blind_mask_tiling = 3.0;
uniform float blind_mask_progress = 1.289903;
uniform float blind_mask_feather = -0.908;
uniform float middle_mask_rotation = -0.04;
uniform float middle_mask_strength = -0.094;
uniform float skew_amount = 0.12;
uniform float skew_rotation = -0.556;
uniform float skew_mask_threshold = 0.0;
uniform float skew_mask_feather = 0.002;
uniform float box_scale = 0.95;
uniform vec2 box_scale_center = vec2(0.5, 0.5);
uniform float bg_box_scale = 0.899;
uniform vec2 bg_box_scale_center = vec2(1.0, 0.5);
uniform float bg_box_skew_amount = 0.14;
uniform float bg_box_skew_rotation = 0.528;
uniform float bg_box_threshold = -0.016;
uniform float bg_box_feather = 0.005;

group_uniforms example_2_pulse;
uniform float animation_speed = 0.6;
uniform float box_scale_min = 0.2;
uniform float box_scale_max = 0.7;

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

// Matches UE GeneratedBand(DirectionSwitch=false, Width=0.25, Offset=0.0, Compare=0.5).
float _generated_band_y(vec2 uv, float sharpness) {
	float dist = abs(fract(uv.y) - 0.5);
	float normalized_dist = dist / 0.25;
	float inv_softness = 1.0 / max(1.0 - sharpness, 0.00001);
	return clamp((1.0 - normalized_dist) * inv_softness, 0.0, 1.0);
}

// Matches UE Curve_HeartPulse cubic spline.
float _heart_pulse_curve(float t) {
	if (t < 0.1) {
		return mix(0.0, 0.7, smoothstep(0.0, 0.1, t));
	}
	if (t < 0.2) {
		return mix(0.7, 0.6, smoothstep(0.1, 0.2, t));
	}
	if (t < 0.3) {
		return mix(0.6, 1.0, smoothstep(0.2, 0.3, t));
	}
	if (t < 0.6) {
		return mix(1.0, 0.0, smoothstep(0.3, 0.6, t));
	}
	return 0.0;
}

void fragment() {
	vec3 col1_lin = _srgb_to_linear(gradient_color_1);
	vec3 col2_lin = _srgb_to_linear(gradient_color_2);
	vec3 bg_lin = _srgb_to_linear(bg_box_color);

	sdf_shape_params radial_params;
	radial_params.glow_min = 0.0;
	radial_params.glow_max = 1.0;
	radial_params.stroke_thickness = 0.1;
	radial_params.is_stroke_thickness_relative_to_size = true;
	float radial_mask = sdf_circle(UV, radial_gradient_size, radial_params).fill;
	vec3 radial_color_lin = mix(col1_lin, col2_lin, radial_mask);

	vec3 final_color_lin = vec3(1.0);
	float opacity = 0.0;

	if (example_type == 0) {
		vec2 bg_scaled_uv = uv_scale(UV, bg_box_scale_center, vec2(bg_box_scale));
		float bg_box_alpha = uv_alpha_mask(
				bg_scaled_uv,
				bg_box_skew_rotation,
				bg_box_skew_amount,
				bg_box_threshold,
				bg_box_feather);

		vec2 fg_scaled_uv = uv_scale(UV, box_scale_center, vec2(box_scale));
		vec2 dots_box_skewed_uv = uv_skew(fg_scaled_uv, skew_rotation, skew_amount);
		float dots_box_alpha = uv_alpha_mask(
				fg_scaled_uv,
				skew_rotation,
				skew_amount,
				skew_mask_threshold,
				skew_mask_feather);

		float blind_sym = uv_blind_mask(
				dots_box_skewed_uv,
				0.125,
				blind_mask_progress,
				blind_mask_tiling,
				blind_mask_feather)
				.symmetrical;
		vec2 band_uv = uv_rotate(UV, vec2(0.5), middle_mask_rotation);
		float band_mask = 1.0 - _generated_band_y(band_uv, middle_mask_strength);
		float halftone_grad = blind_sym * band_mask;

		float dots_alpha = uv_halftone(
				UV,
				halftone_grad,
				dot_density,
				dot_min_size,
				dot_max_size,
				dot_glow_min,
				dot_glow_max,
				halftone_pan_speed,
				halftone_pattern_rotation,
				TIME)
				.fill;

		float dots_masked = min(dots_alpha, dots_box_alpha);
		opacity = max(dots_masked, bg_box_alpha);
		final_color_lin = mix(bg_lin, radial_color_lin, dots_masked);
	} else if (example_type == 1) {
		float pulse = _heart_pulse_curve(loop_0_1(TIME, animation_speed));
		float pulse_scale = mix(box_scale_min, box_scale_max, pulse);
		vec2 tex_uv = uv_scale(UV, vec2(0.5), vec2(pulse_scale));
		float input_grad = texture(source_texture, tex_uv).r;

		halftone_result ht = uv_halftone(
				UV,
				input_grad,
				dot_density,
				dot_min_size,
				dot_max_size,
				dot_glow_min,
				dot_glow_max,
				halftone_pan_speed,
				halftone_pattern_rotation,
				TIME);

		sdf_shape_params box_params;
		box_params.glow_min = dot_glow_min;
		box_params.glow_max = dot_glow_max;
		box_params.stroke_thickness = 0.1;
		box_params.is_stroke_thickness_relative_to_size = true;
		// keep_aspect_ratio = false because ht.pattern_uvs comes from fract() and is already aspect-corrected.
		opacity = sdf_box(ht.pattern_uvs, vec2(ht.size_mask), box_params, vec4(dot_roundness), 0.0, false).fill;
		final_color_lin = radial_color_lin;
	} else {
		vec2 tex_uv = uv_scale(UV, vec2(0.5), vec2(box_scale));
		vec4 tex_sample = texture(source_texture, tex_uv);
		float dots_alpha = uv_halftone(
				UV,
				tex_sample.r,
				dot_density,
				dot_min_size,
				dot_max_size,
				dot_glow_min,
				dot_glow_max,
				halftone_pan_speed,
				halftone_pattern_rotation,
				TIME)
				.fill;

		float masked_dots = min(tex_sample.a, dots_alpha);
		opacity = tex_sample.a;
		final_color_lin = mix(col1_lin, col2_lin, masked_dots);
	}

	COLOR = vec4(_linear_to_srgb(final_color_lin), opacity);
}
