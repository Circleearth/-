extends Window

@onready var label = $Label

func show_message(message: String, duration: float = 3.0) -> void:
	label.text = message
	
	# 获取主窗口在屏幕上的位置和尺寸 / Get main window position and size on screen
	var win_size = DisplayServer.screen_get_size()    # 主窗口左上角坐标
	var toast_size = self.size
	
	# 定位到主窗口右下角 / Position at bottom-right of main window
	self.position = Vector2i(
		win_size.x - toast_size.x ,
		win_size.y - toast_size.y - 40
	)
	
	self.mouse_passthrough = true
	self.show()
	
	await get_tree().create_timer(duration).timeout
	self.hide()
