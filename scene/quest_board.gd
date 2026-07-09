extends Control

var questitem
var tasks
@onready var Vbox1 = %VBox_AVAILABLE
@onready var Vbox2 = %VBox_IN_PROGRESS
@onready var questscene = preload("res://scene/QuestItem.tscn")
@onready var close_button = $Close_QB

func _ready() -> void:
	self.update()
	close_button.pressed.connect(close)
	
func update():
	tasks = SaveManager.game_data.get("tasks",[])
	for i2 in Vbox1.get_children():
		i2.queue_free()
	for i2 in Vbox2.get_children():
		i2.queue_free()
	if tasks.size() > 0:
		for i1 in tasks:
			if i1["status"] == "AVAILABLE":
				questitem = questscene.instantiate()
				Vbox1.add_child(questitem)
				questitem.setup(i1)
				questitem.task_accepted.connect(update)
				
			elif i1["status"] == "IN_PROGRESS":
				questitem = questscene.instantiate()
				Vbox2.add_child(questitem)
				questitem.setup(i1)
				questitem.remove_accepted.connect(update)
func close():
	self.hide()
	get_parent().create_show()
