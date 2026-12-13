shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms radial_segments;
uniform int example_type : hint_enum("Configurations", "LightRays", "SegmentedProgress") = 0;

void fragment() {
	vec3 color = vec3(1.0);
	float opacity = 0.0;

	if (example_type == 0) {
		float stepped = stepped_gradient(loop_0_1(TIME, 0.1), 4.0).range;
		float subdivisions = gradient_4_float(
				stepped,
				3.0,
				4.0,
				5.0,
				6.0,
				0.0,
				1.0 / 3.0,
				2.0 / 3.0,
				1.0);
		float spacing = ping_pong_0_1(TIME, 0.4);
		float feather = 1.0 - spacing;
		opacity = uv_radial_segments_mask(UV, spacing, feather, subdivisions).triangles;
	} else if (example_type == 1) {
		float loop_anim = loop_0_1(TIME, 0.05);
		float ping_pong_anim = ping_pong_0_1(TIME, 0.05);

		vec2 translated_uv = uv_translate_raw(UV, vec2(-1.0));
		vec2 rays_uv_1 = uv_rotate(translated_uv, vec2(0.5), loop_anim * 0.5);
		float rays_1 = uv_radial_segments_mask(rays_uv_1, 0.2, 0.5, 6.0).triangles * 0.8;

		vec2 rays_uv_2 = uv_rotate(translated_uv, vec2(0.5), loop_anim * -0.7);
		float spacing_2 = mix(0.1, 0.5, ping_pong_anim);
		float feather_2 = mix(0.8, 0.5, ping_pong_anim);
		float rays_2 = uv_radial_segments_mask(rays_uv_2, spacing_2, feather_2, 8.0).triangles * 0.8;

		vec3 linear_color = vec3(0.729347, 0.0, 1.0)
				+ mix(vec3(0.0), vec3(0.0, 0.504270, 0.588542), rays_2);
		color = pow(clamp(linear_color, 0.0, 1.0), vec3(1.0 / 2.2));
		opacity = clamp(rays_1 + rays_2, 0.0, 1.0);
	} else {
		float steps = 12.0;
		vec2 sectors_uv = uv_rotate(UV, vec2(0.5), -0.04);
		float sectors_mask = uv_radial_segments_mask(sectors_uv, 0.07, 0.05, steps).triangles;

		float angle_gradient = polar_coordinates(UV).angle_gradient;
		float stepped_progress = stepped_gradient(1.0 - angle_gradient, steps).difference;
		float progress = loop_0_1(TIME, 0.3);
		float progress_mask = ceil(progress - stepped_progress);

		sdf_shape_params circle_params;
		circle_params.glow_min = 0.0;
		circle_params.glow_max = 0.02;
		circle_params.stroke_thickness = 0.1;
		circle_params.is_stroke_thickness_relative_to_size = true;
		float ring_mask = sdf_circle(UV, 0.8, circle_params).outline;

		float active_progress = min(min(progress_mask, sectors_mask), ring_mask);
		float ghost_progress = min(sectors_mask, ring_mask) * 0.3;
		opacity = max(active_progress, ghost_progress);
	}

	COLOR = vec4(color, opacity);
}
