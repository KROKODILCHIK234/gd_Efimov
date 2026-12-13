extends Node2D

signal activated

@export var destination: String = ""
@export var completes_level: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hint: Label = $Hint

var entered = false
var timer: SceneTreeTimer = null
var activated_once: bool = false

func _ready() -> void:
	if completes_level:
		hint.text = "E — завершить"


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		entered = true
		hint.show()

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		if timer: pass
		entered = false
		hint.hide()
		sprite.play("idle")
		
func _teleport():
	if entered and not activated_once:
		activated_once = true
		activated.emit()
		if not completes_level and destination:
			GameWorld._load_level(destination)
	timer = null

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("action") and entered and timer == null and not activated_once:
		sprite.play("open")
		if destination or completes_level:
			timer = get_tree().create_timer(1.5)
			timer.timeout.connect(_teleport)
