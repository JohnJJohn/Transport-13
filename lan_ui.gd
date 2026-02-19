extends Control

func _on_server_pressed() -> void:
	LanMultiplayer.start_server()


func _on_client_pressed() -> void:
	LanMultiplayer.start_client()
