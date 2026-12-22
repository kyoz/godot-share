extends Node

signal on_error(error_code)
signal on_saved_to_gallery()

var share: Object = null

var is_capturing: bool = false
var is_bellow_android_11: bool = false
var gallery_image_dir: String = ""

# Change this to _ready() if you want automatically init
func init() -> void:
	if share:
		return
	
	if Engine.has_singleton("Share"):
		share = Engine.get_singleton("Share")
		init_signals()
		init_android_gallery_image_dir()


func init_signals() -> void:
	share.connect("share_error", self, "_on_error")
	
	if OS.get_name() == "iOS":
		share.connect("saved_to_gallery", self, "_on_saved_to_gallery")


func init_android_gallery_image_dir() -> void:
	var os_version: float = get_os_version()
	
	if os_version > 0 and os_version < 11:
		is_bellow_android_11 = true
		gallery_image_dir = OS.get_system_dir(OS.SYSTEM_DIR_DCIM) + "/Screenshots/"
	else:
		gallery_image_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS) + "/"


func _on_error(error_code: String) -> void:
	emit_signal("on_error", error_code)


func _on_saved_to_gallery() -> void:
	emit_signal("on_saved_to_gallery")


func shareText(title: String, subject: String, content: String) -> void:
	if not share:
		not_found_plugin()
		return
	
	share.shareText(title, subject, content)


func shareImage(image_path: String, title: String, subject: String, content: String) -> void:
	if not share:
		not_found_plugin()
		return
	
	share.shareImage(image_path, title, subject, content)


func shareCapturedScreen(title: String, subject: String, content: String) -> void:
	if is_capturing:
		return
	
	is_capturing = true
	
	get_viewport().set_clear_mode(Viewport.CLEAR_MODE_ONLY_NEXT_FRAME)
	
	# Let two frames pass to make sure the screen was captured
	yield(get_tree(), "idle_frame")
	yield(get_tree(), "idle_frame")

	# Retrieve the captured image
	var img: Image = get_viewport().get_texture().get_data()
	
	# Flip it on the y-axis (because it's flipped).
	img.flip_y()
	
	# Save to storage
	var save_path: String = OS.get_user_data_dir() + "/captured.png"
	var task: int = img.save_png(save_path)
	
	if task == OK:
		shareImage(save_path, title, subject, content)
	else:
		emit_signal("on_error", "ERROR_SHARE_CAPTURE_SCREEN");
	
	is_capturing = false


func saveImageToGallery(image_path: String) -> void:
	if not share:
		not_found_plugin()
		return
	
	if OS.get_name() == "iOS":
		# Will emit "on_saved_to_gallery" or "on_error" when it is done
		share.saveImageToGallery(image_path)
	else:
		saveImageToGalleryAndroid(image_path)


func saveImageToGalleryAndroid(image_path: String) -> void:
	if is_bellow_android_11:
		if not (OS.get_granted_permissions() as Array).has("android.permission.WRITE_EXTERNAL_STORAGE"):
			var _o: bool = OS.request_permissions()
			return
	
	# Check if Picture dir exist
	var directory: Directory = Directory.new()
	if not directory.dir_exists(gallery_image_dir):
		directory.make_dir_recursive(gallery_image_dir)
	
	# Save to storage
	var image: Image = Image.new()
	var error: int = image.load(image_path)
	
	if error != OK:
		emit_signal("on_error", "ERROR_SAVE_TO_GALLERY")
		return

	var texture: ImageTexture = ImageTexture.new()
	texture.create_from_image(image)

	var task: int = texture.get_data().save_png(gallery_image_dir + \
		remove_invalid_characters(ProjectSettings.get_setting("application/config/name")) + \
		str(Time.get_unix_time_from_system()) + ".png")
	
	# Done
	if task == OK:
		emit_signal("on_saved_to_gallery")
	else:
		emit_signal("on_error", "ERROR_SAVE_TO_GALLERY");


# UTILS ========================================================================

func get_os_version() -> float:
	if OS.get_name() != "Android":
		return 0.0
	
	var out: Array = []
	var _o: int = OS.execute("getprop", ["ro.build.version.release"], true, out)
	
	if out.empty():
		return 0.0
	
	return float(str(out[0]))


func remove_invalid_characters(_string: String) -> String:
	var string: String = _string
	var invalid_chars: String = "=:/\\?*\"|%<>"
	
	for c in invalid_chars:
		string = string.replace(c, "")

	string = string.replace(" ", "")
	string = string.replace(".", "_")
	return string


func not_found_plugin() -> void:
	print('[Share] Not found plugin. Please ensure that you checked Share plugin in the export template')
