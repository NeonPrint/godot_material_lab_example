shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms morph;
uniform int morph_mode : hint_enum("ProceduralShapes", "NumbersTexture", "CardsTexture") = 0;
uniform sampler2D numbers_texture : source_color, repeat_enable;
uniform sampler2D cards_texture : source_color, repeat_enable;

void fragment() {
	float alpha = 0.0;

	if (morph_mode == 0) {
		sdf_shape_params shape_params;
		shape_params.glow_min = 0.0;
		shape_params.glow_max = 0.01;
		shape_params.stroke_thickness = 0.15;
		shape_params.is_stroke_thickness_relative_to_size = true;

		float tri = sdf_triangle(UV, 0.5, shape_params, 0.0).sdf_outline;
		float cir = sdf_circle(UV, 0.5, shape_params).sdf_outline;
		float box = sdf_box(UV, vec2(0.5), shape_params, vec4(0.0), 0.0, true).sdf_outline;
		float hex = sdf_hexagon(UV, 0.5, shape_params, 0.0).sdf_outline;

		float t = ping_pong_0_1(TIME, 0.08);
		float morphed = gradient_4_float(t, tri, cir, box, hex, 0.0, 1.0 / 3.0, 2.0 / 3.0, 1.0);
		alpha = 1.0 - smoothstep(0.0, 0.02, morphed);
	} else if (morph_mode == 1) {
		vec4 tex = texture(numbers_texture, UV);
		float t = ping_pong_0_1(TIME, 0.16);
		float morphed = gradient_3_float(t, tex.r, tex.g, tex.b, 0.0, 0.5, 1.0);
		alpha = smoothstep(0.35, 0.40, morphed);
	} else {
		vec4 tex = texture(cards_texture, UV);
		float t = ping_pong_0_1(TIME, 0.08);
		float morphed = gradient_4_float(t, tex.r, tex.g, tex.b, tex.a, 0.0, 1.0 / 3.0, 2.0 / 3.0, 1.0);
		alpha = smoothstep(0.40, 0.46, morphed);
	}

	COLOR = vec4(vec3(1.0), alpha);
}
