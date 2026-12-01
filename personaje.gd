extends CharacterBody3D

enum Estado { QUIETO, CAMINAR, CORRER, AIRE }
const RUIDO = [0.0, 2.0, 6.0, 0.0]   # metros, en el orden del enum

@export var camara: Camera3D
@export var speed_caminar = 3.0
@export var speed_correr = 6.0
@export var tiempo_arranque = 0.25
@export var fuerza_salto = 5.0
@onready var anim = $Modelo/AnimationPlayer

# Enchufes: otros scripts (las acciones del juego) cambian estas tres variables.
var multiplicador = 1.0     # 1 = rapidez normal, 0.5 = la mitad, 0 = quieto
var empuje = Vector3.ZERO   # velocidad extra en m/s (dash, retroceso)
var accion = ""             # animación de la acción; "" = ninguna
var avance = Vector3.ZERO   # la parte de la velocidad que dan las teclas
var defendiendo = false     # true al cubrirse con clic derecho

var estado = Estado.QUIETO
var ruido = 0.0
var reloj_paso = 0.0


func _ready():
	if camara == null:
		camara = get_viewport().get_camera_3d()


func _physics_process(delta):
	velocity += get_gravity() * delta

	if Input.is_action_just_pressed("saltar") and is_on_floor():
		velocity.y = fuerza_salto
		if has_node("/root/Sonidos"):
			Sonidos.play_salto()

	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var entrada = Vector3(input_dir.x, 0.0, input_dir.y)

	var giro_cam = camara.global_rotation.y
	var direction = entrada.rotated(Vector3.UP, giro_cam).normalized()

	var corre = Input.is_action_pressed("correr")
	var speed = speed_correr if corre else speed_caminar

	# Mecánica de defensa (cubrirse con clic derecho)
	var quiere_defender = Input.is_action_pressed("defender") or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if quiere_defender and is_on_floor() and (accion == "" or accion == "defender"):
		if not defendiendo:
			defendiendo = true
			print("inicia defensa")
		multiplicador = 0.4
		accion = "defender"
	else:
		if defendiendo:
			defendiendo = false
			if accion == "defender":
				accion = ""
			multiplicador = 1.0
			print("termina defensa")

	var objetivo = direction * speed * multiplicador
	var paso = speed / tiempo_arranque * delta
	avance = avance.move_toward(objetivo, paso)

	velocity.x = avance.x + empuje.x
	velocity.z = avance.z + empuje.z

	if direction.length() > 0:
		basis = Basis.looking_at(direction)

	move_and_slide()

	var antes = estado
	estado = elegir_estado()
	ruido = RUIDO[estado]
	if estado != antes:
		print("estado ", Estado.keys()[estado], " · ruido ", ruido, " m")
	animar()

	if is_on_floor() and (estado == Estado.CAMINAR or estado == Estado.CORRER):
		reloj_paso -= delta
		if reloj_paso <= 0.0:
			if has_node("/root/Sonidos"):
				Sonidos.play_paso()
			reloj_paso = 0.28 if estado == Estado.CORRER else 0.45
	else:
		reloj_paso = 0.0

	_prueba()


func elegir_estado():
	if not is_on_floor():
		return Estado.AIRE
	var rapidez = Vector2(velocity.x, velocity.z).length()
	if rapidez < 0.1:
		return Estado.QUIETO
	if rapidez > speed_caminar + 0.1:
		return Estado.CORRER
	return Estado.CAMINAR


func animar():
	if accion != "":
		if accion == "defender":
			var rapidez = Vector2(velocity.x, velocity.z).length()
			if rapidez > 0.1:
				reproducir_anim("walk")
			else:
				reproducir_anim("Punch")
			return
		reproducir_anim(accion)
		return
	match estado:
		Estado.QUIETO:
			reproducir_anim("idle")
		Estado.CAMINAR:
			reproducir_anim("walk")
		Estado.CORRER:
			reproducir_anim("sprint")
		Estado.AIRE:
			reproducir_anim("jump")


func reproducir_anim(nombre: String) -> void:
	if anim == null:
		return
	if anim.has_animation(nombre):
		anim.play(nombre)
		return
	var mapeo = {
		"idle": ["Idle", "idle"],
		"walk": ["Walk", "walk"],
		"sprint": ["Run", "sprint", "run"],
		"correr": ["Run", "sprint", "run"],
		"jump": ["Jump", "jump", "fall", "Fall"],
		"fall": ["Jump", "fall", "jump", "Fall"],
		"attack-melee-right": ["SwordSlash", "Punch", "attack-melee-right"],
		"espada": ["SwordSlash", "Punch", "attack-melee-right"],
		"defender": ["Punch", "Idle"],
		"interact-right": ["PickUp", "interact-right", "Idle"]
	}
	var candidatos = mapeo.get(nombre.to_lower(), [nombre.capitalize(), nombre.to_lower()])
	for c in candidatos:
		if anim.has_animation(c):
			anim.play(c)
			return


# ---------------------------------------------------------------------------
# PRUEBAS AUTOMÁTICAS. No hace falta entender esta parte: en el Inspector del
# Personaje elijan "Prueba" (y, si la prueba usa una acción, escriban su nombre
# en "Accion Prueba"). Con F5 el personaje se mueve solo y escribe los números
# en el panel Output. La última línea de _physics_process() es _prueba().
# ---------------------------------------------------------------------------
@export_enum("Ninguna", "Avanzar 60 cuadros", "Avanzar 60 y soltar", "Avanzar y la acción desde el cuadro 30", "Mantener la acción 2 s") var prueba = 0
@export var accion_prueba = ""
var _cuadro = 0
var _termino = false
var _y_max = 0.0
var _cuadro_max = 0


func _prueba():
	if prueba == 0 or _termino:
		return
	_cuadro += 1
	var avanzar = "move_up"
	if _cuadro == 1:
		if prueba <= 3:
			_apretar(avanzar)
		if prueba == 4:
			_apretar(accion_prueba)
		return
	var n = _cuadro - 1
	if prueba == 3 and n == 30:
		_apretar(accion_prueba)
	if prueba == 2 and n == 60:
		Input.action_release(avanzar)
	var marcas = []
	if prueba == 1:
		marcas = [1, 2, 3, 5, 10, 15, 20, 30, 60]
	elif prueba == 2:
		marcas = [59, 60, 61, 62, 63, 65, 70, 80, 90]
	elif prueba == 3:
		marcas = [29, 30, 31, 32, 33, 35, 40, 45, 50, 60, 75, 90]
	else:
		marcas = [1, 15, 30, 45, 60, 75, 90, 105, 120, 135, 150]
	if n in marcas:
		print("[prueba] cuadro ", n, ": ", _resumen())
	_cambios(n)
	if global_position.y > _y_max + 0.0001:
		_y_max = global_position.y
		_cuadro_max = n
	if n == marcas[-1]:
		Input.action_release(avanzar)
		_soltar(accion_prueba)
		_termino = true
		if _y_max > 0.01:
			print("[prueba] altura máxima ", snappedf(_y_max, 0.01), " en el cuadro ", _cuadro_max)


func _resumen():
	var t = "posición " + str(global_position.snappedf(0.01))
	t += " · rapidez " + str(snappedf(Vector2(velocity.x, velocity.z).length(), 0.01))
	t += " · y " + str(snappedf(global_position.y, 0.01))
	t += " · animación " + str(anim.current_animation)
	for nodo in _con_estado():
		t += " · " + str(nodo.name) + ".estado " + _nombre(nodo)
	return t


# Escribe el cuadro exacto en el que cambia cualquier variable "estado".
var _antes = {}


func _cambios(n):
	for nodo in _con_estado():
		var e = _nombre(nodo)
		if _antes.has(nodo) and _antes[nodo] != e:
			print("[prueba] cuadro ", n, ": ", nodo.name, ".estado cambia a ", e)
		_antes[nodo] = e


func _con_estado():
	var lista = []
	for nodo in [self] + get_children() + get_tree().get_nodes_in_group("probar"):
		if nodo.get_script() != null and "estado" in nodo:
			lista.append(nodo)
	return lista


func _nombre(nodo):
	var nombres = nodo.get_script().get_script_constant_map().get("Estado", {})
	for k in nombres:
		if nombres[k] == nodo.estado:
			return k
	return str(nodo.estado)


func _apretar(a):
	if a == "":
		print("[prueba] escriban el nombre de la acción en 'Accion Prueba'")
	elif not InputMap.has_action(a):
		print("[prueba] falta la acción '", a, "' en el Input Map")
	else:
		Input.action_press(a)


func _soltar(a):
	if a != "" and InputMap.has_action(a):
		Input.action_release(a)
