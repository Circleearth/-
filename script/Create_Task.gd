extends Control

#接下来是自己的思路，这个用于创建一个发布任务的UI；
#侧面标签1.创建任务，填入任务名，任务目的，其他详细说明，预计花费时间，开始日期，截止日期，是否循环，截止前多久提醒，，
#侧面标签2：已创建任务

@onready var create_button = $CreateTask
@onready var close_button = $Close_CT
@onready var taskname03 = $TaskName_LE
@onready var taskobject03 = $TaskObject_LE
@onready var starbox = $star_spinbox
@onready var taskspendtime03 = $task_spend_time_LE
@onready var dialog = $AcceptDialog

var new_tasks:Dictionary
var next_task_id: int
var tasks: Array


func _ready() -> void:
	create_button.pressed.connect(create_task)
	close_button.pressed.connect(close)
	
	tasks = SaveManager.game_data.get("tasks", [])
	next_task_id = SaveManager.game_data.get("next_task_id", 1)
	print("game_data里tasks是否存在：", SaveManager.game_data.has("tasks"))
	print("game_data完整内容：", SaveManager.game_data)

func create_task():
	if taskname03.text and taskspendtime03.text:
		print(taskname03.text)
		new_tasks = {
			"id": next_task_id,
			"name": taskname03.text,
			"star": starbox.value,
			"spendtime": taskspendtime03.text.to_int(),
			"shengyutime": taskspendtime03.text.to_int(),
			"status": "AVAILABLE"
		}
		print(new_tasks)
		dialog.title = "提示"
		dialog.dialog_text = "成功发布任务！"
		dialog.popup_centered() 
		tasks.append(new_tasks)
		next_task_id += 1
		SaveManager.game_data["next_task_id"] = next_task_id
		SaveManager.save_data()
		get_parent().update()
		print(new_tasks["name"])
		print("存档内容：", SaveManager.game_data)
	else:
		dialog.title = "提示"
		dialog.dialog_text = "任务名称和预计时间不能为空！"
		dialog.popup_centered()  # 居中弹出
		

	
	
	
func close():
	self.hide()
	get_parent().create_show()
	
	
