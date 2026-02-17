extends Control

@onready var host: Button = $VBoxContainer/HBoxContainer/Host
@onready var join: Button = $VBoxContainer/HBoxContainer/Join
@onready var lobby_id_edit: LineEdit = $LobbyIdEdit

func _on_host_pressed() -> void:
	$"..".host_lobby()


func _on_lobby_id_edit_text_changed(new_text: String) -> void:
	join.disabled = (new_text.length() == 0)


func _on_join_pressed() -> void:
	$"..".join_lobby(lobby_id_edit.text.to_int())
