extends Node


func _ready() -> void:
	Share.init()
	
	var _o: int = Share.connect("on_error", self, "_on_error")
	var _o2: int = Share.connect("on_saved_to_gallery", self, "_on_saved_to_gallery")


func _on_error(error_code: String) -> void:
	print("Share failed with error: " + error_code)


func _on_saved_to_gallery() -> void:
	OS.alert("Saved image to gallery")


func _on_ShareTextBtn_pressed() -> void:
	var title: String = $Canvas/Center/VBox/Title/TextEdit.text
	var subject: String = $Canvas/Center/VBox/Subject/TextEdit.text
	var content: String = $Canvas/Center/VBox/Content/TextEdit.text
	Share.shareText(title, subject, content)


func _on_ShareImageBtn_pressed() -> void:
	# Because limit on permission, you better save your image to "User Data Folder" in order to sharing it
	var image_path: String = OS.get_user_data_dir() + "/temp.png"
	$Canvas/Center/VBox/Image.texture.get_data().save_png(image_path)
	
	var title: String = $Canvas/Center/VBox/Title/TextEdit.text
	var subject: String = $Canvas/Center/VBox/Subject/TextEdit.text
	var content: String = $Canvas/Center/VBox/Content/TextEdit.text
	Share.shareImage(image_path, title, subject, content)


func _on_ShareCapturedScreenBtn_pressed() -> void:
	var title: String = $Canvas/Center/VBox/Title/TextEdit.text
	var subject: String = $Canvas/Center/VBox/Subject/TextEdit.text
	var content: String = $Canvas/Center/VBox/Content/TextEdit.text
	Share.shareCapturedScreen(title, subject, content)


func _on_SaveImageToGalleryBtn_pressed() -> void:
	var image_path: String = OS.get_user_data_dir() + "/temp.png"
	$Canvas/Center/VBox/Image.texture.get_data().save_png(image_path)
	Share.saveImageToGallery(image_path)
