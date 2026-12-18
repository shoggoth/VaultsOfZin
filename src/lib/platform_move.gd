class_name PlatformMovement extends Node
## Provides platformer style movement for a CharacterBody2D.
##
## Left and right movement with acceleration
## Jumping, coyote time, jump buffer, multi jump
## Compatible with the state machine although it can be used without for simple cases
##
## @tutorial(ClearCode): https://www.youtube.com/watch?v=rwAXeJ9kjZ0
## @tutorial(Michael Games): https://www.youtube.com/watch?v=wd_MRuHvSpA
## @experimental

signal move_state_changed(from: State, to: State)	## Can be used to rebroadcast from the state machine if one is connected.
signal flip(value: bool)							## Flip the sprite assuming the graphics are drawn facing to the right.
signal jump_fall_frame(value: float)				## Use this to step through the paused jump or fall animation.

@export var body: CharacterBody2D
@export_group("Running")
@export var max_speed := 90.0			## Maximum allowed run speed
@export var acceleration := 900.0		## Acceleration rate
@export var air_multiplier := 0.0		## How much movement is allowed while in the air (jumping / falling). Multiplier max_speed.
@export_group("Jumping")
@export var max_jumps := 1				## Number of jumps allowed (TODO: Document zero value)
@export var jump_speed := 320.0			## Jump speed on -Y axis (positive value is up)
@export var jump_x_boost := 0.0			## X speed boost (TODO: For first jump only?)
@export var jump_gravity := 1.0			## Jump gravity multiplied by get_gravity() value
@export var jump_buffer_time := 0.0
@export_range(0.0, 1.0) var jump_height_multiplier := 1.0
@export_group("Falling")
@export var terminal_velocity := 240.0	## Terminal velocity while falling
@export var fall_gravity := 1.0			## Fall gravity multiplied by get_gravity() value
@export var coyote_time := 0.0			## Time jump is still available after falling
@export_group("Dashing")
@export var dash_speed := 90.0			## No-acceleration dash speed

var direction := 0.0
var jump_wanted := false
var jump_held := false
var crouch := false

var jump_count := 0
var jump_buffer := 0.0

func _physics_process(delta: float) -> void:
	jump_buffer = jump_buffer_time if jump_wanted else jump_buffer - delta
	# For combined, velocity dependant jump / fall animations
	if body.velocity.y:
		var frame := remap(body.velocity.y, -jump_speed, 0, 0, 0.5) if body.velocity.y < 0 else remap(body.velocity.y, 0, terminal_velocity, 0.5, 1.0)
		jump_fall_frame.emit(frame)

#region Movement
func move(delta: float, apply_g: bool = false, jumping: bool = false) -> float:
		_accelerate(delta)
		if apply_g: _apply_gravity(delta, jumping)
		body.move_and_slide()
		return direction

func jump(x_boost := 0.0, reset_jump_count := true) -> void:
	jump_count = 1 if reset_jump_count else jump_count + 1
	jump_buffer = 0.0
	if jump_count > max_jumps: return
	body.velocity.y = -jump_speed
	body.velocity.x += x_boost * max_speed * jump_x_boost

func dash(delta: float, dash_direction := Vector2(direction, 0.0)) -> bool:
	# TODO: Consider replacing this with a velocity tween as in https://www.youtube.com/watch?v=rwAXeJ9kjZ0&t=5381s
	var v: = dash_direction * dash_speed * delta
	return body.move_and_collide(v) != null
#endregion

#region State
func _state_changed(from: State, to: State) -> void: move_state_changed.emit(from, to)
#endregion

#region Internal
func _accelerate(delta: float, do_flip: bool = true) -> void:
	var m := air_multiplier if !body.is_on_floor() else 1.0
	var v := move_toward(body.velocity.x, max_speed * direction, m * acceleration * delta)
	if do_flip: _check_flip(v)
	body.velocity.x = v

func _apply_gravity(delta: float, jumping: bool) -> void:
	var g := (jump_gravity if jumping else fall_gravity) * body.get_gravity().y
	body.velocity.y = move_toward(body.velocity.y, terminal_velocity, g * delta)

func _check_flip(new_velocity: float) -> void:
	var ns := int(sign(new_velocity))
	if ns && ns != sign(body.velocity.x): flip.emit(new_velocity < 0)
#endregion
