@tool
extends EditorPlugin

const MainPanel = preload("res://addons/bimbus/main_panel.tscn")

var main_panel_instance

func _enter_tree():
	
	# ...
	main_panel_instance = MainPanel.instantiate()
	
	# Add this tab onto the right hand side
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, main_panel_instance)
	
	# Hide the main panel. Very much required.
	_make_visible(false)

func _exit_tree():
	if main_panel_instance:
		main_panel_instance.queue_free()


func _has_main_screen():
	return false


func _make_visible(visible):
	if main_panel_instance:
		main_panel_instance.visible = visible


func _get_plugin_name():
	return "BimBus"


func _get_plugin_icon():
	# Must return some kind of Texture for the icon.
	return get_editor_interface().get_base_control().get_theme_icon("Node", "EditorIcons")
