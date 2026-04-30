shader_type spatial;
render_mode unshaded, blend_mix, cull_back;


uniform float wave_rate = 1.3;
uniform float wave_amp = 0.12;
uniform float wave_freq = 5.;

uniform float depth_scalar = 0.4;
uniform float depth_lower_bound : hint_range(0.0, 1.0, 0.0001) = 0.25;
uniform float depth_upper_bound : hint_range(0.0, 1.0, 0.0001) = 1.;



uniform float refraction_rate = 0.3;
uniform float refraction_amp = 2.;


uniform float amplitude_x = 5.0;
uniform float rate_y = 0.5;
uniform float amplitude_y = 5.0;

uniform float foam_rate = 0.1;
uniform float foam_scalar = 3.0;
uniform float foam_offset = 0.0;

uniform vec4 shallow_water_albedo : source_color = vec4(1.);
uniform vec4 deep_water_albedo : source_color = vec4(1.);
uniform vec4 foam_albedo : source_color = vec4(1.);
uniform sampler2D noise_tex : source_color,repeat_enable;

uniform sampler2D foam_noise_tex : source_color, repeat_enable;


varying float z_dist;


// Get texel from screen texture
vec4 screen_texel(sampler2D screen_tex, vec2 screen_uv, vec2 vp_size) {
	ivec2 coord = clamp(ivec2(screen_uv * vp_size), ivec2(0), ivec2(vp_size-1.));
	return texelFetch(screen_tex, coord, 0);
}

// Get texel from depth texture
float depth_texel(sampler2D depth_tex, vec2 screen_uv, vec2 vp_size) {
	ivec2 coord = clamp(ivec2(screen_uv * vp_size), ivec2(0), ivec2(vp_size-1.));
	return texelFetch(depth_tex, coord, 0).r;
}

// Get the linear depth of a texel from depth texture
float get_linear_depth(sampler2D depth_tex, vec2 screen_uv, vec2 vp_size, mat4 inv_proj_matrix) {
	float depth = depth_texel(depth_tex, screen_uv, vp_size);
	vec3 ndc = vec3(screen_uv, depth) * 2.0 - 1.0;
	vec4 view = inv_proj_matrix * vec4(ndc, 1.0);
	view.xyz /= view.w;
	return -view.z;
}


void vertex() {
	
	// Displace vertices
	//VERTEX.y += (texture(noise_tex, vec2(UV.xy*0.1 + TIME * 0.1 * wave_rate)).r - 0.5) * wave_amp*2.;
	
	if (true) {
		VERTEX.y += sin(TIME * wave_rate + (VERTEX.x + VERTEX.z) * wave_freq) * wave_amp;
	}
	
	// Get depth of water surface
	z_dist = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z * -1.0;
}


void fragment() {
	
	//float z_dist = length(VERTEX)-1.;
	
	// Linear depth of the current fragment, between 0 and 1
	float linear_depth = get_linear_depth(DEPTH_TEXTURE, SCREEN_UV, VIEWPORT_SIZE, INV_PROJECTION_MATRIX);
	
	// Scaled depth of current fragment below surface of the water, between 0 and 1
	float water_depth = linear_depth - z_dist/2.;
	//water_depth = round(water_depth * 20.)/20.;
	
	// Set bounds for water depth fading
	float binded_water_depth = mix(depth_lower_bound, depth_upper_bound, clamp(water_depth * depth_scalar, 0., 1.));
	
	// Displacement vector based on noise texture
	float displacement = (texture(noise_tex, UV + TIME * 0.1 * refraction_rate).r - 0.5) * refraction_amp * 0.01;
	
	vec2 displacement2;
	if (true) {
		float wavelength_x = 100.;
		float amp_x = 2.;

		float wavelength_y = 100.;
		float amp_y = 0.;
		
		displacement2 = vec2(
			sin(TIME*3. - (binded_water_depth * 0.5 * wavelength_x)) * 1./VIEWPORT_SIZE.x * amp_x,
			sin(TIME*3. - (binded_water_depth * 0.5 * wavelength_y)) * 1./VIEWPORT_SIZE.y * amp_y
		);
	} 
	
	// Screen UV with displacement added
	vec2 refraction_uv = SCREEN_UV + displacement * binded_water_depth;
	
	// Linear depth of the refracted fragment, between 0 and 1
	float refracted_linear_depth = get_linear_depth(DEPTH_TEXTURE, refraction_uv, VIEWPORT_SIZE, INV_PROJECTION_MATRIX);
	
	// If the refracted texel IS NOT beneath the surface of the water
	if (refracted_linear_depth < z_dist / 2.) {
		// Use the unrefracted texel
		vec3 unrefracted = screen_texel(SCREEN_TEXTURE, SCREEN_UV, VIEWPORT_SIZE).rgb;
		ALBEDO = mix(mix(unrefracted, shallow_water_albedo.rgb, shallow_water_albedo.a), deep_water_albedo.rgb, binded_water_depth);
	} 
	
	// If the refracted texel IS beneath the surface of the water
	else {
		// Scaled depth of refracted fragment below surface of the water, between 0 and 1
		float refracted_water_depth = refracted_linear_depth - z_dist/2.0;
		
		// Set bounds for refracted water depth fading
		float binded_refracted_water_depth = mix(depth_lower_bound, depth_upper_bound, clamp(refracted_water_depth * depth_scalar, 0.,1.));
		
		// Use the refracted texel
		vec3 refraction = screen_texel(SCREEN_TEXTURE, refraction_uv, VIEWPORT_SIZE).rgb;
		ALBEDO = mix(mix(refraction, shallow_water_albedo.rgb, shallow_water_albedo.a), deep_water_albedo.rgb, binded_refracted_water_depth);
	}
	
	// Add foam
	float foam = (water_depth-foam_offset) * texture(foam_noise_tex, UV + TIME * 0.1 * foam_rate).r;
	foam = 1.-(foam * foam_scalar - 0.5);
	foam = float(foam - texture(noise_tex, UV + TIME * 0.2 * foam_rate).r * 0.6 >= 1.);
	ALBEDO = mix(ALBEDO, foam_albedo.rgb, foam * foam_albedo.a);
	
}