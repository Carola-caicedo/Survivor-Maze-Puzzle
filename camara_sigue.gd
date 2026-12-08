extends Camera3D

@export var objetivo: Node3D
@export var distancia = Vector3(0, 12, 4)
@export var suavizado = 3.0

@export var limite_min = Vector2(-24.5, -17.0)   # x y z mínimas del nivel
@export var limite_max = Vector2(24.5, 17.0)     # x y z máximas del nivel

var sacudida_tiempo = 0.0
var sacudida_duracion = 0.2
var sacudida_fuerza = 0.0


func _ready():
	top_level = true
	# Se orienta UNA vez, mirando al objetivo.
	look_at_from_position(objetivo.global_position + distancia, objetivo.global_position)


func sacudir(intensidad: float = 0.18, duracion: float = 0.2) -> void:
	sacudida_fuerza = maxf(sacudida_fuerza, intensidad)
	sacudida_duracion = maxf(duracion, 0.05)
	sacudida_tiempo = sacudida_duracion


func _physics_process(delta):
	
	var foco = objetivo.global_position
	foco.x = clamp(foco.x, limite_min.x, limite_max.x)
	foco.z = clamp(foco.z, limite_min.y, limite_max.y)

	var destino = foco + distancia
	global_position = global_position.lerp(destino, suavizado * delta)

	if sacudida_tiempo > 0.0:
		sacudida_tiempo = maxf(sacudida_tiempo - delta, 0.0)
		var factor = sacudida_tiempo / sacudida_duracion
		var amp = sacudida_fuerza * factor
		global_position += Vector3(randf_range(-amp, amp), randf_range(-amp * 0.5, amp * 0.5), randf_range(-amp, amp))
		if sacudida_tiempo <= 0.0:
			sacudida_fuerza = 0.0

	# Medida (bórrenla al terminar):
	if Engine.get_physics_frames() % 30 == 0:
		print("cámara ", global_position.snappedf(0.01))
