extends Node

class_name EffectInfo

var Chapter: int
var Episode: int
var isPre: bool
var effectFileName: String

func _init():
	Chapter = Globals.chapter_id
	Episode = Globals.episode_id
	isPre = Globals.is_pre
	effectFileName = Globals.story_csv

func MainDlg() -> XmlNode:
	var root := XmlNode.new("SceneEffect")
	var episode := parse_csv(effectFileName)
	var change_bg_index := []
	var character_feel_dic := {}
	var bgm_list := []

	for idx in range(episode.size()):
		var row = episode[idx]

		if row.get("Bg", "None") != "None":
			change_bg_index.append(idx)
			character_feel_dic[[row["Model"], idx]] = [row.get("Feeling", "None"), row.get("Pos", "None")]
			bgm_list.append(row.get("Bgm", "None"))

	var b_stack_element: XmlNode

	for idx in range(episode.size()):
		var row = episode[idx]
		var is_first := idx == 0
		var bg_changed := change_bg_index.has(idx)
		var check := CheckCharFeelandPosChange(character_feel_dic, idx, row)
		var is_first_appearance = check[0] in ["First", "OldFirst"]
		var has_filter = row.get("Filter", "None") != "None"
		var has_change = check[0] in ["Feel", "Pos", "FeelPos"]
		var has_effect = row.get("EffectSound", "None") != "None"
		var bgm_changed = bgm_list[idx] != "None" and bgm_list[idx] != bgm_list[idx - 1] if idx > 0 else true

		if is_first or bg_changed:
			var list := WriteDialog(root, str(idx), row["Bg"], row["Filter"], row["Bgm"], bgm_changed, row["EffectSound"])
			DeleteAllChar(list, character_feel_dic, idx, change_bg_index)
			WriteCharacter(list, row["Model"], row["Feeling"], row["Pos"], true)
			b_stack_element = list
		elif check[0] == "Nothing":
			if has_effect:
				WriteDialog(root, str(idx), row["Bg"], row["Filter"], row["Bgm"], bgm_changed, row["EffectSound"])
			else:
				if is_first_appearance:
					WriteCharacter(b_stack_element, row["Model"], row["Feeling"], row["Pos"], true)
				elif has_filter or has_change or has_effect or bgm_changed:
					if not has_change:
						WriteDialog(root, str(idx), row["Bg"], row["Filter"], row["Bgm"], bgm_changed, row["EffectSound"])
					else:
						var dlg := WriteDialog(root, str(idx), row["Bg"], row["Filter"], row["Bgm"], bgm_changed, row["EffectSound"])

						match check[0]:
							"Feel":
								SimplyChangeFace(dlg, row["Model"], row["Pos"], check[1][0], row["Feeling"])
							"Pos":
								SimplyChangeFacePos(dlg, row["Model"], check[1][1], row["Pos"], row["Feeling"], row["Feeling"])
							"FeelPos":
								SimplyChangeFacePos(dlg, row["Model"], check[1][1], row["Pos"], check[1][0], row["Feeling"])

	return root

func parse_csv(path: String) -> Array:
	var file := FileAccess.open(path, FileAccess.READ)

	if file == null:
		Globals.err.text = "Failed to open CSV: " + path
		return []

	var lines := file.get_as_text().split("\n", false)

	if lines.size() < 2:
		return []

	var headers := parse_csv_line(lines[0])
	var rows := []

	for i in range(1, lines.size()):
		var line := lines[i].strip_edges()

		if line == "":
			continue

		var cols := parse_csv_line(line)
		var row := {}

		for j in range(min(headers.size(), cols.size())):
			row[headers[j]] = cols[j]

		rows.append(row)

	return rows

func parse_csv_line(line: String) -> Array:
	var result := []
	var current := ""
	var in_quotes := false
	var i := 0

	while i < line.length():
		var cChar := line[i]

		if in_quotes:
			if cChar == '"':
				if i + 1 < line.length() and line[i + 1] == '"':
					current += '"'
					i += 1
				else:
					in_quotes = false
			else:
				current += cChar
		else:
			if cChar == '"':
				in_quotes = true
			elif cChar == ',':
				result.append(current)
				current = ""
			else:
				current += cChar

		i += 1

	result.append(current)

	return result

func WriteDialog(root_node: XmlNode, _id: String, _bg: String, _filter: String, _bgm: String, is_changed_bgm: bool, effect_sound: String) -> XmlNode:
	var dlg := XmlNode.new("Dialogue", {"ID": _id})
	root_node.add_child(dlg)

	dlg.add_child(XmlNode.new("Bg", {"Src": _bg}))
	dlg.add_child(XmlNode.new("Filter", {"Src": _filter}))

	var eff = "None"
	var prev = "Continue"

	if is_changed_bgm:
		eff = "FadeIn"
		prev = "FadeOut"

	var bgm_attrs := {
		"Src": _bgm,
		"Effect": eff,
		"PrevBgm": prev
	}

	dlg.add_child(XmlNode.new("Bgm", bgm_attrs))

	var char_list := XmlNode.new("CharacterList")
	dlg.add_child(char_list)

	if effect_sound != "None":
		var effect_node := XmlNode.new("EffectSound")
		effect_node.set_text(effect_sound)
		dlg.add_child(effect_node)

	return char_list

func Dic(teller: String) -> Array:
	var dic := {}
	var rows := parse_csv(Globals.characters_csv)

	for row in rows:
		if row.has("Teller") and row["Teller"] != "":
			dic[row["Teller"]] = [row.get("Model", ""), row.get("Title", "")]

	return dic.get(teller, ["", ""])

func WriteCharacter(char_list_node: XmlNode, teller: String, emotion: String, pos: String, is_active: bool) -> void:
	if emotion == "None":
		return

	var model = teller # TODO: Dic(teller)[0]
	var char_name := "%s_%s" % [model, emotion]

	var char_attrs := {
		"Name": char_name,
		"Face": "normal",
		"Body": "normal",
		"Pos": pos,
		"Emotion": "NONE",
		"Telling": "false"
	}

	var char_node := XmlNode.new("Character", char_attrs)
	char_list_node.add_child(char_node)

	var effect_attrs := {
		"Effect": "NORMAL",
		"Ratio": "0"
	}

	var sn = "Deactive"

	if is_active:
		sn = "Active"

	var state_node := XmlNode.new(sn, effect_attrs)
	char_node.add_child(state_node)

func SimplyChangeFace(CharacterListNode: XmlNode, teller: String, pos: String, prevEmo : String, targetEmo : String):
	WriteCharacter(CharacterListNode, teller, prevEmo, pos, false)
	WriteCharacter(CharacterListNode, teller, targetEmo, pos, true)
 
func SimplyChangeFacePos(CharacterListNode: XmlNode, teller: String, pos: String, pos2: String, prevEmo : String, targetEmo : String):
	WriteCharacter(CharacterListNode, teller, prevEmo, pos, false)
	WriteCharacter(CharacterListNode, teller, targetEmo, pos2, true)

func CheckCharFeelandPosChange(char_data: Dictionary, cur_idx: int, cur_row: Dictionary) -> Array:
	var result := "Nothing"
	var feel := ""
	var pos := ""

	var keys := char_data.keys()
	keys.reverse()

	var found := false
	var last_key = null

	for key in keys:
		if key[0] == cur_row["Model"] and key[1] < cur_idx:
			last_key = key
			found = true
			break

	if not found:
		result = "First"

		return [result, [feel, pos]]

	if char_data[last_key][0] == "None":
		result = "OldFirst"

		return [result, [feel, pos]]

	if char_data[last_key][0] != cur_row["Feeling"]:
		result = "Feel"
		feel = char_data[last_key][0]

	if char_data[last_key][1] != cur_row["Pos"]:
		result += "Pos"
		pos = char_data[last_key][1]

	return [result, [feel, pos]]

func CloseMinMaxStageID(cur_idx: int, change_bg_index: Array) -> Array:
	var result := [-1, 9999]

	for idx in change_bg_index:
		if idx > cur_idx and result[1] == 9999:
			result[1] = idx

	for idx in change_bg_index:
		if idx < cur_idx and result[0] == -1:
			result[0] = idx

	return result

func aFindCharDataPastCharFeeling_Dic(char_data: Dictionary, cur_idx: int, change_bg_index: Array) -> Dictionary:
	var result := {}
	var min_idx = CloseMinMaxStageID(cur_idx, change_bg_index)[0]

	for key in char_data.keys():
		if key[1] > min_idx and key[1] < cur_idx and not result.has(key[0]):
			result[key[0]] = char_data[key]

	return result

func bFindCharDataPostCharFeeling_Dic(char_data: Dictionary, cur_idx: int, change_bg_index: Array) -> Dictionary:
	var result := {}
	var max_idx = CloseMinMaxStageID(cur_idx, change_bg_index)[1]

	for key in char_data.keys():
		if key[1] >= cur_idx and key[1] < max_idx and not result.has(key[0]):
			result[key[0]] = char_data[key]

	return result

func DeleteAllChar(node: XmlNode, char_data: Dictionary, cur_idx: int, change_bg_index: Array) -> void:
	var past_dic := aFindCharDataPastCharFeeling_Dic(char_data, cur_idx, change_bg_index)
	var post_dic := bFindCharDataPostCharFeeling_Dic(char_data, cur_idx, change_bg_index)

	for model in past_dic.keys():
		if not post_dic.has(model):
			WriteCharacter(node, model, past_dic[model][0], past_dic[model][1], false)
		elif past_dic[model] != post_dic[model]:
			WriteCharacter(node, model, past_dic[model][0], past_dic[model][1], false)

			if not char_data.has([model, cur_idx]) and past_dic[model][0] != "None":
				WriteCharacter(node, model, post_dic[model][0], post_dic[model][1], true)

func Export(root_node: XmlNode) -> void:
	var file := FileAccess.open(Globals.save_location + "/Chapter_%d_%d_%d.xml" % [Chapter, Episode + 1, 1 if isPre else 2], FileAccess.WRITE)

	if file:
		file.store_line("<?xml version=\"1.0\" encoding=\"UTF-8\"?>")
		file.store_line(root_node.toString())
		Globals.err.text = "File " + "Chapter_%d_%d_%d.xml" % [Chapter, Episode + 1, 1 if isPre else 2] + " exported successfully"
	else:
		Globals.err.text = "Failed to export XML"
