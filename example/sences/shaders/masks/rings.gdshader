shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms rings;
uniform int example_type : hint_enum("ConcentricRings", "RotatedRadialSegments") = 0;

void fragment() {
	float opacity = 0.0;

	if (example_type == 0) {
		float stepped = stepped_gradient(ping_pong_0_1(TIME, 0.3), 4.0).range;
		float subdivisions = gradient_4_float(
				stepped,
				1.0,
				2.0,
				3.0,
				4.0,
				0.0,
				1.0 / 3.0,
				2.0 / 3.0,
				1.0);
		opacity = uv_ring_mask(UV, vec2(0.5, 0.7), subdivisions, true);
	} else {
		float ring_mask = uv_ring_mask(UV, vec2(0.0, 1.0), 3.0, false);
		float sine = sine_time_0_1(TIME, 0.2);
		float rotation = mix(-0.05, 0.05, mix(sine, 1.0 - sine, ring_mask));
		vec2 rotated_uv = uv_rotate(UV, vec2(0.5), rotation);
		opacity = uv_radial_segments_mask(rotated_uv, 0.1, 0.5, 3.0).triangles;
	}

	COLOR = vec4(vec3(1.0), opacity);
}
