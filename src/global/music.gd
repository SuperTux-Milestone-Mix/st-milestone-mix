extends AudioStreamPlayer

var current_song:String

func play_music(song:String):
	current_song = song
	stream = load(song)
	play()
