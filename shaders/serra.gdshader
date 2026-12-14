shader_type sky;
uniform float dusk = 0.0;
uniform vec3 sun_dir = vec3(-0.85,0.29,-0.44);
float hash(vec2 p) {return fract(sin(dot(p,vec2(89.71,36.14)))*5638.9);}
float cloud(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void sky(){
	vec3 d=EYEDIR;
	float h=max(d.y,0.);
	float a=max(dot(d,normalize(sun_dir)),0.);
	vec3 horizon=mix(vec3(1.25,.6,.28),vec3(.164,.155,.26),dusk);
	vec3 top=mix(vec3(.12,.26,.46),vec3(.008,.017,.055),dusk);
	vec3 c=mix(horizon,top,smoothstep(.0,.54,pow(h,.79)));
	vec2 uv=d.xz/(h+.08)*vec2(1.4,4.8);
	float n=cloud(uv)*.52+cloud(uv*2.52)*.28+cloud(uv*6.3)*.15+cloud(uv*14.)*.05;
	c=mix(c,mix(vec3(1.25,.69,.49),vec3(.06,.066,.155),dusk),smoothstep(.47,.72,n)*smoothstep(.01,.24,h)*.79);
	c+=vec3(1.,.52,.18)*(pow(a,7.)*.45+pow(a,90.)*2.+smoothstep(.99945,.99964,a)*15.)*(1.-dusk);
	c+=step(.998,hash(floor(d.xz/(h+.2)*560.)))*dusk*.75*smoothstep(.24,.7,h);
	COLOR=c;
}
