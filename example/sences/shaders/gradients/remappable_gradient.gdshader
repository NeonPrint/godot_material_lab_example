shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms remappable_gradient;
uniform bool colors = false;
uniform bool cycle_gradients = false;

vec3 _linear_to_srgb(vec3 linear_color) {
	vec3 low = linear_color * 12.92;
	vec3 high = 1.055 * pow(max(linear_color, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055;
	return mix(low, high, step(vec3(0.0031308), linear_color));
}

void fragment() {
	float slow_wave = ping_pong_0_1(TIME, 0.1);
	float fast_wave = ping_pong_0_1(TIME, 0.2);

	if (colors) {
		float input_gradient = UV.x;
		if (cycle_gradients) {
			float angle_grad = polar_coordinates(UV).angle_gradient;

			sdf_shape_params circle_params;
			circle_params.glow_min = 0.0;
			circle_params.glow_max = 1.0;
			circle_params.stroke_thickness = 0.1;
			circle_params.is_stroke_thickness_relative_to_size = true;
			float radial_grad = sdf_circle(UV, 0.2, circle_params).fill;

			float cycle_alpha = stepped_gradient(loop_0_1(TIME, 0.1), uint(3)).range;
			float scaled_alpha = cycle_alpha * 2.0;
			float linear_or_angle = mix(UV.x, angle_grad, clamp(scaled_alpha, 0.0, 1.0));
			input_gradient = mix(linear_or_angle, radial_grad, clamp(scaled_alpha - 1.0, 0.0, 1.0));
		}

		// Preset linear colors matching MF_UI_RemappableGradient defaults.
		vec3 c1 = vec3(1.0, 0.036458, 0.036458);
		vec3 c2 = vec3(0.181605, 0.776042, 0.145508);
		vec3 c3 = vec3(0.736203, 0.115234, 0.921875);
		vec3 c4 = vec3(0.932292, 0.658730, 0.082547);
		vec3 c5 = vec3(0.054606, 0.129363, 0.953125);

		float p1 = mix(0.0, 0.2, fast_wave);
		float p2 = mix(0.2, 0.4, slow_wave);
		float p3 = mix(0.4, 0.6, fast_wave);
		float p4 = mix(0.6, 0.8, slow_wave);
		float p5 = mix(0.8, 1.0, fast_wave);

		vec3 linear_result = gradient_5(input_gradient, c1, c2, c3, c4, c5, p1, p2, p3, p4, p5);
		COLOR = vec4(_linear_to_srgb(linear_result), 1.0);
	} else {
		float p1 = mix(0.0, 0.25, fast_wave);
		float p2 = mix(0.3, 0.5, slow_wave);
		float p3 = mix(0.6, 0.8, fast_wave);
		float p4 = mix(0.85, 1.0, slow_wave);

		float opacity = gradient_4_float(UV.x, 0.0, 1.0, 0.2, 0.8, p1, p2, p3, p4);
		COLOR = vec4(vec3(1.0), opacity);
	}
}
