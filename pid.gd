extends Node
class_name PID

@export var kp: float
@export var ki: float
@export var kd: float
var previous_output: float = 0
var previous_error: float = 0
var i: float = 0

func _init(kp: float, ki: float, kd: float):
	self.kp = kp
	self.ki = ki
	self.kd = kd

func update(measured_value: float, desired_value: float, delta: float) -> float:
	var p = 0
	var d = 0
	var error = desired_value - measured_value
	p = error
	i = i + error * delta
	d = (error - previous_error) / delta
	previous_error = error
	return kp * p + ki * i + kd * d
