shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D paint : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.);
uniform float exposure = 1.0;
uniform float material_gloss = 0.0;
void fragment() {
	vec3 diffuse = texture(paint,UV).rgb;
	ALBEDO = min(vec3(.89),pow(diffuse,vec3(.85))*tint*exposure);
	ROUGHNESS = .862 - material_gloss * .32;
	SPECULAR = .2 + material_gloss * .23;
	RIM = .16;
	RIM_TINT = .54;
}
