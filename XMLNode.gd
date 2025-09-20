class_name XmlNode

var sName := ""
var attributes := {}
var children := []
var text := ""

func _init(_name: String, _attributes := {}):
	sName = _name
	attributes = _attributes

func add_child(child: XmlNode) -> void:
	children.append(child)

func set_text(_text: String) -> void:
	text = _text

func toString(indent := 0) -> String:
	var tabs = ""

	for x in indent:
		tabs += " "

	var attr_str := ""

	for key in attributes.keys():
		attr_str += " %s=\"%s\"" % [key, attributes[key]]

	var result := "%s<%s%s>" % [tabs, sName, attr_str]

	if text.strip_edges() != "":
		result += text

	if children.size() > 0:
		result += "\n"

		for child in children:
			result += child.toString(indent + 1) + "\n"

		result += "%s</%s>" % [tabs, sName]
	else:
		if text.strip_edges() == "":
			result += "</%s>" % sName

	return result
