shader_type spatial;

uniform sampler2D albedo_tex : source_color,filter_nearest;

void fragment() {
	ALBEDO = texture(albedo_tex, SCREEN_UV).rgb;
}
