shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms shape;
uniform float size = 0.7;
uniform float corner_roundness = 0.0;
uniform float shape_opacity = 1.0;
uniform vec4 shape_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

group_uniforms shadow;
uniform float shadow_size = 0.6;
uniform float shadow_glow = 0.3;
uniform float shadow_opacity = 1.0;
uniform vec2 shadow_offset = vec2(0.05, -0.05);
uniform vec4 shadow_color : source_color = vec4(0.636519, 0.636519, 0.636519, 1.0);

group_uniforms stroke;
uniform float stroke_thickness = 0.2;
uniform float stroke_opacity = 1.0;
uniform vec4 stroke_color : source_color = vec4(0.979017, 0.571654, 1.0, 1.0);
uniform bool animate_stroke = true;

void fragment() {
	float animation = ping_pong_0_1(TIME, 0.3);
	vec4 roundness = vec4(corner_roundness * animation);

	sdf_shape_params shadow_params;
	shadow_params.glow_min = 0.0;
	shadow_params.glow_max = max(shadow_glow * animation, 0.001);
	shadow_params.stroke_thickness = 0.1;
	shadow_params.is_stroke_thickness_relative_to_size = true;

	vec2 shadow_uv = uv_translate_raw(UV, shadow_offset);
	float glow = sdf_box(shadow_uv, vec2(shadow_size), shadow_params, roundness, 0.0, true).fill * shadow_opacity;

	sdf_shape_params shape_params;
	shape_params.glow_min = 0.0;
	shape_params.glow_max = 0.01;
	shape_params.stroke_thickness = 0.1;
	shape_params.is_stroke_thickness_relative_to_size = true;

	float shape = sdf_box(UV, vec2(size), shape_params, roundness, 0.0, true).fill * shape_opacity;

	sdf_shape_params stroke_params;
	stroke_params.glow_min = 0.0;
	stroke_params.glow_max = 0.01;
	stroke_params.stroke_thickness = animate_stroke ? (stroke_thickness * animation) : stroke_thickness;
	stroke_params.is_stroke_thickness_relative_to_size = true;

	float stroke = sdf_box(UV, vec2(size), stroke_params, roundness, 0.0, true).outline * stroke_opacity;

	vec3 color = mix(shadow_color.rgb, shape_color.rgb, shape);
	color = mix(color, stroke_color.rgb, stroke);
	float alpha = max(max(shape, glow), stroke);

	COLOR = vec4(color, alpha);
}
