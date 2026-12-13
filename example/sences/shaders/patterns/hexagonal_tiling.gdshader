shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms hexagonal_tiling;
uniform sampler2D cards_texture;
uniform sampler2D noise_texture : repeat_enable;
uniform int example_type : hint_enum("Hexagonal Tiling", "Hexagonal Pattern") = 0;
uniform float tiling = 4.0;

void fragment() {
	float opacity = 0.0;

	if (example_type == 0) {
		vec2 hex_uvs = uv_hexagon_tiling(UV, tiling, 0.01, 0.46).pattern_uvs;
		vec2 scaled_hex_uvs = uv_scale(hex_uvs, vec2(0.5), vec2(0.5));
		vec2 blended_uvs = mix(UV, scaled_hex_uvs, sine_time_0_1(TIME, 0.2));
		float sdf = texture(cards_texture, blended_uvs).r;
		opacity = smoothstep(0.4, 0.7, sdf);
	} else {
		vec2 rotated_uv = uv_rotate(UV, vec2(0.5), 0.01);
		vec2 hex_uv = rotated_uv + vec2(-0.02, 0.02) * TIME + vec2(0.1);
		vec2 shadow_uv = hex_uv + vec2(-0.007);
		float animated_distance = mix(0.3, 0.45, sine_time_0_1(TIME, 0.1));

		hexagon_tiling_result hex_main = uv_hexagon_tiling(hex_uv, 4.0, 0.02, animated_distance);
		hexagon_tiling_result hex_shadow = uv_hexagon_tiling(shadow_uv, 4.0, 0.02, animated_distance);

		vec2 noise_uv = rotated_uv + vec2(0.1, 0.1) * TIME;
		float noise_value = texture(noise_texture, noise_uv).r;

		float border_glow = clamp(noise_value * hex_main.outline_border + 0.6, 0.0, 1.0);
		float gap_fade = clamp(1.0 - hex_main.outline * 0.3, 0.0, 1.0);
		float shadow_alpha = hex_main.outline - hex_shadow.outline;
		float shadow_mask = 1.0 - shadow_alpha * 0.6;

		opacity = clamp(border_glow * gap_fade * shadow_mask, 0.0, 1.0);
	}

	COLOR = vec4(vec3(1.0), opacity);
}
