shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms image;
uniform sampler2D profile_texture : source_color, repeat_disable;
uniform float image_scale = 1.135393;
uniform vec2 image_offset = vec2(0.0, 0.02);
uniform float bob_speed = 0.3;

group_uniforms colors;
uniform vec3 background_color : source_color = vec3(0.851, 1.0, 0.0);
uniform vec3 outline_color : source_color = vec3(0.0, 0.0, 0.0);

group_uniforms shape;
uniform float skew_amount = 0.124;
uniform float skew_rotation = -0.09162;
uniform float box_scale = 0.856;
uniform vec2 box_scale_center = vec2(0.331331, 0.348);
uniform float outline_skew_amount = 0.068;
uniform float outline_skew_rotation = -0.104;
uniform float box_outline_scale = 0.981824;
uniform vec2 box_outline_scale_center = vec2(0.5, 0.168087);
uniform float box_feather = 0.01;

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
	float bob = sine_time_0_1(TIME, bob_speed);
	vec2 cur_offset = mix(image_offset, -image_offset, bob);
	vec2 img_uv = uv_scale(uv_translate_raw(UV, cur_offset), vec2(0.5), vec2(image_scale));
	vec2 in_bounds = step(vec2(0.0), img_uv) * step(img_uv, vec2(1.0));
	vec4 img_sample = texture(profile_texture, clamp(img_uv, vec2(0.0), vec2(1.0)));
	float img_alpha = img_sample.a * in_bounds.x * in_bounds.y;

	vec2 fill_uv = uv_scale(UV, box_scale_center, vec2(box_scale));
	float bg_fill = uv_alpha_mask(fill_uv, skew_rotation, skew_amount, 0.0, box_feather);

	vec2 outline_uv = uv_scale(UV, box_outline_scale_center, vec2(box_outline_scale));
	float bg_outline = uv_alpha_mask(outline_uv, outline_skew_rotation, outline_skew_amount, 0.0, box_feather);

	vec3 card_col_lin = mix(_srgb_to_linear(outline_color), _srgb_to_linear(background_color), bg_fill);
	vec3 final_col_lin = mix(card_col_lin, _srgb_to_linear(img_sample.rgb), img_alpha);

	float opacity = max(max(bg_fill, bg_outline), img_alpha);

	COLOR = vec4(_linear_to_srgb(final_col_lin), opacity);
}
