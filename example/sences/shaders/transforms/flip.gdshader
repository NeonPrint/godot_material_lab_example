shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms flip;
uniform sampler2D source_texture : source_color, repeat_enable;
uniform int flip_type : hint_enum("SwitchMirrorX", "MirroredCorners") = 0;

void fragment() {
	// On/off animation switch at speed 1.0
	float animation_value = switch_0_1(TIME, 1.0);

	// Example 1: switch between normal UVs and horizontally mirrored UVs
	vec2 switch_mirrored_uv = mix(UV, uv_mirror_x(UV), animation_value);

	// Example 2: two half-size strips mirrored at corners and panned horizontally
	vec2 scaled_uv = uv_scale(UV, vec2(0.5), vec2(0.5));
	vec2 top_uv = uv_translate_raw(scaled_uv, vec2(0.5, 0.5));
	vec2 bottom_uv = uv_mirror_xy(uv_translate_raw(scaled_uv, vec2(-0.5, -0.5)));
	float vertical_mask = step(0.5, UV.y);
	vec2 mirrored_corners_uv = mix(top_uv, bottom_uv, vertical_mask) + vec2(TIME * 0.5, 0.0);

	vec2 uv_final = flip_type == 0 ? switch_mirrored_uv : mirrored_corners_uv;

	COLOR = texture(source_texture, uv_final);
}
