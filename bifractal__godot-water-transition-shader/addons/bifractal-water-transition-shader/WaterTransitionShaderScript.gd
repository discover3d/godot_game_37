# MIT License
# Copyright (c) 2022 - 2023 - BIFRACTAL, Florian Roth

extends Node3D

# Nodes
@onready var viewport		: Viewport			= $Viewport
@onready var camera			: Camera3D			= $Viewport/Camera
@onready var render_mesh 	: MeshInstance3D	= $Viewport/Camera/RenderMesh
@onready var overlay		: Panel				= $PostProcessOverlay

# General Settings
@export var cull_mask_bit				: int
@export var water_level					: float
@export var water_level_cam_threshold	: float

# Shader Settings (Defaults from post-processing shader!)
@export var water_line_color		: Color
@export var water_line_edge_offset	: float
@export var underwater_color		: Color
@export var underwater_blur_lod		: int

# "Private"
var _main_camera	: Camera3D	= null
var _skip			: bool		= true

# Ready
func _ready():
	hide();
	overlay.hide()
	
	camera.cull_mask = 0
	camera.set_cull_mask_value(cull_mask_bit, true)
	
	render_mesh.layers = 0
	render_mesh.set_layer_mask_value(cull_mask_bit, true)

# Process
func _process(_delta):
	
	# Use the "global" camera.
	_main_camera = get_viewport().get_camera_3d()
	
	if (_main_camera == null):
		return
	
	_main_camera.set_cull_mask_value(cull_mask_bit, false)
	_skip = _main_camera.global_position.y - water_level >= water_level_cam_threshold
	
	_apply_render_pass()
	
	if (!_skip):
		show();
		overlay.show()
		
		# Apply Shader Params
		var shader_material = overlay.material as ShaderMaterial
		shader_material.set_shader_parameter("water_line_color", water_line_color)
		shader_material.set_shader_parameter("underwater_color", underwater_color)
		shader_material.set_shader_parameter("underwater_blur_lod", underwater_blur_lod)
		shader_material.set_shader_parameter("water_transition_mask", viewport.get_texture())
		
		return
	
	hide();
	overlay.hide()

# Apply Render Pass
func _apply_render_pass():
	if (!_skip):
		camera.visible = true
		render_mesh.visible = true
		_apply_water_transition_pass();
	else:
		camera.visible = false
		render_mesh.visible = false

# Apply Water Transition Pass
func _apply_water_transition_pass():
	viewport.size = _main_camera.get_viewport().size
	
	camera.fov = _main_camera.fov
	camera.near = _main_camera.near
	camera.far = camera.near + 0.01
	camera.global_transform = _main_camera.global_transform
	
	render_mesh.position.z = -(_main_camera.near + 0.001)
	
	var camera_position = _main_camera.global_position
	var camera_direction_vector = -_main_camera.global_transform.basis.z
	
	var water_pp_mat = render_mesh.get_active_material(0)
	water_pp_mat.set_shader_parameter("water_level", water_level)
	water_pp_mat.set_shader_parameter("water_line_edge_offset", water_line_edge_offset)
	water_pp_mat.set_shader_parameter("camera_near", _main_camera.near)
	water_pp_mat.set_shader_parameter("camera_position", camera_position)
	water_pp_mat.set_shader_parameter("camera_direction_vector", camera_direction_vector)
