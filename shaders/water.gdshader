shader_type spatial;
render_mode cull_disabled;
uniform vec3 deep:source_color=vec3(.035,.17,.21);
uniform vec3 rim:source_color=vec3(.098,.55,.57);
uniform float night = 0.;
void fragment(){
	vec2 p=UV*vec2(11.,4.6);
	float t=TIME*.48;
	float a=sin(p.x*3.5+p.y*8.6+t*1.73+sin(p.x*2.1-t)*2.);
	float b=cos(p.y*7.3-t*1.6+sin(p.x*3.+t)*1.2);
	float c=sin(p.y*14.3+p.x*5.1-t*.75+sin(p.y*3.+t*.9));
	vec2 d=min(UV,1.-UV)*vec2(11.,4.6);
	float edge=exp(-min(d.x,d.y)*1.25);
	float caustic=pow(max(.0,1.-abs(a+b+c*.5)),5.);
	vec2 tile=fract(p*6.+vec2(a,b)*.11);
	float grout=min(tile.x,tile.y);
	float lamps=exp(-d.y*1.05)*pow(.5+.5*cos(p.x*1.72),6.);
	ALBEDO=mix(deep,rim,.25+edge*.56+caustic*.2)*(grout<.066?.69:1.);
	NORMAL=normalize(NORMAL+vec3(.07*a,.07*b,.043*c));
	METALLIC=.37;
	ROUGHNESS=.17;
	EMISSION=rim*(caustic*.093+lamps*.66+night*(.26+edge*.24+lamps*.88));
}
