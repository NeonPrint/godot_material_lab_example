shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms blind;
uniform int example_type : hint_enum("BlindMaskBase", "SwipeAnimation") = 0;
uniform float tiling = 5.0;
uniform float speed = 0.2;
uniform float time_offset = 0.4;

void fragment() {
	float opacity = 0.0;

	if (example_type == 0) {
		float ease = ease_in_out_sine(loop_0_1(TIME, 0.3));
		float rotation = mix(0.0, -0.125, ease);
		opacity = uv_blind_mask(UV, rotation, ease, 2.0, 0.02).one_sided;
	} else {
		float blind = uv_blind_mask(UV, -0.125, 0.5, tiling, 0.02).one_sided;
		float stripes_a = step(blind, 0.5);
		float stripes_b = step(0.5, blind);

		vec2 scaled_uv = uv_scale(UV, vec2(0.5), vec2(sqrt(2.0)));
		vec2 rotated_uv = uv_rotate(scaled_uv, vec2(0.5), -0.125);
		float diagonal_gradient = uv_symmetry(rotated_uv).symmetric_uv.x;
		float stepped_diagonal = stepped_gradient(diagonal_gradient, tiling / 2.0).range;

		float displaced_time = time_displace(TIME, time_offset, stepped_diagonal);
		float sweep = clamp(sin(displaced_time * speed * TAU), 0.0, 1.0);

		float sweep_top = stripes_a * ceil(sweep - UV.y);
		float sweep_bottom = stripes_b * ceil(sweep - (1.0 - UV.y));
		opacity = max(sweep_top, sweep_bottom);
	}

	COLOR = vec4(vec3(1.0), opacity);
}
