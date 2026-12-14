shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D sheet : source_color, filter_nearest_mipmap, repeat_disable;
uniform int tile;
uniform float pitch = 1.0;
uniform float gloss = 0.0;
uniform float pigment = 1.0;
uniform float value = 1.0;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}
void fragment() {
	vec2 coord = UV * pitch;
	vec2 frame = vec2(float(tile % 3),float(tile / 3));
	vec2 atlas = (frame + .012 + fract(coord) * .976) / 3.0;
	vec3 shade = textureGrad(sheet,atlas,dFdx(coord)*.275,dFdy(coord)*.275).rgb;
	vec3 lightness = vec3(dot(shade,vec3(.26,.59,.15)));
	float broad = .961 + .035*sin(world_pos.x*2.72+world_pos.z*1.77+world_pos.y*2.13);
	vec3 paint = mix(lightness*1.18,shade,pigment);
	ALBEDO = clamp(paint * value * broad * mix(COLOR.rgb,vec3(1.),pigment*.72),vec3(.002),vec3(.97));
	ROUGHNESS = clamp(.85 - gloss*.62 - lightness.x*.112,.22,.96);
	SPECULAR = .28 + gloss*.2;
}
