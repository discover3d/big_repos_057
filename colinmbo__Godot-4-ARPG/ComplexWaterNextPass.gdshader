shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

varying float height;
varying float global_height;

uniform float fade_scalar = 0.25;
uniform float fade_lower_bound = 0.2;
uniform float fade_upper_bound= 0.8;

uniform vec4 water_albedo : source_color = vec4(1.);

void vertex() {
	height = VERTEX.y;
	global_height = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	
	ALBEDO = water_albedo.rgb;
	ALPHA = clamp(-height+0.5, fade_lower_bound, fade_upper_bound) * fade_scalar;

}