shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms time_displace;
uniform int example_type : hint_enum("Example1", "Example2", "Example3", "Example4", "Warp") = 0;

group_uniforms example_1;
uniform float speed_1 = 0.3;

group_uniforms example_4;
uniform float speed_4 = 0.1;
uniform float time_offset_4 = -1.2;

group_uniforms warp;
uniform float warp_intensity = 0.7;
uniform float warp_speed = -0.1;
uniform float mask_size = 0.1;
uniform float mask_glow_min = 0.5;
uniform float mask_glow_max = 1.2;
uniform float box_size = 0.5;
uniform float box_glow_min = 0.0;
uniform float box_glow_max = 0.3;
uniform float animation_speed = 0.2;
uniform float animation_min_distortion = 0.9;
uniform float box_min_size = 0.8;

void fragment() {
	sdf_shape_params vignette_params;
	vignette_params.glow_min = 0.4;
	vignette_params.glow_max = 0.5;
	vignette_params.stroke_thickness = 0.1;
	vignette_params.is_stroke_thickness_relative_to_size = true;
	float vignette = sdf_circle(UV, 0.5, vignette_params).fill;

	sdf_shape_params circle_sdf_params;
	circle_sdf_params.glow_min = 0.0;
	circle_sdf_params.glow_max = 0.01;
	circle_sdf_params.stroke_thickness = 0.1;
	circle_sdf_params.is_stroke_thickness_relative_to_size = true;
	float circle_sdf = sdf_circle(UV, 1.0, circle_sdf_params).sdf;

	float pattern = 0.0;

	if (example_type == 4) {
		sdf_shape_params mask_params;
		mask_params.glow_min = mask_glow_min;
		mask_params.glow_max = mask_glow_max;
		mask_params.stroke_thickness = 0.1;
		mask_params.is_stroke_thickness_relative_to_size = true;
		float mask_fill = sdf_circle(UV, mask_size, mask_params).fill;

		float angle = time_displace(loop_0_1(TIME, warp_speed), warp_intensity, mask_fill);
		vec2 rotated_uv = uv_rotate(UV, vec2(0.5), angle);

		float anim_sine = sine_time_0_1(TIME, animation_speed);
		vec2 box_uv = mix(UV, rotated_uv, mix(animation_min_distortion, 1.0, anim_sine));
		vec2 final_box_size = vec2(box_size * mix(box_min_size, 1.0, anim_sine));

		sdf_shape_params box_params;
		box_params.glow_min = box_glow_min;
		box_params.glow_max = box_glow_max;
		box_params.stroke_thickness = 0.1;
		box_params.is_stroke_thickness_relative_to_size = true;
		pattern = sdf_box(box_uv, final_box_size, box_params, vec4(0.0), 0.0, false).fill;
	} else {
		float wave_value = 0.0;
		switch (example_type) {
			case 0: {
				float angle_mask = 1.0 - polar_coordinates(UV).angle_gradient;
				float sweep_mask = step(sine_time_0_1(TIME, 0.4), angle_mask);
				float motion = time_displace(loop_0_1(TIME, speed_1), 0.63, sweep_mask);
				wave_value = sdf_wave(circle_sdf, 4.0, motion).cosine;
				break;
			}
			case 1: {
				float angle_mask = 1.0 - polar_coordinates(UV).angle_gradient;
				float motion = time_displace(loop_0_1(TIME, 0.3), 0.25, angle_mask);
				wave_value = sdf_wave(circle_sdf, 4.0, motion).cosine;
				break;
			}
			case 2: {
				float displaced_time = time_displace(TIME, 1.2, UV.x);
				float motion = sine_time_0_1(displaced_time, 0.2);
				float raw = sdf_wave(circle_sdf, 2.0, motion).raw;
				wave_value = smoothstep(0.0, 0.6, abs(cos(raw * TAU)));
				break;
			}
			case 3: {
				float seg_mask = uv_radial_segments_mask(UV, 0.0, 1.0, 5.0).triangles;
				float displaced_time = mix(TIME, TIME + time_offset_4, seg_mask);
				float motion = sine_time_0_1(displaced_time, speed_4);
				wave_value = sdf_wave(circle_sdf, 4.0, motion).cosine;
				break;
			}
		}
		pattern = 1.0 - clamp(smoothstep(0.2, 0.25, wave_value), 0.0, 1.0);
	}

	COLOR = vec4(vec3(1.0), vignette * pattern);
}
