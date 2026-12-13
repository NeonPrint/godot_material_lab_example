shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms truchet_mask;
uniform int example_type : hint_enum("Outline", "Wave Rings", "Filled Regions", "Diagonal Lines") = 0;
uniform float truchet_tiling = 6.0;
uniform float line_thickness = 0.18;
uniform float feather = 0.01;
uniform float wave_max_iterations = 4.0;

void fragment() {
	// Match UE Floor(Time) * 49 * Sine(Floor(Time) + 0.123) where Sine has Period = 1.0.
	float stepped_time = floor(TIME);
	float seed = (stepped_time * 49.0) * sin((stepped_time + 0.123) * TAU);

	vec2 tiling = vec2(truchet_tiling);
	float opacity = 0.0;

	if (example_type == 0) {
		opacity = uv_truchet(UV, tiling, line_thickness, feather, false, false, 0.1, 7.0, seed, TIME).mask;
	} else if (example_type == 1) {
		float sdf = uv_truchet(UV, tiling, line_thickness, feather, false, false, 0.1, 7.0, seed, TIME).sdf;
		float wave_iterations = mix(1.0, wave_max_iterations, sine_time_0_1(TIME, 0.2));
		float wave = cos(sdf * wave_iterations * TAU);
		opacity = smoothstep(0.0, feather, wave);
	} else if (example_type == 2) {
		opacity = uv_truchet(UV, tiling, line_thickness, feather, true, false, 0.1, 7.0, seed, TIME).mask;
	} else {
		opacity = uv_truchet(UV, tiling, line_thickness, feather, false, true, 0.1, 7.0, seed, TIME).mask;
	}

	COLOR = vec4(vec3(1.0), opacity);
}
