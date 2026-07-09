#用来将每一条变为一个实例

extends Control
var current_task: Dictionary = {} 
@onready var accept_button = $Button1
@onready var cancel_button = $Button2
@onready var begin_button = $Button2
@onready var name_label = $Label
@onready var star_label = $Label2
@onready var time_label = $timelabel

signal task_accepted
signal remove_accepted

func setup(task:Dictionary):
	current_task = task  # 先存起来，其他函数都能用
	if task["status"] == "AVAILABLE":
		name_label.text = task.get("name", "")#task["name"],简易写法但是会报错
		star_label.text = str(task.get("star_final", 1)) + "★"
		accept_button.pressed.connect(on_accept_pressed)
		time_label.text = str(task.get("shengyutime", 0))
		begin_button.hide()
		cancel_button.hide()
		
	elif task["status"] == "IN_PROGRESS":
		name_label.text = task.get("name", "")#task["name"],简易写法但是会报错
		star_label.text = str(task.get("star_final", 1)) + "★"
		begin_button.pressed.connect(on_begin_pressed)
		cancel_button.pressed.connect(on_cancel_pressed)
		time_label.text = str(task.get("shengyutime", 0))
		accept_button.hide()
	
	
func on_begin_pressed():
	var lock = get_parent().get_parent().get_parent()
	
	
	

func on_accept_pressed():
	print("接取任务：", current_task["name"])
	current_task["status"] = "IN_PROGRESS"
	SaveManager.save_data()
	task_accepted.emit()

func on_cancel_pressed():
	print("返回任务：", current_task["name"])
	current_task["status"] = "AVAILABLE"
	SaveManager.save_data()
	remove_accepted.emit()
