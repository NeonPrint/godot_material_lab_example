shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms boolean_operation;
uniform int operation_mode : hint_enum(
	"UnionExact",
	"SubtractionExact",
	"IntersectionExact",
	"UnionSmooth",
	"SubtractionSmooth",
	"IntersectionSmooth",
	"SmoothBlending"
) = 0;

void fragment() {
	sdf_shape_params shape_params;
	shape_params.glow_min = 0.0;
	shape_params.glow_max = 0.01;
	shape_params.stroke_thickness = 0.1;
	shape_params.is_stroke_thickness_relative_to_size = true;

	float alpha = 0.0;

	if (operation_mode < 6) {
		float sdf_a = sdf_circle(UV, 0.5, shape_params).sdf;
		float move_y = mix(1.0, -1.0, loop_0_1(TIME, 0.3));
		vec2 translated_uv = uv_translate_raw(UV, vec2(0.0, move_y));
		float sdf_b = sdf_circle(translated_uv, 0.4, shape_params).sdf;

		float op_sdf = 0.0;
		switch (operation_mode) {
			case 0:
				op_sdf = sdf_union(sdf_a, sdf_b).exact;
				break;
			case 1:
				op_sdf = sdf_subtraction(sdf_a, sdf_b).exact;
				break;
			case 2:
				op_sdf = sdf_intersection(sdf_a, sdf_b).exact;
				break;
			case 3:
				op_sdf = sdf_union(sdf_a, sdf_b).smoothed;
				break;
			case 4:
				op_sdf = sdf_subtraction(sdf_a, sdf_b).smoothed;
				break;
			case 5:
				op_sdf = sdf_intersection(sdf_a, sdf_b).smoothed;
				break;
		}
		alpha = 1.0 - smoothstep(0.0, 0.01, op_sdf);
	} else {
		const float drops_speed = 0.5;
		float step_divisor = drops_speed / 0.1;
		float random_input = floor((TIME * 0.1) * step_divisor) / step_divisor;
		float random_x = single_value(random_input);

		float drop_loop = loop_0_1(TIME, drops_speed);
		vec2 drop_1_uv = uv_translate_raw(UV, vec2(random_x * 0.5, 1.5 - 2.0 * drop_loop));
		vec2 drop_2_uv = uv_translate_raw(UV, vec2(random_x * 0.2, 1.0 - 2.0 * drop_loop));
		vec2 drop_3_uv = uv_translate_raw(UV, vec2(random_x * -0.1, 0.8 - 2.0 * drop_loop));

		float drop_1 = sdf_circle(drop_1_uv, 0.1, shape_params).sdf;
		float drop_2 = sdf_circle(drop_2_uv, 0.15, shape_params).sdf;
		float drop_3 = sdf_circle(drop_3_uv, 0.05, shape_params).sdf;

		float drops_12 = sdf_union(drop_1, drop_2, 0.2).smoothed;
		float drops = sdf_union(drops_12, drop_3, 0.2).smoothed;

		vec2 pool_box_uv = uv_translate_raw(UV, vec2(0.0, 0.2 + 0.5 * loop_0_1(TIME, 0.05)));
		float pool_box = -sdf_box(pool_box_uv, vec2(1.1, 1.0), shape_params, vec4(0.0), 0.0, true).sdf;

		float wobble = sin(fract(TIME * 0.2) * 2.0 * TAU) * 0.5 + 0.5;
		vec2 pool_wave_uv = uv_translate_raw(UV, vec2(0.0, -0.8 - 0.1 * wobble))
				+ vec2(sine_time_0_1(TIME, 0.1), 0.0);
		float pool_wave = sdf_circle(pool_wave_uv, 1.0, shape_params).sdf;

		float pool = sdf_union(pool_box, pool_wave, 0.5).smoothed;
		float combined = sdf_union(drops, pool, 0.5).smoothed;
		alpha = 1.0 - smoothstep(0.0, 0.02, combined);
	}

	COLOR = vec4(vec3(1.0), alpha);
}
