extends Node3D

@export var color_luz: Color = Color(1.0, 0.75, 0.38)
@export var energia: float = 1.6
@export var rango: float = 7.0
@export var parpadeo: bool = true

@onready var luz: OmniLight3D = $Luz

var tiempo: float = 0.0

func _ready() -> void:
	if luz:
		luz.light_color = color_luz
		luz.light_energy = energia
		luz.omni_range = rango
	tiempo = randf_range(0.0, 6.28)

func _process(delta: float) -> void:
	if not parpadeo or luz == null:
		return
	tiempo += delta * 5.0
	luz.light_energy = energia + sin(tiempo) * 0.12 + sin(tiempo * 2.3) * 0.07
