extends "actor.gd"

enum Mood { ROTINA, SUSPEITA, ABORDAGEM, BUSCA, CONFRONTO, AFASTADO }
var brain:=Mood.ROTINA
var suspicion:=0.
var grace:=0.
var perception:=0.
var seen:=false
var security:=false
var route:Array=[]
var stop:=0
var wait:=0.
var agent:=NavigationAgent3D.new()
var stuck:=0.
var refresh:=0.
var last_goal:=Vector3.INF
var hit_time:=0.
var windup:=0.
var rest_angle:=0.
var last_seen:=Vector3.ZERO
var home:=Vector3.ZERO
var awake:=true

func plan(schedule:Array) -> void:
	route=schedule
	rest_angle=rotation.y
	home=position
	security=outfit in ["guarda","chefe"]
	add_child(agent)
	agent.path_desired_distance=.36
	agent.target_desired_distance=.34
	agent.path_height_offset=.1
	agent.radius=.33
	agent.height=1.76
	wait=2.+fmod(absf(phase),4.)
	perception=absf(phase)*.006

func sees(g:Node) -> bool:
	var offset:Vector3=g.hero.position-position
	var d:=offset.length()
	if d>(8.5 if who=="marcelo" else 7.) or absf(offset.y)>2.4: return false
	if d>2.25 and -basis.z.dot(offset.normalized())<.21: return false
	return g.can_see(position+Vector3.UP*1.54,g.hero.position+Vector3.UP*(1.33-g.hero.duck*.35))

func sense(g:Node,dt:float) -> void:
	grace=maxf(0.,grace-dt)
	hit_time=maxf(0.,hit_time-dt)
	perception-=dt
	if perception<=0:
		perception=.17
		seen=sees(g)
		if seen: last_seen=g.hero.position
	if not security or dead: return
	if g.state.alert>0. and (seen or brain==Mood.CONFRONTO):
		brain=Mood.CONFRONTO
		return
	if brain==Mood.CONFRONTO:
		brain=Mood.ROTINA
		grace=6.
		suspicion=0.
	var risk:int=g.state.access(g.current_zone)
	if seen and risk>0 and grace<=0. and g.vault_time<=0:
		var rate:=.27 if risk==1 else .48
		if who=="marcelo": rate*=1.22
		if g.hero.crouching: rate*=.53
		suspicion=minf(1.,suspicion+dt*rate)
		brain=Mood.SUSPEITA
		if suspicion>=1. and g.mode=="play": g.challenge(who)
	else:
		suspicion=maxf(0.,suspicion-dt*.27)
		if suspicion==0.: brain=Mood.ROTINA

func stride(goal:Vector3,speed:float,dt:float,radius:float=.42) -> bool:
	var delta:=goal-position
	if delta.length()<radius:
		stuck=0.
		return true
	refresh-=dt
	if refresh<=0. or last_goal.distance_to(goal)>.85:
		refresh=.6
		agent.target_position=goal
		last_goal=goal
	var dir:Vector3=agent.get_next_path_position()-position
	dir.y=0.
	if agent.is_navigation_finished() and delta.length()<radius+.35:
		return true
	if dir.length()>.035:
		dir=dir.normalized()
		velocity.x=dir.x*speed
		velocity.z=dir.z*speed
		turn(dir,dt)
	if get_real_velocity().length()<.22: stuck+=dt
	else: stuck=0.
	return false

func adjust_distance(g:Node) -> void:
	var lens:Vector3=g.camera.global_position
	var head:=position+Vector3.UP*1.35
	var destination:Vector3=g.hero.position+Vector3.UP*1.39
	if g.mode=="dialogue" and g.actors.has(g.chat.speaker):
		destination=g.actors[g.chat.speaker].position+Vector3.UP*1.52
	var along:=Geometry3D.get_closest_point_to_segment(head,lens,destination)
	rig.visible=lens.distance_to(head)>.95 and (head.distance_to(along)>.42 or (talking and g.mode=="dialogue"))

func tick(g:Node,dt:float) -> void:
	adjust_distance(g)
	if dead:
		if down<1.: animate(dt,0.)
		return
	var hero:CharacterBody3D=g.hero
	var apart:=position.distance_to(hero.position)
	if apart>38. and not security and route.is_empty() and who!="rafael": return
	if g.mode=="play": sense(g,dt)
	if brain!=Mood.CONFRONTO: windup=0.
	velocity.x=0.
	velocity.z=0.
	if talking or brain==Mood.ABORDAGEM:
		if g.mode=="dialogue" and who==g.chat.speaker: turn(hero.position-position,dt)
	elif brain==Mood.CONFRONTO:
		if seen:
			turn(hero.position-position,dt)
			if apart<1.74 and hit_time<=0 and g.mode=="play":
				if windup==0.: gesture=.45
				windup+=dt
				if windup>=.31:
					hit_time=1.65
					windup=0.
					if sees(g): g.damage(18)
			else: windup=0.
		else: windup=0.
		stride(last_seen,3.5,dt,1.3)
	elif brain==Mood.SUSPEITA:
		turn(last_seen-position,dt)
	elif who=="rafael" and g.state.companion=="junto":
		stride(hero.position,clampf(apart*1.45,1.6,6.4),dt,1.43)
		g.rescue_path(self,apart,dt)
	elif not route.is_empty():
		var dest:Array=route[stop]
		if wait>0:
			wait-=dt
			rotation.y=lerp_angle(rotation.y,rest_angle,1.-exp(-dt*3.))
		elif stride(dest[0],1.28,dt) or stuck>2.4:
			wait=dest[1]
			rest_angle=dest[2]
			stop=(stop+1)%route.size()
			stuck=0.
	elif security and position.distance_to(home)>1.:
		stride(home,1.52,dt)
	else:
		rotation.y=lerp_angle(rotation.y,rest_angle,1.-exp(-dt*2.))
	velocity.y-=18*dt
	move_and_slide()
	if apart<27. or walking>0.:
		var ambient_line:bool=g.mode=="play" and g.ui.overhead.has(who) and not talking
		if ambient_line: talking=true
		animate(dt,get_real_velocity().slide(Vector3.UP).length())
		if ambient_line: talking=false

func record() -> Dictionary:
	return {"pos":position,"yaw":rotation.y,"rest":rest_angle,"dead":dead,"brain":brain,"suspicion":suspicion,"grace":grace,"stop":stop,"wait":wait,"last":last_seen,"cool":hit_time}

func restore(d:Dictionary) -> void:
	position=d.pos
	rotation.y=d.yaw
	rest_angle=d.rest
	dead=d.dead
	brain=d.brain
	suspicion=d.suspicion
	grace=d.grace
	stop=d.stop
	wait=d.wait
	last_seen=d.last
	hit_time=d.cool
	down=float(dead)
	animate(.01,0.)
