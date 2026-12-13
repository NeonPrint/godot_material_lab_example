shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms truchet_uvs;
uniform sampler2D source_texture : source_color, repeat_disable;
uniform bool example_1 = false;
uniform float circle_size = 0.5;
uniform float feather = 0.2;
uniform float thickness = 0.1;
uniform float truchet_tiling = 2.0;
uniform float uv_flow_tiling = 7.0;
uniform float random_seed = 5.0;
uniform float alpha_boost = 2.0;

void fragment() {
	truchet_result truchet = uv_truchet(
			UV,
			vec2(truchet_tiling),
			thickness,
			feather,
			false,
			false,
			0.1,
			uv_flow_tiling,
			random_seed,
			TIME);

	float truchet_mask = clamp(truchet.mask * alpha_boost, 0.0, 1.0);
	vec2 truchet_uv = truchet.pattern_uvs;

	if (example_1) {
		sdf_shape_params circle_params;
		circle_params.glow_min = 0.0;
		circle_params.glow_max = 0.001;
		circle_params.stroke_thickness = 0.1;
		circle_params.is_stroke_thickness_relative_to_size = true;
		float circle_fill = sdf_circle(truchet_uv, circle_size, circle_params).fill;
		COLOR = vec4(vec3(1.0), circle_fill * truchet_mask);
	} else {
		vec4 tex = texture(source_texture, truchet_uv);
		COLOR = vec4(tex.rgb, tex.a * truchet_mask);
	}
}
