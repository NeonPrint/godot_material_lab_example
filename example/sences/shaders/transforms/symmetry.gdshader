shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms symmetry;
uniform sampler2D source_texture : source_color, repeat_enable;
uniform bool use_box = false;
uniform bool mirror_y = true;
uniform vec2 scale = vec2(1.0, 0.5);
uniform vec2 offset = vec2(0.0, 0.0);
uniform float rotation_speed = 0.0;
uniform float rotation_a = 0.0;
uniform float rotation_b = 0.0;

void fragment() {
	float ping_pong = ping_pong_0_1(TIME, rotation_speed);
	float rotation = mix(rotation_a, rotation_b, ease_in_quint(ping_pong));

	// Matches MF_UI_Symmetry default Symmetry axis = 1.0 (left/right mirror across center).
	vec2 symmetry_uv = uv_symmetry(UV, 1.0, offset, mirror_y, rotation, scale).symmetric_uv;

	if (use_box) {
		sdf_shape_params shape_params;
		shape_params.glow_min = 0.0;
		shape_params.glow_max = 0.02;
		shape_params.stroke_thickness = 0.1;
		shape_params.is_stroke_thickness_relative_to_size = true;
		// keep_aspect_ratio = false because symmetry_uv is discontinuous (fract) and non-uniformly scaled.
		sdf_shape_result box = sdf_box(symmetry_uv, vec2(0.5), shape_params, vec4(0.0), 0.0, false);
		COLOR = vec4(vec3(1.0), box.fill);
	} else {
		COLOR = texture(source_texture, symmetry_uv);
	}
}
