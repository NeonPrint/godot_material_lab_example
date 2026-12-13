shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms random_demo;
uniform int mode : hint_enum("Base", "RandomSize", "RandomSpeed") = 0;

void fragment() {
	if (mode == 0) {
		float noise = random(UV, TIME).d1;
		COLOR = vec4(vec3(noise), 1.0);
	} else {
		const float tiling = 8.0;
		float view_blend = clamp(mix(-0.2, 1.2, ping_pong_0_1(TIME, 0.1)), 0.0, 1.0);

		sdf_shape_params circle_params;
		circle_params.glow_min = 0.0;
		circle_params.glow_max = 0.1;
		circle_params.stroke_thickness = 0.1;
		circle_params.is_stroke_thickness_relative_to_size = true;

		if (mode == 1) {
			float rand_val = random(uv_pixelate(UV, tiling), ping_pong_0_1(TIME, 0.1)).d1;
			vec2 cell_uv = uv_pattern(UV, vec2(tiling)).pattern_uvs;
			float dot_fill = sdf_circle(cell_uv, mix(0.1, 0.9, rand_val), circle_params).fill;
			COLOR = vec4(vec3(1.0), mix(rand_val, dot_fill, view_blend));
		} else {
			vec2 column_uv = uv_pixelate(UV, tiling) * vec2(1.0, 0.0);
			float vert_rand = random(column_uv, 3.0).d1;
			float speed = mix(0.1, 1.0, vert_rand);
			vec2 translated = uv_translate_raw(UV, vec2(0.0, loop_0_1(TIME, speed)));

			// Compute MF_UI_GridTiling ScaledPatternUVs using continuous UV for aspect ratio
			// so per-column discontinuous Y offsets do not spike fwidth() on column seams.
			vec2 grid_tiling = vec2(tiling, 1.0);
			vec2 pattern_uv = fract(translated * grid_tiling);
			vec2 tiling_aspect = clamp(
					vec2(grid_tiling.x / grid_tiling.y, grid_tiling.y / grid_tiling.x),
					vec2(0.0),
					vec2(1.0));
			vec2 scaled_uv = uv_scale(pattern_uv, vec2(0.5), tiling_aspect / get_aspect_ratio(UV).ratio);

			float dot_fill = sdf_circle(scaled_uv, 0.5, circle_params).fill;
			COLOR = vec4(vec3(1.0), mix(vert_rand, dot_fill, view_blend));
		}
	}
}
