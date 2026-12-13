shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms grid_tiling;
uniform sampler2D cards_texture;
uniform int example_type : hint_enum("Basic", "Animated Checker") = 0;
uniform float glow_min = 0.3;
uniform float glow_max = 0.5;

void fragment() {
	float opacity = 0.0;

	if (example_type == 0) {
		vec2 scaled_uvs = uv_pattern(UV, vec2(2.0, 10.0)).scaled_pattern_uvs;
		vec2 blended_uvs = mix(UV, scaled_uvs, sine_time_0_1(TIME, 0.2));
		float sdf = texture(cards_texture, blended_uvs).r;
		opacity = smoothstep(0.4, 0.45, sdf);
	} else {
		vec2 pattern_tiling = vec2(4.0, 5.0);
		vec2 rotated_uv = uv_rotate(UV, vec2(0.5), 0.125);
		vec2 scaled_uvs = uv_pattern(rotated_uv, pattern_tiling).scaled_pattern_uvs;
		float checker = uv_checkerboard_mask(rotated_uv, pattern_tiling);

		vec2 cell_uv = uv_pixelate(rotated_uv, pattern_tiling);
		float cell_rand = random(cell_uv, 2.0).d1;
		float cell_speed = mix(-0.2, 0.2, cell_rand);
		float random_time = sine_time_0_1(TIME, cell_speed);

		vec2 cell_scaled_uv = uv_scale(scaled_uvs, vec2(0.5), vec2(mix(0.5, 1.0, random_time)));
		vec4 card_sample = texture(cards_texture, cell_scaled_uv);
		float sdf = mix(card_sample.r, card_sample.a, checker);
		opacity = smoothstep(glow_min, glow_max, sdf);
	}

	COLOR = vec4(vec3(1.0), opacity);
}
