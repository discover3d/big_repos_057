shader_type spatial;
render_mode unshaded, blend_mix, cull_back;

varying float z_dist;

uniform float foam_bound = 0.2;
uniform float fade1_bound= 0.4;
uniform float fade2_bound= 0.6;
uniform float outer_bound = 0.1;

uniform float rate = 0.1;
uniform float noise_scalar = 1.0;

uniform vec4 water_albedo : source_color = vec4(1.);
uniform vec4 foam_albedo : source_color = vec4(1.);
uniform sampler2D noise_tex : source_color,filter_nearest,repeat_enable;


float get_linear_depth(vec2 screen_uv, mat4 inv_proj_matrix, float depth) {
	vec3 ndc = vec3(screen_uv, depth) * 2.0 - 1.0;
	vec4 view = inv_proj_matrix * vec4(ndc, 1.0);
	view.xyz /= view.w;
	return -view.z;
}

void vertex() {
   z_dist = (MODELVIEW_MATRIX * vec4(VERTEX, 1.)).z * -1.;
}

void fragment() {
	
	// Depth fadew
	float depth = get_linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX, texture(DEPTH_TEXTURE, SCREEN_UV).r);
	float fade_value = clamp((depth - z_dist/2.0) + texture(noise_tex, UV+TIME*rate).r * noise_scalar, 0.,1.);
	
	ALBEDO = water_albedo.rgb;
	//ALPHA = 0.95;
	if (fade_value < fade2_bound) {
		//ALBEDO = mix(ALBEDO, foam_albedo.rgb, 0.3);
		ALBEDO = ALBEDO * 2.;
		ALPHA = 0.9;
		if (fade_value < fade1_bound) {
			ALBEDO = ALBEDO * 2.;
			ALBEDO = mix(ALBEDO, foam_albedo.rgb, 0.2);
			ALPHA = 0.5;
			if (fade_value < foam_bound) {
				ALBEDO = foam_albedo.rgb;
				ALPHA = 1.;
				if (fade_value < outer_bound) {
					discard;
				}
			}
		}
	}
	
	// uncomment this and set blend mode to add for clouds
	//ALBEDO = vec3(1.) * fade_value;
}