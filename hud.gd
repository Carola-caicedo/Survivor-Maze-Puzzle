extends CanvasLayer

const TEX_CORAZON: Texture2D = preload("res://iconos/corazon.svg")
const TEX_LLAVE: Texture2D = preload("res://iconos/llave.svg")
const TEX_FRUTA: Texture2D = preload("res://iconos/fruta.svg")
const TEX_PUERTA_CERRADA: Texture2D = preload("res://iconos/puerta_cerrada.svg")
const TEX_PUERTA_ABIERTA: Texture2D = preload("res://iconos/puerta_abierta.svg")

@onready var texto = $Texto
@onready var barra_vida: ProgressBar = $Margen/Arriba/PanelEstado/Izquierda/FilaVida/BarraVida
@onready var label_vida: Label = $Margen/Arriba/PanelEstado/Izquierda/FilaVida/BarraVida/Vida
@onready var icono_escudo: TextureRect = $Margen/Arriba/PanelEstado/Izquierda/FilaVida/IconoEscudo
@onready var contenedor_vidas: HBoxContainer = $Margen/Arriba/PanelEstado/Izquierda/FilaVidas/ContenedorVidas
@onready var label_tiempo: Label = $Margen/Arriba/Centro/PanelTiempo/FilaTiempo/Tiempo
@onready var panel_enemigo: PanelContainer = $Margen/Arriba/Centro/PanelEnemigo
@onready var label_enemigo: Label = $Margen/Arriba/Centro/PanelEnemigo/FilaEnemigo/ColEnemigo/Enemigo
@onready var barra_enemigo: ProgressBar = $Margen/Arriba/Centro/PanelEnemigo/FilaEnemigo/ColEnemigo/BarraEnemigo
@onready var contenedor_llaves: HBoxContainer = $Margen/Arriba/Derecha/PanelObjetivos/ColObjetivos/FilaLlaves/ContenedorLlaves
@onready var icono_salida: TextureRect = $Margen/Arriba/Derecha/PanelObjetivos/ColObjetivos/FilaLlaves/IconoSalida
@onready var contenedor_frutas: HBoxContainer = $Margen/Arriba/Derecha/PanelObjetivos/ColObjetivos/FilaFrutas/ContenedorFrutas
@onready var label_intentos: Label = $Margen/Arriba/Derecha/PanelObjetivos/ColObjetivos/FilaFrutas/FilaIntentos/Intentos
@onready var panel_interaccion: PanelContainer = $Margen/Abajo/PanelInteraccion
@onready var barra_interaccion: ProgressBar = $Margen/Abajo/PanelInteraccion/FilaInteraccion/BarraInteraccion
@onready var label_interaccion: Label = $Margen/Abajo/PanelInteraccion/FilaInteraccion/Interaccion
@onready var centro_mensaje: PanelContainer = $Margen/CentroMensaje
@onready var label_titulo: Label = $Margen/CentroMensaje/ColMensaje/Titulo
@onready var label_detalle: Label = $Margen/CentroMensaje/ColMensaje/Detalle
@onready var label_subdetalle: Label = $Margen/CentroMensaje/ColMensaje/Subdetalle
@onready var camara_minimapa: Camera3D = find_child("CamaraMinimapa", true, false) as Camera3D

var jugador: CharacterBody3D = null
var salud: Node = null
var interactuar: Node = null
var partida: Node = null

var vida_max = 100
var total_vidas = 2
var total_llaves = 3
var total_frutas = 3

var iconos_vidas: Array[TextureRect] = []
var iconos_llaves: Array[TextureRect] = []
var iconos_frutas: Array[TextureRect] = []

var estilo_vida_lleno: StyleBoxFlat = null
var flash_danio: ColorRect = null
var tween_flash: Tween = null
var tween_vida: Tween = null

func _ready():
	flash_danio = ColorRect.new()
	flash_danio.color = Color(0.85, 0.05, 0.05, 0.0)
	flash_danio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_danio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(flash_danio)
	move_child(flash_danio, 0)

	var estilo_base = barra_vida.get_theme_stylebox("fill")
	if estilo_base is StyleBoxFlat:
		estilo_vida_lleno = estilo_base.duplicate()
		barra_vida.add_theme_stylebox_override("fill", estilo_vida_lleno)

	jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody3D
	if jugador != null:
		if jugador.has_node("Salud"):
			salud = jugador.get_node("Salud")
			vida_max = salud.vida_inicial if ("vida_inicial" in salud and salud.vida_inicial > 0) else salud.vida
			total_vidas = (salud.reapariciones + 1) if "reapariciones" in salud else 1
			barra_vida.max_value = vida_max
			_crear_iconos(contenedor_vidas, iconos_vidas, TEX_CORAZON, total_vidas, Vector2(18, 18))
			salud.cambio.connect(mostrar)
			if salud.has_signal("golpeado"):
				salud.golpeado.connect(_mostrar_flash_danio)
			mostrar(salud.vida)
		if jugador.has_node("Interactuar"):
			interactuar = jugador.get_node("Interactuar")

	partida = get_tree().get_first_node_in_group("partida")
	if partida != null and partida.has_signal("fin_partida"):
		partida.fin_partida.connect(_al_terminar_partida)

	var objs = get_tree().get_nodes_in_group("objetivos")
	if objs.size() > 0:
		total_llaves = objs.size()
	_crear_iconos(contenedor_llaves, iconos_llaves, TEX_LLAVE, total_llaves, Vector2(24, 24))

	var frutas = get_tree().get_nodes_in_group("interactivos")
	if frutas.size() > 0:
		total_frutas = frutas.size()
	_crear_iconos(contenedor_frutas, iconos_frutas, TEX_FRUTA, total_frutas, Vector2(20, 20))

	var clase_partida = load("res://partida.gd")
	if clase_partida != null and "intentos" in clase_partida:
		label_intentos.text = "#" + str(clase_partida.intentos)

func _crear_iconos(contenedor: HBoxContainer, lista: Array[TextureRect], textura: Texture2D, cantidad: int, tamano: Vector2):
	for hijo in contenedor.get_children():
		hijo.queue_free()
	lista.clear()
	for i in cantidad:
		var icono = TextureRect.new()
		icono.texture = textura
		icono.custom_minimum_size = tamano
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
		contenedor.add_child(icono)
		lista.append(icono)

func _process(_delta):
	actualizar_tiempo()
	actualizar_objetivos()
	actualizar_frutas()
	actualizar_defensa()
	actualizar_enemigo()
	actualizar_interaccion()
	actualizar_minimapa()
	verificar_fin_partida()

func actualizar_minimapa():
	if jugador == null:
		jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody3D
	if camara_minimapa != null and jugador != null and is_instance_valid(jugador):
		camara_minimapa.global_position.x = jugador.global_position.x
		camara_minimapa.global_position.z = jugador.global_position.z
		camara_minimapa.global_position.y = 30.0

func mostrar(vida):
	texto.text = "Vida: " + str(vida)
	label_vida.text = str(vida) + " / " + str(vida_max)

	if tween_vida != null and tween_vida.is_valid():
		tween_vida.kill()
	tween_vida = create_tween()
	tween_vida.tween_property(barra_vida, "value", float(vida), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if estilo_vida_lleno != null:
		var ratio = float(vida) / maxf(float(vida_max), 1.0)
		if ratio > 0.6:
			estilo_vida_lleno.bg_color = Color(0.22, 0.78, 0.36, 1.0)
		elif ratio > 0.3:
			estilo_vida_lleno.bg_color = Color(0.92, 0.64, 0.15, 1.0)
		else:
			estilo_vida_lleno.bg_color = Color(0.88, 0.18, 0.2, 1.0)

	if salud != null and "reapariciones" in salud:
		var vidas_actuales = 0 if (vida <= 0 and salud.reapariciones <= 0) else (salud.reapariciones + 1)
		for i in iconos_vidas.size():
			iconos_vidas[i].modulate = Color(1, 1, 1, 1) if i < vidas_actuales else Color(0.35, 0.35, 0.4, 0.25)

func actualizar_defensa():
	if jugador != null and is_instance_valid(jugador) and "defendiendo" in jugador and jugador.defendiendo:
		icono_escudo.modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		icono_escudo.modulate = Color(0.55, 0.65, 0.75, 0.28)

func _mostrar_flash_danio(_danio):
	if flash_danio == null:
		return
	if tween_flash != null and tween_flash.is_valid():
		tween_flash.kill()
	flash_danio.color.a = 0.35
	tween_flash = create_tween()
	tween_flash.tween_property(flash_danio, "color:a", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func actualizar_tiempo():
	if partida == null:
		partida = get_tree().get_first_node_in_group("partida")
	if partida != null and "tiempo" in partida:
		var t = maxf(partida.tiempo, 0.0)
		var min = int(t) / 60
		var sec = int(t) % 60
		label_tiempo.text = "%02d:%02d" % [min, sec]
		if t <= 60.0:
			label_tiempo.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3, 1.0))
		else:
			label_tiempo.add_theme_color_override("font_color", Color(0.98, 0.94, 0.82, 1.0))

func actualizar_objetivos():
	var restantes = get_tree().get_nodes_in_group("objetivos").size()
	var recogidas = clampi(total_llaves - restantes, 0, total_llaves)
	for i in iconos_llaves.size():
		iconos_llaves[i].modulate = Color(1, 1, 1, 1) if i < recogidas else Color(0.35, 0.35, 0.4, 0.28)
	icono_salida.texture = TEX_PUERTA_ABIERTA if restantes == 0 else TEX_PUERTA_CERRADA

func actualizar_frutas():
	var restantes = get_tree().get_nodes_in_group("interactivos").size()
	for i in iconos_frutas.size():
		iconos_frutas[i].modulate = Color(1, 1, 1, 1) if i < restantes else Color(0.35, 0.35, 0.4, 0.25)

func actualizar_enemigo():
	var enemigo_cerca: Node3D = null
	var menor_dist = 14.0

	for ene in get_tree().get_nodes_in_group("enemigos"):
		if not is_instance_valid(ene):
			continue
		var dist = 999.0
		if jugador != null and is_instance_valid(jugador):
			dist = jugador.global_position.distance_to(ene.global_position)
		var alerta = ("estado" in ene) and (ene.estado != 0 and ene.estado != 1)
		if (dist <= menor_dist or alerta) and dist < 16.0:
			if enemigo_cerca == null or dist < menor_dist:
				enemigo_cerca = ene
				menor_dist = dist

	if enemigo_cerca != null and "vida" in enemigo_cerca and enemigo_cerca.vida > 0.0:
		panel_enemigo.visible = true
		label_enemigo.text = str(enemigo_cerca.name)
		barra_enemigo.max_value = maxf(barra_enemigo.max_value, float(enemigo_cerca.vida))
		barra_enemigo.value = float(enemigo_cerca.vida)
	else:
		panel_enemigo.visible = false

func actualizar_interaccion():
	if interactuar == null:
		panel_interaccion.visible = false
		return
	var progreso = interactuar.progreso if "progreso" in interactuar else 0.0
	if progreso > 0.01:
		panel_interaccion.visible = true
		barra_interaccion.visible = true
		barra_interaccion.value = clampf(progreso, 0.0, 1.0) * 100.0
		label_interaccion.text = str(int(barra_interaccion.value)) + "%"
	elif interactuar.has_method("mas_cercano") and interactuar.mas_cercano() != null:
		panel_interaccion.visible = true
		barra_interaccion.visible = false
		label_interaccion.text = "[E]"
	else:
		panel_interaccion.visible = false

func verificar_fin_partida():
	if partida != null and "estado" in partida and partida.estado != 0 and not centro_mensaje.visible:
		var motivo = partida.motivo_fin if "motivo_fin" in partida else ""
		_al_terminar_partida(partida.estado == 1, motivo)

func _al_terminar_partida(gano: bool, motivo: String):
	centro_mensaje.visible = true
	var estilo = centro_mensaje.get_theme_stylebox("panel")
	if estilo is StyleBoxFlat:
		var copia = estilo.duplicate()
		copia.border_color = Color(0.85, 0.72, 0.32, 0.95) if gano else Color(0.85, 0.22, 0.22, 0.95)
		centro_mensaje.add_theme_stylebox_override("panel", copia)
	if gano:
		label_titulo.text = "VICTORIA"
		label_titulo.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35, 1.0))
		var t = maxf(partida.tiempo_limite - partida.tiempo, 0.0) if partida != null else 0.0
		var min = int(t) / 60
		var sec = int(t) % 60
		label_detalle.text = "Completado en %02d:%02d" % [min, sec]
	else:
		label_titulo.text = "DERROTA"
		label_titulo.add_theme_color_override("font_color", Color(0.95, 0.28, 0.25, 1.0))
		if motivo == "sin vida":
			label_detalle.text = "Te quedaste sin vidas"
		elif motivo == "se acabó el tiempo":
			label_detalle.text = "Se acabó el tiempo"
		else:
			label_detalle.text = "Fin de la partida"
	label_subdetalle.text = "Reiniciando..."
