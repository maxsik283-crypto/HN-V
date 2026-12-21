extends CharacterBody3D

@export var walk_speed := 4.0
@export var run_speed := 6.0
@export var gravity := 18.0
@export var touch_sensitivity := 0.004
@export var mouse_sensitivity := 0.0025

@onready var head: Node3D = $Head
@onready var ui: Control = $CanvasLayer/TouchUI

var move_axis := Vector2.ZERO
var stick_id := -1
var look_id := -1
var stick_origin := Vector2.ZERO
var look_last := Vector2.ZERO
var running := false
var stick_radius := 78.0

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    ui.draw.connect(_draw_controls)
    ui.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_view(event.relative * mouse_sensitivity)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventScreenTouch:
        if event.pressed:
            var width := get_viewport().get_visible_rect().size.x
            if event.position.x < width * 0.45 and stick_id == -1:
                stick_id = event.index
                stick_origin = event.position
            elif look_id == -1:
                look_id = event.index
                look_last = event.position
            ui.queue_redraw()
        else:
            if event.index == stick_id:
                stick_id = -1
                move_axis = Vector2.ZERO
            if event.index == look_id:
                look_id = -1
            ui.queue_redraw()
    elif event is InputEventScreenDrag:
        if event.index == stick_id:
            move_axis = ((event.position - stick_origin) / stick_radius).limit_length(1.0)
            ui.queue_redraw()
        elif event.index == look_id:
            _rotate_view(event.relative * touch_sensitivity)

func _physics_process(delta: float) -> void:
    var keys := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    var axis := move_axis if move_axis.length() > 0.05 else keys
    axis = axis.limit_length(1.0)
    var dir := (transform.basis * Vector3(axis.x, 0, axis.y)).normalized()
    var speed := run_speed if running else walk_speed
    velocity.x = dir.x * speed
    velocity.z = dir.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.15
    move_and_slide()

func _rotate_view(amount: Vector2) -> void:
    rotate_y(-amount.x)
    head.rotate_x(-amount.y)
    head.rotation.x = clamp(head.rotation.x, deg_to_rad(-82), deg_to_rad(82))

func _draw_controls() -> void:
    var size := ui.get_viewport_rect().size
    var center := stick_origin if stick_id != -1 else Vector2(105, size.y - 120)
    ui.draw_circle(center, stick_radius, Color(0.75, 0.82, 0.85, 0.15))
    ui.draw_circle(center + move_axis * stick_radius, 28, Color(0.85, 0.9, 0.92, 0.35))
    var rect := Rect2(Vector2(size.x - 145, size.y - 95), Vector2(115, 58))
    ui.draw_rect(rect, Color(0.08, 0.12, 0.13, 0.72), true, 12)
    ui.draw_string(ThemeDB.fallback_font, rect.position + Vector2(27, 37), "RUN", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
