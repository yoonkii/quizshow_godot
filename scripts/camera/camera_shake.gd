extends Node
class_name CameraShake
## Trauma-based camera shake using FastNoiseLite.

var trauma: float = 0.0
var trauma_decay: float = 1.5
var max_offset := Vector3(0.5, 0.5, 0.0)
var max_roll: float = 0.05

var _noise: FastNoiseLite
var _time: float = 0.0


func _ready() -> void:
	_noise = FastNoiseLite.new()
	_noise.seed = randi()
	_noise.frequency = 4.0
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX


func add_trauma(amount: float) -> void:
	trauma = minf(trauma + amount, 1.0)


func get_shake_offset(delta: float) -> Vector3:
	if trauma <= 0.001:
		trauma = 0.0
		return Vector3.ZERO

	_time += delta
	var shake_intensity: float = trauma * trauma  # Quadratic falloff

	var offset := Vector3(
		max_offset.x * shake_intensity * _noise.get_noise_2d(1.0, _time * 100.0),
		max_offset.y * shake_intensity * _noise.get_noise_2d(100.0, _time * 100.0),
		0.0
	)

	trauma = maxf(trauma - trauma_decay * delta, 0.0)
	return offset
