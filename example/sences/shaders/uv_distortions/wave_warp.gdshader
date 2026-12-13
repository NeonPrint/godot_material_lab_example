shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms wave_warp;
uniform int example_type : hint_enum("Example1", "Example2", "Example3") = 0;
uniform float amplitude_x = -0.686;
uniform float amplitude_y = -0.01;
uniform float frequency_x = 0.0;
uniform float frequency_y = 0.55;
uniform float circle_size = 1.08;
uniform float glow_max = 1.0;
uniform float outline_thickness = 0.015;
uniform float subdivisions = 20.0;
uniform vec3 color_1 : source_color = vec3(1.0, 0.0, 0.0);
uniform vec3 color_2 : source_color = vec3(0.0, 0.0, 1.0);
uniform vec3 color_3 : source_color = vec3(0.0, 1.0, 0.0);

void fragment() {
	float motion = loop_0_1(TIME, 0.3);
	vec2 warped_uv = uv_wave_warp(
			UV,
			0.0,
			motion,
			frequency_x,
			frequency_y,
			amplitude_x,
			amplitude_y).warped_uvs;

	sdf_shape_params circle_params;
	circle_params.glow_min = 0.0;
	circle_params.glow_max = glow_max;
	circle_params.stroke_thickness = outline_thickness;
	circle_params.is_stroke_thickness_relative_to_size = true;
	sdf_shape_result circle = sdf_circle(warped_uv, circle_size, circle_params);

	if (example_type == 0) {
		COLOR = vec4(vec3(1.0), circle.outline);
	} else if (example_type == 1) {
		vec3 inner_color = mix(color_3, color_2, circle.fill - circle.outline);
		vec3 final_color = mix(color_1, inner_color, circle.fill);
		COLOR = vec4(final_color, 1.0);
	} else {
		vec2 tiled_uv = fract(UV * vec2(1.0, subdivisions));
		vec2 translated_uv = uv_translate_raw(tiled_uv, vec2(circle.sdf));
		float opacity = clamp(1.0 - translated_uv.y, 0.0, 1.0);
		COLOR = vec4(vec3(1.0), opacity);
	}
}
