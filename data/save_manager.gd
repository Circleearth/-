extends Node
var game_data: Dictionary = {}
const DEFAULT_SAVE: Dictionary = {
	"Coin_C": 0,
	"Coin_S": 0,
	"Coin_G": 0,
	"tasks": [],
	"next_task_id": 1
}


func _ready() -> void:
	self.load_data()
	
func load_data() -> void:  # 注意不再返回字典
	for key in DEFAULT_SAVE:
		game_data[key] = DEFAULT_SAVE[key]
	
	if not FileAccess.file_exists("user://save.json"):
		return
	var file = FileAccess.open("user://save.json", FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed != null:
		# 用存档覆盖默认值，而不是直接替换整个game_data
		for key in parsed:
			game_data[key] = parsed[key]
			
func save_data() -> void:  # 不需要传参数了
	var file = FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(game_data))
	file.close()


func singletask():
	var tasks:Dictionary = {
	"id": 1,                    # 唯一编号，自增 / Unique ID, auto increment
	"name": "写完报告",          # 任务名称 / Task name
	"status": "AVAILABLE",      # 当前状态 / Current status
	
	"start_time": 0,            # 开始时间戳 / Start timestamp (0表示立即)
	"deadline": 0,              # 截止时间戳 / Deadline timestamp
	"remind_before": 3600,      # 提前提醒秒数 / Remind seconds before deadline
	
	"estimate_minutes": 30,     # 预计完成分钟 / Estimated minutes
	"star_base": 2,             # 系统自动分配星级 / Auto assigned star
	"star_final": 2,            # 玩家调整后星级 / Player adjusted star
	
	"is_loop": false,           # 是否循环 / Is recurring
	"loop_interval": 0,         # 循环间隔秒数 / Loop interval in seconds
	"auto_accept": false,       # 是否自动接取 / Auto accept
	
	"complete_time": 0,         # 完成时间戳 / Completion timestamp
	"actual_minutes": 0,        # 实际花费分钟 / Actual minutes spent
	"reward_claimed": false     # 奖励是否已领取 / Whether reward was claimed
}
