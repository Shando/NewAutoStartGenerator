extends Node

var story_name = "KR_DistortionDetective_Ch1.xml"
var chapter = "314159"
var chapter_name = ""
var characters_csv = ""
var save_location = ""
var story_csv = ""
var fdType = 0			# 0 = Story, 1 = Dictionary, 2 = Save Location
var xml = ""
var storyData = {}
var charData = {}
var dictionary_name = ""

var chapter_id = 0
var episode_id = 0
var is_pre = true

var err
