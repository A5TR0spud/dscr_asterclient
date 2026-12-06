class_name Utils


## Sorts all children of a parent node to match an already-sorted array.
## Function receives the child node and a copy of the [code]match_to[/code] array.
## It should return the integer index it should go to, or negative to hide it.
static func sort_children(parent: Node, match_to: Array, match_by: Callable) -> void:
	var re_ordered_children: Array[Node] = []
	re_ordered_children.resize(match_to.size())
	
	for cidx: int in range(parent.get_child_count()):
		var c: Node = parent.get_child(cidx)
		var target_position: int = match_by.call(c, match_to)
		if target_position < 0:
			if c.has_method("hide"):
				c.hide()
			continue
		re_ordered_children[target_position] = c
		if c.has_method("show"):
			c.show()
	
	for cdx: int in range(re_ordered_children.size()):
		if is_instance_valid(re_ordered_children[cdx]):
			parent.move_child(re_ordered_children[cdx], cdx)
