extends Node

signal cambio(vida)
signal sin_vida

@export var vida = 100
@export var invulnerable = 0.5
@export var reapariciones = 1
@export var espera_reaparecer = 2.0

var reloj = 0.0
var vida_inicial = 0
var punto = Vector3.ZERO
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
	if pj != null and "defendiendo" in pj and pj.defendiendo:
		print("¡Ataque bloqueado!")
		if has_node("/root/Sonidos"):
			Sonidos.play_bloqueo()
		return
	vida = maxi(vida - danio, 0)
	reloj = invulnerable
	cambio.emit(vida)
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
