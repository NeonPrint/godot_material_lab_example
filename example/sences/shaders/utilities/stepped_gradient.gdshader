shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms stepped_gradient_demo;
uniform int mode : hint_enum("LinearGradient", "RadialProgress", "ImagePosterize") = 0;
uniform sampler2D source_texture : source_color, repeat_enable;

void fragment() {
	if (mode == 0) {
		float stepped = stepped_gradient(UV.x, 6.0).range;
		float blend = clamp(mix(-0.2, 1.2, ping_pong_0_1(TIME, 0.15)), 0.0, 1.0);
		float val = mix(stepped, UV.x, blend);
		COLOR = vec4(vec3(val), 1.0);
	} else if (mode == 1) {
		float angle = 1.0 - polar_coordinates(UV).angle_gradient;
		float stepped_diff = stepped_gradient(angle, 12.0).difference;

		float progress = clamp(mix(-0.1, 1.0, loop_0_1(TIME, 0.1)), 0.0, 1.0);
		float segment_mask = max(ceil(progress - stepped_diff), 0.2);

		sdf_shape_params circle_params;
		circle_params.glow_min = 0.0;
		circle_params.glow_max = 0.02;
		circle_params.stroke_thickness = 0.1;
		circle_params.is_stroke_thickness_relative_to_size = true;
		float ring = sdf_circle(UV, 0.7, circle_params).outline * segment_mask;

		float grad_blend = clamp(mix(-0.3, 1.1, ping_pong_0_1(TIME, 0.1)), 0.0, 1.0);
		float alpha = clamp(ring + mix(0.0, stepped_diff, grad_blend), 0.0, 1.0);
		COLOR = vec4(vec3(1.0), alpha);
	} else {
		vec4 tex = texture(source_texture, UV);
		float steps_t = clamp(mix(-0.2, 1.2, ping_pong_0_1(TIME, 0.2)), 0.0, 1.0);
		float num_steps = mix(2.0, 8.0, steps_t);
		float val = stepped_gradient(tex.r, num_steps).range;
		COLOR = vec4(vec3(val), tex.a);
	}
}
