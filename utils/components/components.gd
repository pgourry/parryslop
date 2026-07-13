class_name Components extends Node


static func get_component(node: Node, component_name: String) -> Node:
	var components_node = node.find_child("Components")
	if components_node == null:
		return null
	
	var wanted_node = components_node.find_child(component_name)
	return wanted_node
