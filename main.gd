extends Node

@onready var lblStory = $PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer/lblStory
@onready var chapterName = $PanelContainer/HBoxContainer/VBoxContainer/inpChapterName
@onready var chapterID = $PanelContainer/HBoxContainer/VBoxContainer/inpChapterID
@onready var episodeID = $PanelContainer/HBoxContainer/VBoxContainer/inpEpisodeID
@onready var lblDictionary = $PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer2/lblDictionary
@onready var lblLocation = $PanelContainer/HBoxContainer/VBoxContainer/lblLocation
@onready var lblError = $PanelContainer/HBoxContainer/VBoxContainer/lblError

func _ready():
	Globals.err = lblError
	lblError.text = ""

func _on_btn_story_pressed() -> void:
	Globals.fdType = 0
	$FileDialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	$FileDialog.title = "Select a File"
	$FileDialog.show()

func _on_btn_dictionary_pressed() -> void:
	Globals.fdType = 1
	$FileDialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	$FileDialog.title = "Select a File"
	$FileDialog.show()

func _on_btn_location_pressed() -> void:
	Globals.fdType = 2
	$FileDialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	$FileDialog.title = "Select a Directory"
	$FileDialog.show()

func _on_btn_convert_pressed() -> void:
	var bOK = true

	if not chapterName.text == "":
		Globals.chapter_name = chapterName.text
	else:
		lblError.text = "Chapter Name has not been entered!"
		bOK = false

	if bOK and not chapterID.text == "":
		Globals.chapter_id = int(chapterID.text)
	else:
		lblError.text = "Chapter ID has not been entered!"
		bOK = false

	if bOK and not episodeID.text == "":
		Globals.episode_id = int(episodeID.text)
	else:
		lblError.text = "Episode ID has not been entered!"
		bOK = false

	if bOK and lblStory.text == "":
		lblError.text = "Story CSV File has not been selected!"
		bOK = false

	if bOK and lblDictionary.text == "":
		lblError.text = "Dictionary CSV File has not been selected!"
		bOK = false

	if bOK and lblLocation.text == "":
		lblError.text = "Output Directory has not been selected!"
		bOK = false

	if bOK:
		lblError.text = ""
		var effect := EffectInfo.new()
		var xml_root := effect.MainDlg()
		effect.Export(xml_root)

func _on_file_dialog_dir_selected(dir: String) -> void:
	if Globals.fdType == 2:
		Globals.save_location = dir
		lblLocation.text = Globals.save_location

func _on_file_dialog_file_selected(path: String) -> void:
	if Globals.fdType == 0:
		lblStory.text = path.get_file()
		Globals.story_csv = path
	elif Globals.fdType == 1:
		lblDictionary.text = path.get_file()
		Globals.characters_csv = path

func _on_option_button_item_selected(index: int) -> void:
	if index == 0:
		Globals.is_pre = true
	else:
		Globals.is_pre = false
