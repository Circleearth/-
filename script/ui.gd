extends CanvasLayer
#01表示Label ； 02表示增加Button（默认点击button） ； 03表示LineEdit ； 04表示减少Button
#xiuxi表示休息时间 ； xiuci表示休息次数 ； daxiuxi表示大休息时间 ； daxiuci表示大休息需要周期
#zhuanzhu表示专注时间 ； hour表示番茄钟小时显示数，min表示番茄钟分钟显示数，sec表示番茄钟秒钟显示数
#begin开始按钮 ； stop是暂停按钮 ； end是结束按钮； goon是继续按钮
#money00是铜币显示数；

# ============ 节点引用 / Node References ============
@onready var xiuxi01 = %XiuXi_Label
@onready var xiuxi02 = %XiuXi_U_B
@onready var xiuxi03 = %XiuXi_ShuRu
@onready var xiuxi04 = %XiuXi_D_B
@onready var xiuci01 = %XiuCi_Label
@onready var xiuci02 = %XiuCi_U_B
@onready var xiuci03 = %XiuCi_ShuRu
@onready var xiuci04 = %XiuCi_D_B
@onready var daxiuxi01 = %DaXiuXi_Label
@onready var daxiuxi02 = %DaXiuXi_U_B
@onready var daxiuxi03 = %DaXiuXi_ShuRu
@onready var daxiuxi04 = %DaXiuXi_D_B
@onready var daxiuci01 = %DaXiuCi_Label
@onready var daxiuci02 = %DaXiuCi_U_B
@onready var daxiuci03 = %DaXiuCi_ShuRu
@onready var daxiuci04 = %DaXiuCi_D_B
@onready var zhuanzhu01 = %ZhuanZhu_Label
@onready var zhuanzhu02 = %ZhuanZhu_U_B
@onready var zhuanzhu03 = %ZhuanZhu_ShuRu
@onready var zhuanzhu04 = %ZhuanZhu_D_B
@onready var hour01 = %Hour_Label
@onready var min01 = %Minute_Label
@onready var sec01 = %Second_Label
@onready var begin02 = %Begin_B
@onready var stop02 = %Stop_B
@onready var end02 = %End_B
@onready var goon02 = %Goon_B
@onready var modshow = %ModShow
@onready var coin_c01 = %Coin_C_Label
@onready var createtask02 = %GH_Create
@onready var receivetask02 = %GH_Receive
@onready var current_task01 = %Current_Task_Name
@onready var task_shengyushijian = %Task_Finish_Time


var toast_window: Window
var create_window
var quest_window
var current_task : Dictionary

var focus_time: float 
var relax_time: float 
var timer_lock: bool = false
var modtime: int
var save_focus_time: float
var save_relax_time: float
var coin_G: int
var coin_S: int
var coin_C: int
var longjing: int
var bonuse: int = 0
var jishu_C: float = 0.0
# ============ 节点引用 / Node References ============
#group00是所有番茄钟组件，01是番茄钟管理组件；02是番茄钟显示组件
@onready var group00 : Array = [
	xiuxi01, xiuxi02, xiuxi03, xiuxi04,xiuci01, xiuci02, 
	xiuci03, xiuci04, zhuanzhu01, zhuanzhu02, zhuanzhu03, zhuanzhu04,
	daxiuxi01, daxiuxi02, daxiuxi03, daxiuxi04,
	daxiuci01, daxiuci02, daxiuci03, daxiuci04,
	begin02,hour01, min01, sec01,stop02, end02, goon02,modshow]

@onready var group01 : Array = [ 
	xiuxi01, xiuxi02, xiuxi03, xiuxi04,xiuci01, xiuci02, 
	xiuci03, xiuci04,zhuanzhu01, zhuanzhu02, zhuanzhu03, zhuanzhu04,
	daxiuxi01, daxiuxi02, daxiuxi03, daxiuxi04,
	daxiuci01, daxiuci02, daxiuci03, daxiuci04,
	begin02]

@onready var group02 : Array = [hour01, min01, sec01,stop02, end02, goon02, modshow]


func _ready() -> void:
	var toast_scene = preload("res://scene/toast_window.tscn")
	var create_scene = preload("res://scene/CreateTask.tscn")
	var quest_scene = preload("res://scene/QuestBoard.tscn")
	
	quest_window = quest_scene.instantiate()
	create_window = create_scene.instantiate()	
	toast_window = toast_scene.instantiate()
	# 加到根节点，不依附主窗口 / Add to root, independent of main window
	get_tree().root.add_child.call_deferred(toast_window)
	
	self.add_child(create_window)
	self.add_child(quest_window)
	
	toast_window.hide()
	create_window.hide()
	quest_window.hide()
	
	coin_C = SaveManager.game_data.get("Coin_C", 0)
	coin_c01.text = str(coin_C)
	
	self.hide_group(group02)
	begin02.pressed.connect(on_begin_pressed)
	stop02.pressed.connect(on_stop_pressed)
	end02.pressed.connect(on_end_pressed)
	goon02.pressed.connect(on_goon_pressed)
	xiuxi02.pressed.connect(addcont.bind(xiuxi03,1))
	xiuci02.pressed.connect(addcont.bind(xiuci03,1))
	zhuanzhu02.pressed.connect(addcont.bind(zhuanzhu03,1))
	daxiuxi02.pressed.connect(addcont.bind(daxiuxi03,1))
	daxiuci02.pressed.connect(addcont.bind(daxiuci03,1))
	xiuxi04.pressed.connect(addcont.bind(xiuxi03,-1))
	xiuci04.pressed.connect(addcont.bind(xiuci03,-1))
	zhuanzhu04.pressed.connect(addcont.bind(zhuanzhu03,-1))
	daxiuxi04.pressed.connect(addcont.bind(daxiuxi03,-1))
	daxiuci04.pressed.connect(addcont.bind(daxiuci03,-1))
	createtask02.pressed.connect(_createtask_pressed)
	receivetask02.pressed.connect(_receivetask_pressed)
	
func _physics_process(delta: float) -> void:
	if timer_lock:
		if modtime % 2 == 0:
			focus_time -= delta
			jishu_C += delta * 0.1
			if focus_time <= 0:
				self.changemod()
				return
			if focus_time / 3600 >= 1:
				hour01.text = str(int(focus_time / 3600))
				min01.text = "：" + "%02d" % int(focus_time / 60)
			else:
				hour01.text = ""
				min01.text = str(int(focus_time / 60))
		
			sec01.text ="：" + "%02d" % int(int(focus_time) % 60) 
		
		else:
			relax_time -= delta
			jishu_C += delta * 0.02
			if relax_time  <= 0:
				self.changemod()
				return
			if relax_time  / 3600 >= 1:
				hour01.text = str(int(relax_time / 3600))
				min01.text = "：" + "%02d" % int(relax_time / 60)
			else:
				hour01.text = ""
				min01.text = str(int(relax_time / 60))
		
			sec01.text ="：" + "%02d" % int(int(relax_time) % 60) 
			
#---文本监听
func _on_xiu_ci_shu_ru_text_changed(new_text: String) -> void:
	self.yanzheng_text(xiuci03, new_text)

#按钮专区
func on_begin_pressed():
	self.hide_group(group01)
	self.show_group(group02)
	goon02.hide()
	
	save_focus_time = float(zhuanzhu03.text) * 60
	save_relax_time = float(xiuxi03.text) * 60
	focus_time = save_focus_time
	relax_time = save_relax_time
	timer_lock = true
	modtime = int(xiuci03.text) * 2 
	
	
	
func on_stop_pressed():
	goon02.show()
	stop02.hide()
	timer_lock = false
	
func on_end_pressed():
	self.hide_group(group02)
	self.show_group(group01)
	timer_lock = false
	coin_C += int(jishu_C * 3 * (1+bonuse*0.3))
	coin_c01.text = str(coin_C)
	
	bonuse = 0
	jishu_C = 0
	SaveManager.game_data["Coin_C"] = coin_C
	SaveManager.save_data()
	
func on_goon_pressed():
	stop02.show()
	goon02.hide()
	timer_lock = true
	

func update():
	quest_window.update()

func _createtask_pressed():
	create_window.show()
	createtask02.hide()
	receivetask02.hide()
	
func _receivetask_pressed():
	createtask02.hide()
	receivetask02.hide()
	quest_window.show()

func create_show():
	createtask02.show()
	receivetask02.show()


func addcont(line_edit: LineEdit,cont: int) -> void:
	var number: int = 0
	if line_edit.text != "":
		number = line_edit.text.to_int()
	var sum = number + cont
	
	if sum >= 0:
		line_edit.text = str(sum)
	else:
		line_edit.text = "0"
		
		
func _trigger_alert(message: String) -> void:
	toast_window.show_message(message)
	$AlertSound.play()

func changemod():
	if modtime > 1:
		modtime -= 1
	else:
		on_end_pressed()
	
	if modtime % 2 == 0:
		modshow.text = "专注剩余时间：   "
		focus_time = save_focus_time
		_trigger_alert("⚔️ 休息结束，开始专注！")
	else:
		modshow.text = "休息剩余时间：   "
		relax_time = save_relax_time
		bonuse += 1
		_trigger_alert("🍅 专注结束，休息一下！")
	
func hide_group(group):
	for i in group:
		i.hide()

func show_group(group):
	for i in group:
		i.show()
	
func yanzheng_text(line_edit: LineEdit, new_text: String) -> void:#防止番茄钟内输入中文
	var filtered: String = ""
	for c in new_text:
		if c.is_valid_int():
			filtered += c
	if filtered == "" or filtered == "0":
		filtered = "0"
		filtered = str(int(filtered))
	if filtered != new_text:
		line_edit.text = filtered
		line_edit.caret_column = filtered.length()
