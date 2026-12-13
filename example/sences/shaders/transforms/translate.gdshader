shader_type canvas_item;

#include "res://addons/ui_material/ui_material.gdshaderinc"

group_uniforms movement;
uniform float movement_speed = 0.5;
uniform int movement_type : hint_enum("Horizontal", "Vertical", "AlongTheBorder") = 0;

void fragment() {
	float ping_pong_animation = ping_pong_0_1(TIME, movement_speed);

	vec2 horizontal_movement = vec2(mix(-0.25, 0.25, ping_pong_animation), 0);
	vec2 vertical_movement   = vec2(0, mix(-0.25, 0.25, ping_pong_animation));
	
	// Movement along the border: alternate vertical and horizontal movement.
	// More info https://www.desmos.com/calculator/p0i9holdju
	float along_border_movement_x_offset = clamp(-4.0 * abs(loop_0_1(TIME, movement_speed) - 0.625) + 1.5, 0.0, 1.0);
	float along_border_movement_y_offset = clamp(-4.0 * abs(loop_0_1(TIME, movement_speed) - 0.375) + 1.5, 0.0, 1.0);
	vec2 along_border_movement = vec2(
		mix(-0.25, 0.25, along_border_movement_x_offset),
		mix(-0.25, 0.25, along_border_movement_y_offset)
	);
	
	vec2 final_movement = vec2(0.0);
	switch (movement_type){
		case 0: final_movement = horizontal_movement;   break;
		case 1: final_movement = vertical_movement;     break;
		case 2: final_movement = along_border_movement; break;
	}
	
	vec2 translated_uv = uv_translate_raw(UV, final_movement);

	sdf_shape_params shape_params;
	shape_params.glow_min = 0.0;
	shape_params.glow_max = 0.01;
	shape_params.stroke_thickness = 0.1;
	shape_params.is_stroke_thickness_relative_to_size = true;	
	sdf_shape_result shape = sdf_box(translated_uv, vec2(0.5, 0.5), shape_params, vec4(0.0), 0.0, true);

	COLOR = vec4(vec3(1.0), shape.fill);
}
