class_name Effects

const RING := preload("res://shaders/ring.gdshader")


static func ring(world: Node, at: Vector3, color: Color, radius: float, rays := 0.0) -> void:
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.0
	var material := ShaderMaterial.new()
	material.shader = RING
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("size", radius * 2.0)
	material.set_shader_parameter("rays", rays)
	material.set_shader_parameter("progress", 0.0)
	plane.material = material
	mesh.mesh = plane
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(mesh)
	mesh.global_position = at + Vector3(0, 0.12, 0)
	var tween := mesh.create_tween()
	tween.tween_property(material, "shader_parameter/progress", 1.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(mesh.queue_free)
	flash(world, at, color, radius * 1.6)


static func flash(world: Node, at: Vector3, color: Color, reach: float) -> void:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 3.0
	light.omni_range = reach
	world.add_child(light)
	light.global_position = at + Vector3(0, 0.8, 0.3)
	var tween := light.create_tween()
	tween.tween_property(light, "light_energy", 0.0, 0.35)
	tween.tween_callback(light.queue_free)


static func burst(world: Node, at: Vector3, color: Color, amount := 14, speed := 2.6, gravity := -6.0) -> void:
	var p := CPUParticles3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2.ONE * 0.085
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_color = color
	mesh.material = material
	p.mesh = mesh
	p.amount = amount
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.5
	p.direction = Vector3.UP
	p.spread = 80.0
	p.gravity = Vector3(0, gravity, 0)
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	p.position = world.global_transform.affine_inverse() * at if world is Node3D else at
	world.add_child(p)
	p.restart()
	p.finished.connect(p.queue_free)
