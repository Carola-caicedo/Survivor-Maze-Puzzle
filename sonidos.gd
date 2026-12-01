extends Node

var sfx_curar = preload("res://sonidos/curar.ogg")
var sfx_derrota = preload("res://sonidos/derrota.ogg")
var sfx_llave = preload("res://sonidos/llave.ogg")
var sfx_musica = preload("res://sonidos/musica.ogg")
var sfx_paso = preload("res://sonidos/paso.ogg")
var sfx_respawn = preload("res://sonidos/respawn.ogg")
var sfx_victoria = preload("res://sonidos/victoria.ogg")
var sfx_salto: AudioStream = null
var sfx_espada: AudioStream = null
var sfx_bloqueo: AudioStream = null
var sfx_impacto: AudioStream = null
var sfx_danio: AudioStream = null

var repro_musica: AudioStreamPlayer
var repro_paso: AudioStreamPlayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

	sfx_salto = _cargar_sonido(["res://sonidos/salto.ogg", "res://sonidos/salto.wav"])
	sfx_espada = _cargar_sonido(["res://sonidos/espada.ogg", "res://sonidos/espada.wav"])
	sfx_bloqueo = _cargar_sonido(["res://sonidos/bloqueo.ogg", "res://sonidos/bloqueo.wav"])
	sfx_impacto = _cargar_sonido(["res://sonidos/impacto.ogg", "res://sonidos/impacto.wav"])
	sfx_danio = _cargar_sonido(["res://sonidos/danio.ogg", "res://sonidos/danio.wav"])

	repro_musica = AudioStreamPlayer.new()
	repro_musica.stream = sfx_musica
	repro_musica.volume_db = -8.0
	add_child(repro_musica)

	repro_paso = AudioStreamPlayer.new()
	repro_paso.stream = sfx_paso
	repro_paso.volume_db = -6.0
	add_child(repro_paso)

	play_musica()

func play_musica():
	if repro_musica != null and not repro_musica.playing:
		repro_musica.play()

func stop_musica():
	if repro_musica != null and repro_musica.playing:
		repro_musica.stop()

func play_paso():
	if repro_paso != null and not repro_paso.playing:
		repro_paso.play()

func play_curar():
	_reproducir(sfx_curar)

func play_llave():
	_reproducir(sfx_llave)

func play_respawn():
	_reproducir(sfx_respawn)

func play_victoria():
	_reproducir(sfx_victoria)

func play_derrota():
	_reproducir(sfx_derrota)

func play_salto():
	if sfx_salto == null:
		sfx_salto = _cargar_sonido(["res://sonidos/salto.ogg", "res://sonidos/salto.wav"])
	_reproducir(sfx_salto)

func play_espada():
	if sfx_espada == null:
		sfx_espada = _cargar_sonido(["res://sonidos/espada.ogg", "res://sonidos/espada.wav"])
	_reproducir(sfx_espada)

func play_bloqueo():
	if sfx_bloqueo == null:
		sfx_bloqueo = _cargar_sonido(["res://sonidos/bloqueo.ogg", "res://sonidos/bloqueo.wav"])
	_reproducir(sfx_bloqueo)

func play_impacto():
	if sfx_impacto == null:
		sfx_impacto = _cargar_sonido(["res://sonidos/impacto.ogg", "res://sonidos/impacto.wav"])
	_reproducir(sfx_impacto)

func play_danio():
	if sfx_danio == null:
		sfx_danio = _cargar_sonido(["res://sonidos/danio.ogg", "res://sonidos/danio.wav"])
	_reproducir(sfx_danio)

func _cargar_sonido(rutas: Array) -> AudioStream:
	for ruta in rutas:
		if ResourceLoader.exists(ruta):
			return load(ruta)
	return null

func _reproducir(stream: AudioStream):
	if stream == null:
		return
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)
