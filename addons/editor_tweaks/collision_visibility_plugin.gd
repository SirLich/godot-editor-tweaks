@tool

extends EditorContextMenuPlugin
class_name CollisionVisibilityPlugin

const HIDE_COLLISION_SHAPES = &"editor_collision_visibility_mask"
const APPLY_ON_SCENE_CHANGE = &"apply_on_scene_change"

enum CollisionVisibilityAction {	
	SHOW_ALL,
	HIDE_ALL,
	SET_SCENE_CHANGE_BEHAVIOR,
	
	## TODO: One could do per-layer masks as well.
	LAYER_ONE,
}

static func get_children_recursive(parent: Node) -> Array[Node]:
	var result: Array[Node] = []
	var stack: Array[Node] = [parent]

	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			result.append(child)
			stack.append(child)
	
	return result
	

func _get_menu_options(data: Dictionary[StringName, Variant]) -> void:
	var settings = EditorInterface.get_editor_settings()
	if not settings.has_setting(HIDE_COLLISION_SHAPES):
		settings.set_setting(HIDE_COLLISION_SHAPES, false)
		settings.set_initial_value(HIDE_COLLISION_SHAPES, false, true)
	if not settings.has_setting(APPLY_ON_SCENE_CHANGE):
		settings.set_setting(APPLY_ON_SCENE_CHANGE, false)
		settings.set_initial_value(APPLY_ON_SCENE_CHANGE, false, true)
		
	var popup_menu = PopupMenu.new()
	
	popup_menu.add_icon_item(EditorInterface.get_editor_theme().get_icon("GuiVisibilityVisible", "EditorIcons"), "Show Collision Shapes", CollisionVisibilityAction.SHOW_ALL)
	popup_menu.add_icon_item(EditorInterface.get_editor_theme().get_icon("GuiVisibilityHidden", "EditorIcons"), "Hide Collision Shapes", CollisionVisibilityAction.HIDE_ALL)
	popup_menu.add_check_item("Apply on Open Scene", CollisionVisibilityAction.SET_SCENE_CHANGE_BEHAVIOR)
	
	var should_change_on_scene = settings.get_setting(APPLY_ON_SCENE_CHANGE)
	popup_menu.set_item_checked(CollisionVisibilityAction.SET_SCENE_CHANGE_BEHAVIOR, should_change_on_scene)
	
	
	## Code for per-layer masking if desired
	#popup_menu.add_check_item("Layer 1", CollisionVisibilityAction.LAYER_ONE)

	
	popup_menu.id_pressed.connect(on_visibility_action)
	add_context_submenu_item("Collision Visibility", popup_menu)

func on_visibility_action(action: CollisionVisibilityAction):
	var settings = EditorInterface.get_editor_settings()

	match action:
		CollisionVisibilityAction.SHOW_ALL:
			settings.set_setting(HIDE_COLLISION_SHAPES, false)
			refresh_collision_visibility()
		CollisionVisibilityAction.HIDE_ALL:
			settings.set_setting(HIDE_COLLISION_SHAPES, true)
			refresh_collision_visibility()
		CollisionVisibilityAction.SET_SCENE_CHANGE_BEHAVIOR:
			var should_change_on_scene = settings.get_setting(APPLY_ON_SCENE_CHANGE)
			settings.set_setting(APPLY_ON_SCENE_CHANGE, !should_change_on_scene)
		_:
			push_error("Did you add something to CollisionVisibilityAction recently?")
	

static func apply_from_scene_change(dummy):
	var settings = EditorInterface.get_editor_settings()
	var should_change_on_scene = settings.get_setting(APPLY_ON_SCENE_CHANGE)
	if should_change_on_scene:
		refresh_collision_visibility()

	
static func refresh_collision_visibility():
	var settings = EditorInterface.get_editor_settings()
	var is_hidden = settings.get_setting(HIDE_COLLISION_SHAPES)
	
	for child in get_children_recursive(EditorInterface.get_edited_scene_root()):
		if child is CollisionPolygon2D or child is CollisionPolygon3D or child is CollisionShape2D or child is CollisionShape3D:
			if is_hidden:
				child.self_modulate = Color(0.0, 0.0, 0.0, 0.0)
			else:
				child.self_modulate = Color.WHITE
