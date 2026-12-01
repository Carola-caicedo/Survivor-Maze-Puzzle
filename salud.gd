extends Node

signal cambio(vida)
signal sin_vida
signal golpeado(danio)

@export var vida = 100
@export var invulnerable = 0.5
@export var reapariciones = 1
@export var espera_reaparecer = 2.0

var reloj = 0.0
var vida_inicial = 0
var punto = Vector3.ZERO
var tween_flash: Tween = null
@onready var pj = get_parent()

func _ready():
	sin_vida.connect(_al_quedar_sin_vida)
	vida_inicial = vida
	punto = pj.global_position

func _physics_process(delta):
	reloj = maxf(reloj - delta, 0.0)


func recibir_golpe(danio):
	if reloj > 0.001 or vida == 0:
		#print("invulnerable: no cuenta")
		return
	var pos_golpe = pj.global_position if pj != null else Vector3.ZERO
	if pj != null and "defendiendo" in pj and pj.defendiendo:
		print("¡Ataque bloqueado!")
		if has_node("/root/Sonidos"):
			Sonidos.play_bloqueo()
		_destello_modelo(Color(0.35, 0.75, 1.0, 0.55), 0.14)
		_crear_texto_flotante("BLOQUEO", Color(0.4, 0.85, 1.0), pos_golpe)
		_crear_chispas(pos_golpe + Vector3(0, 1.0, 0), Color(0.45, 0.85, 1.0))
		return
	vida = maxi(vida - danio, 0)
	reloj = invulnerable
	cambio.emit(vida)
	golpeado.emit(danio)
	if has_node("/root/Sonidos"):
		Sonidos.play_danio()
	_destello_modelo(Color(1.0, 0.15, 0.12, 0.65), 0.16)
	_crear_texto_flotante("-" + str(danio), Color(1.0, 0.22, 0.22), pos_golpe)
	_crear_chispas(pos_golpe + Vector3(0, 1.0, 0), Color(1.0, 0.2, 0.15))
	var cam = get_viewport().get_camera_3d()
	if cam != null and cam.has_method("sacudir"):
		cam.sacudir(0.18, 0.2)
	#print("vida del jugador: ", vida)
	if vida == 0:
		sin_vida.emit()
		#print("el jugador perdió")
		
func curar(cantidad):
	if vida == 0:
		return
	vida = mini(vida + cantidad, 100)
	cambio.emit(vida)

func actualizar_checkpoint(nuevo_punto: Vector3):
	punto = nuevo_punto
	print("¡Checkpoint guardado en ", nuevo_punto, "!")
	
# Se busca aquí y no en _ready(): la Partida quizá todavía no existía.
func _al_quedar_sin_vida():
	if pj != null and "defendiendo" in pj:
		pj.defendiendo = false
		if pj.accion == "defender":
			pj.accion = ""
		pj.multiplicador = 1.0
	if reapariciones > 0:
		reapariciones -= 1
		vida = vida_inicial
		pj.global_position = punto
		reloj = espera_reaparecer
		cambio.emit(vida)
		if has_node("/root/Sonidos"):
			Sonidos.play_respawn()
		print("reaparece cuadro ", Engine.get_physics_frames())
		return
	var partida = get_tree().get_first_node_in_group("partida")
	if partida != null:
		partida.perder("sin vida")


func _destello_modelo(color: Color, duracion: float) -> void:
	if pj == null:
		return
	var modelo = pj.get_node_or_null("Modelo")
	if modelo == null:
		return
	var mallas = modelo.find_children("*", "MeshInstance3D", true, false)
	if mallas.is_empty():
		return
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	for m in mallas:
		m.material_overlay = mat
	if tween_flash != null and tween_flash.is_valid():
		tween_flash.kill()
	tween_flash = create_tween()
	tween_flash.tween_interval(duracion)
	tween_flash.tween_callback(func():
		for m in mallas:
			if is_instance_valid(m):
				m.material_overlay = null
	)


func _crear_texto_flotante(texto: String, color: Color, origen: Vector3) -> void:
	var escena = get_tree().current_scene
	if escena == null:
		return
	var label = Label3D.new()
	label.text = texto
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 48
	label.modulate = color
	escena.add_child(label)
	label.global_position = origen + Vector3(0, 1.8, 0)

	var tween = label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "global_position:y", label.global_position.y + 0.9, 0.65)
	tween.tween_property(label, "modulate:a", 0.0, 0.65)
	tween.chain().tween_callback(label.queue_free)


func _crear_chispas(origen: Vector3, color: Color) -> void:
	var escena = get_tree().current_scene
	if escena == null:
		return
	var p = CPUParticles3D.new()
	var esfera = SphereMesh.new()
	esfera.radius = 0.045
	esfera.height = 0.09
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	esfera.material = mat
	p.mesh = esfera
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 10
	p.lifetime = 0.28
	p.spread = 180.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 4.5
	p.gravity = Vector3(0, -6.0, 0)
	escena.add_child(p)
	p.global_position = origen
	p.emitting = true
	p.finished.connect(p.queue_free)
