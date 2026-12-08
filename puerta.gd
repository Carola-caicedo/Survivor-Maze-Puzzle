extends Node3D

@export var es_entrada: bool = false
@export var enemigo: Node3D = null
@export var enemigos: Array[NodePath] = []

@onready var malla: MeshInstance3D = $MeshInstance3D
@onready var colision: CollisionShape3D = $StaticBody3D/CollisionShape3D
@onready var sensor: Area3D = $Sensor
@onready var efectos: ControlEfectos = $MeshInstance3D/ControlEfectos

var lista_enemigos: Array[Node3D] = []
var tiene_enemigos: bool = false
var pos_enemigo: Vector3 = Vector3.ZERO
var distancia_al_enemigo: float = 0.0
var sellada: bool = false
var ya_abierta: bool = false
var salud_conectada: bool = false

func _ready() -> void:
	lista_enemigos.clear()
	if enemigo != null:
		lista_enemigos.append(enemigo)
	for ruta in enemigos:
		var nodo = get_node_or_null(ruta) as Node3D
		if nodo != null and not lista_enemigos.has(nodo):
			lista_enemigos.append(nodo)

	tiene_enemigos = not lista_enemigos.is_empty()
	if tiene_enemigos:
		var suma = Vector3.ZERO
		for e in lista_enemigos:
			suma += e.global_position
		pos_enemigo = suma / float(lista_enemigos.size())
		distancia_al_enemigo = global_position.distance_to(pos_enemigo)

	sensor.body_exited.connect(_on_sensor_body_exited)
	_conectar_salud()

	if es_entrada:
		# La puerta de entrada empieza abierta para que el jugador pueda entrar al cuarto
		malla.visible = false
		colision.set_deferred("disabled", true)
	else:
		# La puerta de salida empieza cerrada bloqueando el paso
		malla.visible = true
		colision.set_deferred("disabled", false)

func _hay_enemigos_vivos() -> bool:
	for e in lista_enemigos:
		if is_instance_valid(e):
			return true
	return false

func _process(_delta: float) -> void:
	if not salud_conectada:
		_conectar_salud()
	# Se abre solo cuando TODOS los enemigos asignados a la sala son derrotados
	if tiene_enemigos and not ya_abierta and not _hay_enemigos_vivos():
		abrir_puerta()

func _on_sensor_body_exited(cuerpo: Node3D) -> void:
	if not cuerpo.is_in_group("jugador") or sellada or ya_abierta or not _hay_enemigos_vivos():
		return

	# Si es puerta de entrada, verificamos si el jugador cruzó hacia adentro del cuarto
	if es_entrada:
		var d_jugador = cuerpo.global_position.distance_to(pos_enemigo)
		if d_jugador < distancia_al_enemigo:
			sellar_puerta()

func sellar_puerta() -> void:
	sellada = true
	malla.visible = true
	colision.set_deferred("disabled", false)
	if efectos != null:
		efectos.golpe()
	print(name, ": cuarto sellado tras entrar el jugador")

func abrir_puerta() -> void:
	ya_abierta = true
	colision.set_deferred("disabled", true)
	if efectos != null:
		efectos.disolver()
	print(name, ": puerta desbloqueada tras derrotar a todos los enemigos de la sala")

func _conectar_salud() -> void:
	if salud_conectada:
		return
	var pj = get_tree().get_first_node_in_group("jugador")
	if pj != null and pj.has_node("Salud"):
		pj.get_node("Salud").sin_vida.connect(_al_morir_jugador)
		salud_conectada = true

func _al_morir_jugador() -> void:
	if not _hay_enemigos_vivos():
		return
	if es_entrada and sellada:
		sellada = false
		malla.visible = false
		colision.set_deferred("disabled", true)
		if efectos != null:
			efectos.disolviendo = false
			efectos.avance = 0.0
			efectos.mat.set_shader_parameter("avance", 0.0)
		print(name, ": puerta reabierta tras revivir el jugador")
