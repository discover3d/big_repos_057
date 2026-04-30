shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded, specular_disabled, shadows_disabled, ambient_light_disabled, depth_test_disabled;


uniform float depth_pow = 15.0;
uniform float line_weight = 0.1;
uniform vec3 color_line = vec3(0.0);


void vertex()
{
    POSITION = vec4(VERTEX, 1.0);
}


void fragment()
{
	vec2 screen_unit = vec2(line_weight / VIEWPORT_SIZE.x, line_weight / VIEWPORT_SIZE.y);
	        
	float lin_depth = texture(DEPTH_TEXTURE, SCREEN_UV).r;
	
	float x_max = max(texture(DEPTH_TEXTURE, SCREEN_UV + vec2(0.0, screen_unit.y)).r, texture(DEPTH_TEXTURE, SCREEN_UV + vec2(0.0, -screen_unit.y)).r);
	float y_max = max(texture(DEPTH_TEXTURE, SCREEN_UV + vec2(screen_unit.x, 0.0)).r, texture(DEPTH_TEXTURE, SCREEN_UV + vec2(-screen_unit.x, 0.0)).r);
	float xy_max = max(x_max, y_max);
	float diag_max = max(texture(DEPTH_TEXTURE, SCREEN_UV + screen_unit.xy).r, texture(DEPTH_TEXTURE, SCREEN_UV - screen_unit.xy).r);
	float diag_max2 = max(texture(DEPTH_TEXTURE, SCREEN_UV + vec2(-screen_unit.x, screen_unit.y)).r, texture(DEPTH_TEXTURE, SCREEN_UV + vec2(screen_unit.x, -screen_unit.y)).r);
	float diag_max12 = max(diag_max, diag_max2);
	lin_depth -= xy_max;
	
//	lin_depth += texture(DEPTH_TEXTURE, SCREEN_UV + screen_unit.xy).r;
//	lin_depth += texture(DEPTH_TEXTURE, SCREEN_UV - screen_unit.xy).r;
//	lin_depth += texture(DEPTH_TEXTURE, SCREEN_UV + vec2(-screen_unit.x, screen_unit.y)).r;
//	lin_depth += texture(DEPTH_TEXTURE, SCREEN_UV + vec2(screen_unit.x, -screen_unit.y)).r;
	float v = -lin_depth * pow(2., depth_pow);
	if(v < 0.25) v = 0.0;
	
	ALPHA = v;
	ALBEDO = color_line;
	
}