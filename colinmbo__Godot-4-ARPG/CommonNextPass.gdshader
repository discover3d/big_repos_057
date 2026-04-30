shader_type spatial;
render_mode unshaded;

uniform vec4 mix_albedo : source_color = vec4(0.0,0.0,0.0,1.0);
uniform float mix_level : hint_range(0, 1) = 0.0;

void fragment() {
	ALBEDO = mix_albedo.rgb;
	ALPHA = mix_level;
}
