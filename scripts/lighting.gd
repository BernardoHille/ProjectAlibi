extends WorldEnvironment
var sun:=DirectionalLight3D.new()
var sky_mat:=ShaderMaterial.new()
var world_water:ShaderMaterial
var dusk:=0.
var quality:=2
var bulbs:Array[OmniLight3D]=[]

func setup(world:Node) -> void:
	bulbs=world.lights
	world_water=world.water
	environment=Environment.new()
	var e:=environment
	e.background_mode=Environment.BG_SKY
	e.sky=Sky.new()
	sky_mat.shader=preload("res://shaders/serra.gdshader")
	e.sky.sky_material=sky_mat
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode=Environment.TONE_MAPPER_ACES
	e.tonemap_white=6.0
	e.tonemap_exposure=.86
	e.adjustment_enabled=true
	e.adjustment_contrast=1.091
	e.adjustment_saturation=1.04
	e.glow_enabled=true
	e.glow_intensity=.47
	e.glow_bloom=.025
	e.ssao_radius=.73
	e.ssao_intensity=2.25
	e.fog_enabled=true
	e.fog_density=.0047
	e.fog_sun_scatter=.064
	e.volumetric_fog_density=.00038
	e.volumetric_fog_length=35
	e.volumetric_fog_ambient_inject=.11
	e.volumetric_fog_anisotropy=.52
	add_child(sun)
	sun.look_at(Vector3(.85,-.29,.44),Vector3.UP)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=65.
	sun.shadow_bias=.028
	sun.shadow_normal_bias=.64
	sun.light_angular_distance=.45
	sun.light_volumetric_fog_energy=3.2
	practicals()
	preset(2)
	apply(0.)

func preset(q:int) -> void:
	quality=q
	for light in accents:
		light.shadow_enabled=q==2
		light.visible=q>0
	environment.volumetric_fog_enabled=q>0
	environment.ssao_enabled=q>0
	environment.ssil_enabled=q==2
	environment.ssil_intensity=.7
	environment.ssil_radius=2.65
	environment.ssr_enabled=q==2
	environment.ssr_max_steps=36
	environment.ssr_fade_in=.16
	environment.ssr_fade_out=2.4
	get_viewport().scaling_3d_scale=[.62,.8,1.][q]
	get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA if q>0 else Viewport.SCREEN_SPACE_AA_DISABLED
	sun.directional_shadow_max_distance=[32.,50.,65.][q]

func apply(amount:float) -> void:
	dusk=amount
	world_water.set_shader_parameter("night",dusk)
	var beam:=get_node_or_null("../Casa/Poente") as SpotLight3D
	if beam: beam.light_energy=5.8*(1.-dusk)
	sky_mat.set_shader_parameter("dusk",dusk)
	sun.light_color=Color("ffc17e").lerp(Color("8cbaff"),dusk)
	sun.light_energy=lerpf(2.12,.38,dusk)
	environment.ambient_light_color=Color("bac9ec").lerp(Color("86a8ea"),dusk)
	environment.ambient_light_energy=lerpf(.37,.355,dusk)
	environment.fog_light_color=Color("efb491").lerp(Color("5066a1"),dusk)
	for l in bulbs: l.light_energy=l.get_meta("power")*lerpf(.9,1.35,dusk)

var accents:Array[SpotLight3D]=[]

func accent(p:Vector3,at:Vector3,tint:String,power:float,distance:float,angle:float) -> void:
	var light:=SpotLight3D.new()
	add_child(light)
	light.position=p
	light.look_at(at)
	light.light_color=Color(tint)
	light.light_energy=power
	light.light_specular=.26
	light.spot_range=distance
	light.spot_attenuation=.72
	light.spot_angle=angle
	light.spot_angle_attenuation=1.3
	light.shadow_bias=.046
	light.shadow_normal_bias=.61
	light.light_volumetric_fog_energy=.52
	light.distance_fade_enabled=true
	light.distance_fade_begin=16.
	light.distance_fade_length=6.
	light.distance_fade_shadow=14.
	accents.append(light)

func practicals() -> void:
	accent(Vector3(-3.52,2.71,20.84),Vector3(-1.78,.77,19.79),"ffc78b",2.17,5.2,39.)
	accent(Vector3(7.86,2.407,2.79),Vector3(9.61,.67,1.64),"ffd69b",1.87,4.2,47.)
	accent(Vector3(11.42,2.206,-2.54),Vector3(11.45,.98,-3.19),"ffdcab",1.04,2.9,55.)
	accent(Vector3(12.13,6.879,1.44),Vector3(10.46,4.08,.27),"ffd09b",2.26,5.4,40.)
	accent(Vector3(-10.87,6.86,-1.16),Vector3(-10.29,3.82,-3.65),"ffca80",3.44,6.9,36.)
	accent(Vector3(-8.17,2.46,-7.39),Vector3(-9.41,.81,-7.04),"ffba7b",1.93,4.4,41.)
	accent(Vector3(-10.64,-1.07,-6.24),Vector3(-11.49,-2.53,-1.22),"ffac66",5.98,7.,26.)
	accent(Vector3(-12.96,-.79,1.43),Vector3(-10.72,-3.45,2.32),"7ad7ff",3.22,5.3,33.)
	accent(Vector3(-4.21,-.86,-6.49),Vector3(-2.3,-2.78,-8.6),"90c7ff",2.87,5.41,30.)
	accent(Vector3(19.74,2.96,3.1),Vector3(18.97,.26,5.63),"91bcdd",3.7,6.1,43.)
	accent(Vector3(1.21,3.45,8.85),Vector3(.42,.36,5.85),"f9c789",2.7,6.9,44.)

func _process(_dt:float) -> void:
	if not environment: return
	var cam:=get_viewport().get_camera_3d()
	if cam:
		var depth:=smoothstep(.14,2.22,-cam.global_position.y)
		environment.ambient_light_energy=lerpf(.37,.355,dusk)*(1.-depth*.43)
		environment.fog_light_color=Color("efb491").lerp(Color("5066a1"),dusk).lerp(Color("52768b"),depth*.69)
