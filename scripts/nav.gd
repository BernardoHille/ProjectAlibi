extends NavigationRegion3D
## Recast reads the same structural boxes as the player controller.
func generate(level:Node3D) -> void:
	var nav:=NavigationMesh.new()
	nav.cell_size=.15
	nav.cell_height=.1
	nav.agent_radius=.45
	nav.agent_height=1.8
	nav.agent_max_climb=.2
	nav.agent_max_slope=37.
	nav.geometry_parsed_geometry_type=NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav.geometry_collision_mask=1
	nav.filter_baking_aabb=AABB(Vector3(-26,-5,-20),Vector3(52,14,53))
	nav.region_min_size=2.
	nav.edge_max_error=.85
	var src:=NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nav,src,level)
	NavigationServer3D.bake_from_source_geometry_data(nav,src)
	NavigationServer3D.map_set_cell_size(get_navigation_map(),nav.cell_size)
	NavigationServer3D.map_set_cell_height(get_navigation_map(),nav.cell_height)
	navigation_mesh=nav
	if OS.is_debug_build(): print("Casa / malha de navegação: ",nav.get_polygon_count()," polígonos")
