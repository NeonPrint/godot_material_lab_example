shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms wedges;
uniform int example_type : hint_enum("CycleMasks", "AnimatedFrame1", "AnimatedFrame2") = 0;

void fragment() {
	float opacity = 0.0;

	if (example_type == 0) {
		wedges_mask_result wedges = uv_wedges_mask(UV);
		float stepped = stepped_gradient(loop_0_1(TIME, 0.3), 3.0).range;
		opacity = gradient_3_float(
				stepped,
				wedges.subdivision_1,
				wedges.subdivision_2,
				wedges.subdivision_3,
				0.0,
				0.5,
				1.0);
	} else {
		sdf_shape_params box_params;
		box_params.glow_min = 0.0;
		box_params.glow_max = 0.01;
		box_params.stroke_thickness = 0.1;
		box_params.is_stroke_thickness_relative_to_size = true;
		float border_mask = sdf_box(UV, vec2(1.0), box_params, vec4(0.0), 0.0, true).outline;

		vec2 wedge_uv = (example_type == 2) ? uv_mirror_x(UV) : UV;
		wedges_mask_result wedges = uv_wedges_mask(wedge_uv);
		float combined_gradient = mix(UV.y, UV.x, wedges.subdivision_2);
		float frame_gradient = mix(combined_gradient, 1.0 - combined_gradient, wedges.subdivision_1);
		float animated_gradient = fract(frame_gradient - loop_0_1(TIME, 1.0));
		opacity = border_mask * animated_gradient;
	}

	COLOR = vec4(vec3(1.0), opacity);
}
