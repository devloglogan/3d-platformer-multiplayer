extends StaticBody3D

@onready var bottom_detector = $BottomDetector
@onready var mesh = $Mesh
@onready var particles = $Particles

var exploded = false

func _ready():
	bottom_detector.body_entered.connect(_on_bottom_hit)

func _on_bottom_hit(_body: Node3D) -> void:
	explode()

func explode():
	
	if exploded:
		return
		
	exploded = true
	
	Audio.play("res://sounds/break.ogg") # Play sound
	
	particles.restart()
	
	mesh.hide()
	$CollisionShape3D.disabled = true
	bottom_detector.set_deferred("monitoring", false)
	
	# Respawn after 5 seconds
	await get_tree().create_timer(5).timeout
	mesh.show()
	$CollisionShape3D.disabled = false
	bottom_detector.set_deferred("monitoring", true)
	exploded = false
