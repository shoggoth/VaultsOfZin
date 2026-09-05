class_name Sound extends Node

enum BusID { UI = 2, MUSIC = 3, SFX = 4 }
enum ReverbType { NONE, PIPE, ROOM, HALL, CAVE }

@export var reverb: ReverbType:
	set(value):
		if value == reverb: return
		else: reverb = value
		var rfx := AudioServer.get_bus_effect(1, 0) as AudioEffectReverb
		assert(rfx, "Not found: reverb effect")
		AudioServer.set_bus_effect_enabled(1, 0, reverb != ReverbType.NONE)
		match reverb:
			ReverbType.PIPE:
				rfx.room_size = 0.01
			ReverbType.ROOM:
				rfx.room_size = 0.2
			ReverbType.HALL:
				rfx.room_size = 0.6
			ReverbType.CAVE:
				rfx.room_size = 1.0

var switch_music_track := false

@onready var music: AudioStreamPlayer = $Music
@onready var music_2: AudioStreamPlayer = $Music2
@onready var ui: AudioStreamPlayer = $UI
@onready var sfx_pool: Node = $SFXPool

var _fade_tweens: Array[Tween] = []

func _ready() -> void:
	$Music2.volume_linear = 0.0
	# Note this is a polyphonic stream
	ui.play()
	_ui_asp = ui.get_stream_playback()
	_load_sound_levels_from_config()

func play_sfx(stream: AudioStream, global_pos: Vector2) -> void:
	if stream: sfx_pool.play(stream, global_pos)

func _load_sound_levels_from_config() -> void:
	var config_file := ConfigFile.new()
	if config_file.load(Game.CONFIG_PATH): return
	AudioServer.set_bus_volume_linear(BusID.UI, config_file.get_value("Audio", "ui_volume", 0.75))
	AudioServer.set_bus_volume_linear(BusID.MUSIC, config_file.get_value("Audio", "music_volume", 0.75))
	AudioServer.set_bus_volume_linear(BusID.SFX, config_file.get_value("Audio", "sfx_volume", 0.75))

#region Music ///
func play_music(stream: AudioStream) -> void:
	var current_asp := music if switch_music_track else music_2
	if current_asp.stream == stream: return
	var next_asp := music_2 if switch_music_track else music
	next_asp.stream = stream
	next_asp.play()
	_fade(current_asp, next_asp)
	switch_music_track = !switch_music_track

func _fade(from: AudioStreamPlayer, to: AudioStreamPlayer, in_speed: float = 1.0, out_speed := 0.5) -> void:
	var ft := create_tween()
	var tt := create_tween()
	for t in _fade_tweens: t.kill()
	_fade_tweens = [ft, tt]
	ft.tween_property(from, "volume_linear", 0.0, out_speed)
	ft.tween_callback(from.stop)
	tt.tween_property(to, "volume_linear", 1.0, in_speed)
#endregion

#region UI
var _ui_asp: AudioStreamPlaybackPolyphonic
static var _ui_sounds: Dictionary[String, AudioStream] = {
	focus = AudioStreamWAV.load_from_file("res://assets/sfx/ui/focus.wav"),
	select = AudioStreamWAV.load_from_file("res://assets/sfx/ui/select.wav"),
	cancel = AudioStreamWAV.load_from_file("res://assets/sfx/ui/cancel.wav"),
	success = AudioStreamWAV.load_from_file("res://assets/sfx/ui/success.wav"),
	error = AudioStreamWAV.load_from_file("res://assets/sfx/ui/error.wav"),
	}

func play_ui_sound(sound: String) -> void:
	_ui_asp.play_stream(_ui_sounds[sound])

func setup_button_sounds(node: Node) -> void:
	for c in node.find_children("*", "Button") as Array[Button]:
		c.pressed.connect(play_ui_sound.bind("select"))
		c.focus_entered.connect(play_ui_sound.bind("focus"))
#endregion
