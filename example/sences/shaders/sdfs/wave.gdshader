shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms wave;
uniform float round_corners_over_time : hint_range(0.0, 1.0) = 1.0;
uniform float slit_size = 0.9;
uniform float slit_feather = 0.1;
uniform bool example_2 = true;

void fragment() {
	sdf_shape_params shape_params;
	shape_params.glow_min = 0.0;
	shape_params.glow_max = 0.01;
	shape_params.stroke_thickness = 0.1;
	shape_params.is_stroke_thickness_relative_to_size = true;

	float roundness = mix(2.0, 0.4, round_corners_over_time);
	float circle_sdf = sdf_circle(UV, roundness, shape_params).sdf;
	float hexagon_sdf = sdf_hexagon(UV, roundness, shape_params, 0.0).sdf;
	float box_sdf = sdf_box(UV, vec2(roundness), shape_params, vec4(0.0), 0.0, true).sdf;

	float shape_step = stepped_gradient(loop_0_1(TIME, 0.15), 3u).range;
	float selected_sdf = gradient_3_float(shape_step, circle_sdf, hexagon_sdf, box_sdf, 0.0, 0.5, 1.0);

	sdf_shape_params fade_params;
	fade_params.glow_min = 0.0;
	fade_params.glow_max = 0.5;
	fade_params.stroke_thickness = 0.1;
	fade_params.is_stroke_thickness_relative_to_size = true;
	float fade_mask = sdf_circle(UV, 0.5, fade_params).fill;

	float wave_mask = 0.0;
	if (example_2) {
		float wave_cosine = sdf_wave(selected_sdf, 4.0, sine_time_0_1(TIME, 0.2)).cosine;
		float wave_lines = smoothstep(0.98, 1.0, wave_cosine);
		float slit_gradient = 1.0 - abs((UV.y - 0.5) * 1.3);
		float slit_mask = clamp(smoothstep(slit_size, slit_size + slit_feather, slit_gradient), 0.0, 1.0);
		wave_mask = wave_lines * slit_mask;
	} else {
		float wave_cosine = sdf_wave(selected_sdf, 4.0, loop_0_1(TIME, 0.3)).cosine;
		wave_mask = smoothstep(0.95, 1.0, wave_cosine);
	}

	COLOR = vec4(vec3(1.0), fade_mask * wave_mask);
}
