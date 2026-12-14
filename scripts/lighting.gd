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
	preset(2)
	apply(0.)

func preset(q:int) -> void:
	quality=q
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
