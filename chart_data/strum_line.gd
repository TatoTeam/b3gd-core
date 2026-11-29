class_name StrumLine extends Resource

## The list of Receptors (Also called.. Strums. does the name make sense now?)
@export var columns: Array[Receptor]:
	set(value):
		columns = value
		for receptor in columns:
			if receptor != null:
				receptor.parent = self

## If this is true, Input on this strumline is automatic
@export var cpu: bool

var function: Callable
