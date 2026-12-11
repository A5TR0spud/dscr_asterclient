extends Node
class_name SoundManager

static var instance: SoundManager

@onready var notification_sound: AudioStreamPlayer = $notification
@onready var cancel_or_close: AudioStreamPlayer = $cancel_close
@onready var open_ui: AudioStreamPlayer = $open_ui
@onready var fail_or_redundant: AudioStreamPlayer = $fail_redundant
@onready var confirm_or_success: AudioStreamPlayer = $confirm_success
@onready var message_send: AudioStreamPlayer = $message_send
@onready var command_send: AudioStreamPlayer = $command_send
@onready var click: AudioStreamPlayer = $click
@onready var party_horn: AudioStreamPlayer = $party_horn
@onready var ping: AudioStreamPlayer = $ping


@onready var cs_player: AudioStreamPlayer = $callsign_gen
var cs_playback: AudioStreamPlayback
@onready var sample_hz = cs_player.stream.mix_rate
var _phase: float = 0.0
var _notes: Array = []
var _time_spent: float = 0.0
var _time_spent_total: float = 0.0
var _max_time: float = 0.0
const TIME_PER_CALLSIGN: float = Main.HE6_HALF_LIFE * 0.5
## Sourced from: [br/]
## https://github.com/electraminer/relay3544/blob/002a0abd4ca253ad3ad91be2c37be9dc78888c10/src/spoilers/Song.ts#L154
const DIGIT_FREQUENCY: PackedFloat32Array = [261, 293, 329, 349, 392, 440, 493, 523]

static func play_callsign_sound(callsign: String):
	instance._play_cs_sound(callsign)

func _play_cs_sound(cs: String):
	_notes = [null, int(cs[3]), int(cs[2]), int(cs[1]), int(cs[0])] + _notes
	_max_time += TIME_PER_CALLSIGN
	cs_player.play()
	cs_playback = cs_player.get_stream_playback()
	_fill_cs_buffer()

func _process(_delta):
	if cs_playback:
		_fill_cs_buffer()

func _fill_cs_buffer():
	var increment: float = 1.0 / sample_hz
	var frames_available = cs_playback.get_frames_available()

	for i in range(frames_available):
		var freq: float = 0
		if _time_spent >= TIME_PER_CALLSIGN * 0.25:
			_time_spent -= TIME_PER_CALLSIGN * 0.25
			if not _notes.is_empty():
				_notes.remove_at(_notes.size() - 1)
		if not _notes.is_empty() and _notes.back() is int:
			freq = DIGIT_FREQUENCY[_notes.back()]
		var v: float = AudiaterNode.smoothed_square_wave(_phase, 0.3)
		if _time_spent_total < 0.0025:
			v *= _time_spent_total / 0.0025
		cs_playback.push_frame(Vector2(v, v))
		_phase = fmod(_phase + freq / sample_hz, 1.0)
		_time_spent += increment
		_time_spent_total += increment
	if cs_playback.get_playback_position() >= _max_time:
		cs_player.stop()
		_time_spent = 0.0
		_max_time = 0.0
		_time_spent_total = 0.0
		cs_playback = null

enum Sounds {
	NONE,
	NOTIFICATION,
	CLICK,
	CANCEL,
	DISCARD,
	CLOSE_UI,
	OPEN_UI,
	FAIL,
	REDUNDANT,
	CONFIRMED,
	SUCCESS,
	MESSAGE_SENT,
	COMMAND_ACCEPTED,
	PING,
	# sourced from https://pixabay.com/sound-effects/film-special-effects-birthday-party-horn-250238/
	# for free
	# uploaded by Universfield
	PARTY_HORN
}

func _enter_tree():
	instance = self

static func play_sound(sound_id: Sounds, avoid_overlap: bool = false) -> void:
	instance._play_sound(sound_id, avoid_overlap)

func _play_sound(sound_id: Sounds, avoid_overlap: bool = false) -> void:
	if AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")):
		return
	var sound_to_play: AudioStreamPlayer = null
	match sound_id:
		Sounds.NONE:
			return
		Sounds.NOTIFICATION:
			sound_to_play = notification_sound
		Sounds.CLICK:
			sound_to_play = click
		Sounds.CANCEL:
			if confirm_or_success.playing or fail_or_redundant.playing:
				return
			sound_to_play = cancel_or_close
		Sounds.DISCARD:
			sound_to_play = cancel_or_close
		Sounds.CLOSE_UI:
			sound_to_play = cancel_or_close
		Sounds.OPEN_UI:
			sound_to_play = open_ui
		Sounds.FAIL:
			sound_to_play = fail_or_redundant
		Sounds.REDUNDANT:
			sound_to_play = fail_or_redundant
		Sounds.CONFIRMED:
			sound_to_play = confirm_or_success
		Sounds.SUCCESS:
			sound_to_play = confirm_or_success
		Sounds.MESSAGE_SENT:
			sound_to_play = message_send
		Sounds.COMMAND_ACCEPTED:
			sound_to_play = message_send
		Sounds.PARTY_HORN:
			party_horn.pitch_scale = randf_range(1.45, 1.55)
			sound_to_play = party_horn
		Sounds.PING:
			sound_to_play = ping
	if sound_to_play.playing and avoid_overlap:
		return
	sound_to_play.play()
