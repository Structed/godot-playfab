@tool
extends EditorPlugin

const MainPanel = preload("res://addons/godot-playfab/Scenes/PlayFabMainScreen.tscn")
const AUTOLOAD_NAME = "PlayFabManager"
const AUTOLOAD_PATH = "res://addons/godot-playfab/PlayFabManager.gd"

var main_panel_instance

func _init():

	add_custom_project_setting(PlayFabConstants.SETTING_PLAYFAB_TITLE_ID, "", TYPE_STRING, PROPERTY_HINT_PLACEHOLDER_TEXT, "Retrieve from PlayFab Game Manager")

	var process_mode_hint = ",".join([
		"Inherit:%d" % Node.PROCESS_MODE_INHERIT,
		"Disabled:%d" % Node.PROCESS_MODE_DISABLED,
		"Pausable:%d" % Node.PROCESS_MODE_PAUSABLE,
		"WhenPaused:%d" % Node.PROCESS_MODE_WHEN_PAUSED,
		"Always:%d" % Node.PROCESS_MODE_ALWAYS,
	])
	add_custom_project_setting(PlayFabConstants.SETTING_PLAYFAB_MANAGER_PROCESS_MODE, Node.PROCESS_MODE_INHERIT, TYPE_INT, PROPERTY_HINT_ENUM, process_mode_hint)

	var error: int = ProjectSettings.save()
	if error: push_error("Encountered error %d when saving project settings." % error)


func _enter_tree():
	# Only add the autoload if it is missing, so project.godot is not rewritten on every editor start
	# (Godot 4.6+ stores autoload paths added this way as uid:// paths).
	if not ProjectSettings.has_setting("autoload/" + AUTOLOAD_NAME):
		add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)

	main_panel_instance = MainPanel.instantiate()
	# Add the main panel to the editor's main viewport.
	EditorInterface.get_editor_main_screen().add_child(main_panel_instance)
	# Hide the main panel. Very much required.
	_make_visible(false)


func _exit_tree():
	if main_panel_instance:
		main_panel_instance.queue_free()


func _disable_plugin():
	remove_autoload_singleton(AUTOLOAD_NAME)


func _has_main_screen():
	return true


func _make_visible(visible):
	if main_panel_instance:
		main_panel_instance.visible = visible


func _get_plugin_name():
	return "PlayFab"


func _get_plugin_icon():
	return load("res://addons/godot-playfab/icon_16x16.png")


func add_custom_project_setting(name: String, default_value, type: int, hint: int = PROPERTY_HINT_NONE, hint_string: String = "") -> void:

	if ProjectSettings.has_setting(name): return

	var setting_info: Dictionary = {
		"name": name,
		"type": type,
		"hint": hint,
		"hint_string": hint_string
	}

	ProjectSettings.set_setting(name, default_value)
	ProjectSettings.add_property_info(setting_info)
	ProjectSettings.set_initial_value(name, default_value)
