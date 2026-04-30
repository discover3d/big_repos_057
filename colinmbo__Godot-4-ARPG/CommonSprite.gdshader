shader_type spatial;
render_mode unshaded,blend_mix,cull_back,shadows_disabled, depth_draw_always;

// DEPTH_PREPASS_ALPHA TO DRAW OUTLINE BEHIND (if outline render priority is lower), DEPTH_DRAW_ALWAYS TO DRAW OUTLINE ON TOP (if outline priority is higher)

uniform vec4 albedo : source_color = vec4(1.);
uniform sampler2D texture_albedo : source_color,filter_nearest,repeat_enable;

// Boolean instance uniforms are bugged and don't work currently
instance uniform vec4 color_overlay : source_color = vec4(1.,1.,1.,0.);
//instance uniform float instance_alpha : hint_range(0., 1., 0.01) = 1.;

varying vec4 depth_pos;


void vertex() {
	
	// Standard Billboarding
	//MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	
	// Store depth before billboard transformation
	mat4 upright = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], MODEL_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	depth_pos = PROJECTION_MATRIX * (upright * vec4(VERTEX, 1.0));
	
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	
	// Perspective scale clamping (to reduce distortion from upscaling)
	float s = -(MODELVIEW_MATRIX)[3].z / PROJECTION_MATRIX[0][0];
	float w = (VIEWPORT_SIZE.x / 2.) * 0.05;//half the viewport width * max size (sprite pixel size)
	float max_size_thresh = 0.5;
	if (s < w + max_size_thresh) {
		float scale = s / w;
		MODELVIEW_MATRIX[0] *= scale;
		MODELVIEW_MATRIX[1] *= scale;
		MODELVIEW_MATRIX[2] *= scale;
	}
	
}


void fragment() {
	vec4 albedo_tex = texture(texture_albedo,UV);
	
	ALBEDO = mix(albedo.rgb * albedo_tex.rgb, color_overlay.rgb, color_overlay.a);
	
	float alpha = albedo_tex.a * albedo.a;
	//ALPHA = alpha;
	
	// Dithering
	int x = int(FRAGCOORD.x) % 4;
	int y = int(FRAGCOORD.y) % 4;
	int index = x + y * 4;
	float limit = 0.0;
	if (x < 8) {
		if (index == 0) limit = 0.0625;
		if (index == 1) limit = 0.5625;
		if (index == 2) limit = 0.1875;
		if (index == 3) limit = 0.6875;
		if (index == 4) limit = 0.8125;
		if (index == 5) limit = 0.3125;
		if (index == 6) limit = 0.9375;
		if (index == 7) limit = 0.4375;
		if (index == 8) limit = 0.25;
		if (index == 9) limit = 0.75;
		if (index == 10) limit = 0.125;
		if (index == 11) limit = 0.625;
		if (index == 12) limit = 1.0;
		if (index == 13) limit = 0.5;
		if (index == 14) limit = 0.875;
		if (index == 15) limit = 0.375;
	}
	if (alpha < limit)
		discard;

	float A = PROJECTION_MATRIX[2].z;
    float B = PROJECTION_MATRIX[3].z;
	float depth_thresh = 0.2;
	float depth = depth_pos.z - depth_thresh;
	DEPTH = 1. * (-A * depth + B) / depth;

}
