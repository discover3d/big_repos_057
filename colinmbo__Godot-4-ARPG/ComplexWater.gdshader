shader_type spatial;
render_mode unshaded, blend_mul, cull_back, depth_draw_never;

varying float z_dist;

uniform float fade_scalar = 0.25;
uniform float fade_lower_bound = 0.2;
uniform float fade_upper_bound= 0.8;

uniform float rate_x = 0.5;
uniform float amplitude_x = 5.0;
uniform float rate_y = 0.5;
uniform float amplitude_y = 5.0;

uniform sampler2D noise_tex : source_color,filter_nearest,repeat_enable;

uniform vec4 water_albedo : source_color = vec4(1.);

float get_linear_depth(vec2 screen_uv, mat4 inv_proj_matrix, float depth) {
	vec3 ndc = vec3(screen_uv, depth) * 2.0 - 1.0;
	vec4 view = inv_proj_matrix * vec4(ndc, 1.0);
	view.xyz /= view.w;
	return -view.z;
}

void vertex() {
   z_dist = clamp((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z * -1.0,0.0,50.0);
}

void fragment() {
	
	// Depth fade
	float depth = get_linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX, texture(DEPTH_TEXTURE, SCREEN_UV).r);
	float fade_value = (depth - z_dist/2.0) * fade_scalar;
	float fade_value_clamped = clamp(fade_value, fade_lower_bound, fade_upper_bound);
	
	float translate_x = texture(noise_tex, vec2(UV.x + TIME * 0.1 * rate_x, UV.y)).r - 0.5;
	float translate_y = texture(noise_tex, vec2(UV.x, UV.y + TIME * 0.1 * rate_y)).r - 0.5;
	
	float refracted_u = SCREEN_UV.x + translate_x * amplitude_x*0.01 * fade_value_clamped;
	float refracted_v = SCREEN_UV.y + translate_y * amplitude_y*0.01 * fade_value_clamped;
	vec2 refracted_uv = vec2(refracted_u, refracted_v);
	
	
	vec3 standard = texelFetch(SCREEN_TEXTURE, ivec2(SCREEN_UV * VIEWPORT_SIZE), 0).rgb;
	vec3 refraction = texelFetch(SCREEN_TEXTURE, ivec2(clamp(refracted_uv,vec2(0.), vec2(0.9999)) * VIEWPORT_SIZE), 0).rgb;
	
	//ALBEDO = mix(vec3(1.), mix(albedo.rgb, refraction, 0.5), fade_value_clamped);
	
	ALBEDO = refraction/standard;
	//ALBEDO = refraction/standard;
	//ALBEDO = refraction/standard;
	
	//ALBEDO = mix(vec3(200.), ALBEDO, clamp(fade_value*20., 0., 1.));
	//ALBEDO = mix(vec3(1.), ALBEDO, fade_value*20.);
	//if (fade_value < 0.05) {
	//	ALBEDO = texelFetch(SCREEN_TEXTURE, ivec2(SCREEN_UV * VIEWPORT_SIZE), 0).rgb + 0.75;
	//}
	//ALPHA = 0.9;

}