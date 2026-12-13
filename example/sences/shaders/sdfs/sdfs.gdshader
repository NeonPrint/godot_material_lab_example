shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms sdf_shape;
uniform int shape_type : hint_enum("Box", "Circle", "Hexagon", "Triangle") = 0;

vec3 linear_to_srgb(vec3 linear_color) {
	vec3 clamped = max(linear_color, vec3(0.0));
	vec3 low = clamped * 12.92;
	vec3 high = 1.055 * pow(clamped, vec3(1.0 / 2.4)) - 0.055;
	return mix(low, high, step(vec3(0.0031308), clamped));
}

void fragment() {
	sdf_shape_params shape_params;
	shape_params.glow_min = 0.0;
	shape_params.glow_max = 0.01;
	shape_params.stroke_thickness = 0.1;
	shape_params.is_stroke_thickness_relative_to_size = true;

	float shape_sdf = 0.0;
	switch (shape_type) {
		case 0:
			shape_sdf = sdf_box(UV, vec2(0.5), shape_params, vec4(0.0), 0.0, true).sdf;
			break;
		case 1:
			shape_sdf = sdf_circle(UV, 0.5, shape_params).sdf;
			break;
		case 2:
			shape_sdf = sdf_hexagon(UV, 0.5, shape_params, 0.0).sdf;
			break;
		case 3:
			shape_sdf = sdf_triangle(UV, 0.5, shape_params, 0.0).sdf;
			break;
	}

	float animation = ping_pong_0_1(TIME, 0.2);
	float shape_fill = 1.0 - smoothstep(0.0, 0.01, shape_sdf);
	float rounded_corner_sdf = shape_sdf - mix(0.0, 0.4, animation);
	float circle_outline = 1.0 - smoothstep(0.0, 0.02, abs(rounded_corner_sdf));

	const vec3 fill_tint_linear = vec3(1.0, 0.0, 0.913099);
	vec3 linear_rgb = mix(fill_tint_linear * abs(shape_sdf), vec3(1.0), circle_outline);
	float alpha = max(circle_outline, shape_fill);

	COLOR = vec4(linear_to_srgb(linear_rgb), alpha);
}
