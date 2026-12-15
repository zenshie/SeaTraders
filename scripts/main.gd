extends Control

const SAVE_PATH := "user://sea_traders_save.json"
const GOODS := ["Sugar", "Spices", "Tobacco", "Rum", "Timber"]
const CREW_RECRUITS := [
	{"role":"Navigator", "name":"Elena the Navigator", "price":180, "skill":"Reduces voyage duration by 10%"},
	{"role":"Gunner", "name":"Mateo the Gunner", "price":170, "skill":"Increases cannon damage by 15%"},
	{"role":"Quartermaster", "name":"Silas the Quartermaster", "price":160, "skill":"Adds 8 cargo spaces"},
	{"role":"Boatswain", "name":"Rosa the Boatswain", "price":150, "skill":"Repairs restore 15 extra hull"}
]
const SHIPYARD_PORTS := [0, 1, 4] # Port Royal, Havana, Bridgetown
const SHIP_TYPES := [
	{"name":"Brig", "price":650, "max_hull":130, "cargo_capacity":50, "speed_multiplier":0.90, "cannon_multiplier":1.25},
	{"name":"Galleon", "price":1200, "max_hull":180, "cargo_capacity":75, "speed_multiplier":1.12, "cannon_multiplier":1.60}
]
const PORT_MAP_POSITIONS := [Vector2(0.18, 0.58), Vector2(0.43, 0.31), Vector2(0.65, 0.25), Vector2(0.38, 0.66), Vector2(0.78, 0.62)]
const PORTS := [
	{"name":"Port Royal", "prices":[12,34,18,25,16], "desc":"A lively pirate haven and trading port."},
	{"name":"Havana", "prices":[16,26,14,30,20], "desc":"A busy Spanish colonial harbor."},
	{"name":"Nassau", "prices":[10,38,22,20,14], "desc":"A freewheeling island market."},
	{"name":"Tortuga", "prices":[18,30,16,18,24], "desc":"A rough port where fortunes change hands."},
	{"name":"Bridgetown", "prices":[14,24,20,28,18], "desc":"A prosperous sugar island."}
]

var gold := 500
var reputation := 0
var crew: Dictionary = {}
var hull := 100
var max_hull := 100
var cargo_capacity := 40
var speed_multiplier := 1.0
var cannon_multiplier := 1.0
var fleet: Array = [{"name":"Merchant Sloop", "hull":100, "max_hull":100, "cargo_capacity":40, "speed_multiplier":1.0, "cannon_multiplier":1.0}]
var active_ship_index := 0
var active_contract: Dictionary = {}
var offered_contract: Dictionary = {}
var cargo := {"Sugar":0, "Spices":0, "Tobacco":0, "Rum":0, "Timber":0}
var port_index := 0
var destination_index := 1
var state := "port" # port, sailing, combat
var day := 1
var mission_count := 0
var enemy_hull := 65
var enemy_max_hull := 65
var cannon_cooldown := 0.0
var voyage_timer := 0.0
var voyage_duration := 14.0
var weather_change_timer := 0.0
var weather_name := "Calm seas"
var weather_multiplier := 1.0
var pirate_encounter_pending := false
var pirate_encounter_at := 0.0
var enemy_attack_timer := 3.0
var bracing_timer := 0.0
var combat_projectiles: Array[Dictionary] = []
var enemy_motion_time := 0.0
var sea_view: Control
var destination_picker: OptionButton
var log_lines: Array[String] = []
var status_label: Label
var gold_label: Label
var reputation_label: Label
var hull_label: Label
var ship_label: Label
var location_label: Label
var cargo_label: Label
var log_label: Label
var action_box: VBoxContainer
var goods_box: GridContainer
var title_label: Label
var description_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_interface()
	_load_game()
	_refresh()
	_log("Welcome, captain. Your ship and 500 gold await.")
	queue_redraw()

func _build_interface() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0b2638")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 24)
	outer.add_theme_constant_override("margin_right", 24)
	outer.add_theme_constant_override("margin_top", 18)
	outer.add_theme_constant_override("margin_bottom", 18)
	add_child(outer)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	outer.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new()
	title.text = "⚓  SEA TRADERS"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("#f5d58b"))
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	gold_label = _make_label("Gold: 500", 20, Color("#ffd166"))
	header.add_child(gold_label)
	reputation_label = _make_label("Rank: Deckhand", 16, Color("#f5d58b"))
	header.add_child(reputation_label)
	hull_label = _make_label("Hull: 100/100", 20, Color("#9be7c4"))
	header.add_child(hull_label)
	ship_label = _make_label("Merchant Sloop", 16, Color("#d0e1e8"))
	header.add_child(ship_label)

	var separator := HSeparator.new()
	root.add_child(separator)

	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 18)
	root.add_child(main)

	var left := PanelContainer.new()
	left.custom_minimum_size.x = 270
	main.add_child(left)
	var left_v := VBoxContainer.new()
	left_v.add_theme_constant_override("separation", 10)
	left.add_child(left_v)
	location_label = _make_label("Port Royal", 24, Color("#f5d58b"))
	left_v.add_child(location_label)
	description_label = _make_label("A lively trading port.", 14, Color("#d0e1e8"))
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_v.add_child(description_label)
	left_v.add_child(HSeparator.new())
	left_v.add_child(_make_label("SHIP'S CARGO", 16, Color("#f5d58b")))
	cargo_label = _make_label("", 15, Color("#e8f1f5"))
	cargo_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_v.add_child(cargo_label)
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_v.add_child(fill)
	var save_btn := _button("Save Game", _save_game)
	left_v.add_child(save_btn)
	left_v.add_child(_button("Load Game", _load_game))

	var center := PanelContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(center)
	var center_v := VBoxContainer.new()
	center_v.add_theme_constant_override("separation", 8)
	center.add_child(center_v)
	title_label = _make_label("The Caribbean", 23, Color("#f5d58b"))
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_v.add_child(title_label)
	sea_view = Control.new()
	sea_view.custom_minimum_size.y = 260
	sea_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sea_view.draw.connect(_draw_sea.bind(sea_view))
	sea_view.gui_input.connect(_on_map_input)	
	center_v.add_child(sea_view)
	destination_picker = OptionButton.new()
	for port in PORTS:
		destination_picker.add_item(port["name"])
	destination_picker.item_selected.connect(_on_destination_selected)
	center_v.add_child(destination_picker)
	status_label = _make_label("Your ship is docked and ready to trade.", 16, Color("#d0e1e8"))
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	center_v.add_child(status_label)
	var actions_scroll := ScrollContainer.new()
	actions_scroll.custom_minimum_size.y = 150
	actions_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_v.add_child(actions_scroll)
	action_box = VBoxContainer.new()
	action_box.add_theme_constant_override("separation", 6)
	action_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions_scroll.add_child(action_box)

	var right := PanelContainer.new()
	right.custom_minimum_size.x = 290
	main.add_child(right)
	var right_v := VBoxContainer.new()
	right_v.add_theme_constant_override("separation", 8)
	right.add_child(right_v)
	right_v.add_child(_make_label("MARKET PRICES", 18, Color("#f5d58b")))
	goods_box = GridContainer.new()
	goods_box.columns = 3
	goods_box.add_theme_constant_override("h_separation", 6)
	goods_box.add_theme_constant_override("v_separation", 7)
	right_v.add_child(goods_box)
	right_v.add_child(HSeparator.new())
	right_v.add_child(_make_label("CAPTAIN'S LOG", 16, Color("#f5d58b")))
	log_label = _make_label("", 13, Color("#d0e1e8"))
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_child(log_label)

	var footer := _make_label("Automatic voyages  •  Dynamic sea conditions  •  Single-player campaign", 13, Color("#8eabb8"))
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(footer)

func _make_label(txt: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func _button(txt: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size.y = 42
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(callback)
	return b

func _clear_actions() -> void:
	for child in action_box.get_children():
		child.queue_free()

func _add_action(txt: String, callback: Callable) -> void:
	action_box.add_child(_button(txt, callback))

func _reputation_rank() -> String:
	if reputation >= 180:
		return "Legend"
	if reputation >= 100:
		return "Commodore"
	if reputation >= 50:
		return "Privateer"
	if reputation >= 20:
		return "Trader"
	return "Deckhand"

func _gain_reputation(amount: int, reason: String) -> void:
	var previous_rank := _reputation_rank()
	reputation += maxi(0, amount)
	var new_rank := _reputation_rank()
	_log("%s (+%d reputation)." % [reason, amount])
	if new_rank != previous_rank:
		_log("Your reputation rises! You are now a %s." % new_rank)

func _contract_payout(base_reward: int) -> int:
	# Reputation grants up to a 10% bonus at 100 reputation.
	var bonus_rate := minf(float(reputation), 100.0) * 0.001
	return int(round(float(base_reward) * (1.0 + bonus_rate)))

func _refresh() -> void:
	gold_label.text = "Gold: %d" % gold
	reputation_label.text = "Rank: %s (%d rep)" % [_reputation_rank(), reputation]
	hull_label.text = "Hull: %d/%d" % [hull, max_hull]
	ship_label.text = "%s  •  Fleet: %d" % [str(fleet[active_ship_index].get("name", "Merchant Sloop")), fleet.size()]
	location_label.text = PORTS[port_index]["name"] if state == "port" else "Open Sea"
	description_label.text = PORTS[port_index]["desc"] if state == "port" else "Your crew handles the ship automatically. Sea conditions affect arrival time."
	var lines: Array[String] = []
	var total := 0
	for good in GOODS:
		lines.append("%s: %d" % [good, cargo[good]])
		total += cargo[good]
	lines.append("Capacity: %d/%d" % [total, _effective_cargo_capacity()])
	if not crew.is_empty():
		lines.append("Crew: %d specialists" % crew.size())
	cargo_label.text = "\n".join(lines)
	_refresh_market()
	_clear_actions()
	if state == "port":
		_ensure_contract_offer()
		destination_picker.visible = true
		if destination_picker.selected != destination_index:
			destination_picker.select(destination_index)
		title_label.text = "Harbor of %s" % PORTS[port_index]["name"]
		var route_distance := _route_distance(port_index, destination_index)
		status_label.text = "Day %d  •  Select a port on the map or list.\nRoute: %s  •  Approx. %d nautical miles" % [day, PORTS[destination_index]["name"], route_distance]
		for i in range(PORTS.size()):
			destination_picker.set_item_disabled(i, i == port_index)
		_add_action("Set Sail for %s" % PORTS[destination_index]["name"], _start_voyage)
		if not active_contract.is_empty():
			_add_action("📦 Active Delivery: %s (%d gold)" % [PORTS[int(active_contract.get("destination", port_index))]["name"], _contract_payout(int(active_contract.get("reward", 0)))], _contract_info)
			_add_action("Abandon Delivery Contract", _abandon_contract)
		elif not offered_contract.is_empty():
			_add_action("📜 Delivery: %d %s → %s (%d gold)" % [int(offered_contract["quantity"]), str(offered_contract["good"]), PORTS[int(offered_contract["destination"])]["name"], _contract_payout(int(offered_contract["reward"]))], _accept_contract)
		_add_action("🍺 Visit Tavern — Recruit Crew", _tavern_info)
		_add_action("👥 Crew Roster", _crew_roster)
		_add_action("Repair Hull (25 gold)", _repair)
		_add_action("Upgrade Cargo Hold (150 gold)", _upgrade_cargo)
		if port_index in SHIPYARD_PORTS:
			_add_action("⚓ SHIPYARD — %s" % PORTS[port_index]["name"], _shipyard_info)
			_add_action("Reinforce Hull (+20 max, 180 gold)", _upgrade_hull)
			_add_action("Improve Sails (+speed, 200 gold)", _upgrade_sails)
			_add_action("Upgrade Cannons (+power, 220 gold)", _upgrade_cannons)
			for ship_type in SHIP_TYPES:
				var already_owned := false
				for vessel in fleet:
					if str(vessel.get("name", "")) == str(ship_type["name"]):
						already_owned = true
				if not already_owned:
					_add_action("Buy %s (%d gold)" % [ship_type["name"], ship_type["price"]], _buy_ship.bind(ship_type))
			for i in range(fleet.size()):
				if i != active_ship_index:
					_add_action("Switch to %s" % str(fleet[i].get("name", "Ship")), _switch_ship.bind(i))
	elif state == "sailing":
		destination_picker.visible = false
		title_label.text = "Automatic Voyage"
		var remaining := maxf(0.0, voyage_duration - voyage_timer)
		status_label.text = "Bound for %s  •  %s  •  ETA: %d sec" % [PORTS[destination_index]["name"], weather_name, int(ceil(remaining))]
	else:
		destination_picker.visible = false
		title_label.text = "NAVAL ENGAGEMENT"
		status_label.text = "Enemy hull: %d/%d  •  Your hull: %d/%d" % [enemy_hull, enemy_max_hull, hull, max_hull]
		_add_action("Fire Broadside Cannons", _fire_cannons)
		_add_action("Brace for Impact (+ defense)", _brace)
		_add_action("Attempt to Escape", _flee)
	if is_instance_valid(sea_view):
		sea_view.queue_redraw()

func _refresh_market() -> void:
	for child in goods_box.get_children():
		child.queue_free()
	if state != "port":
		goods_box.add_child(_make_label("Market unavailable at sea.", 14, Color("#d0e1e8")))
		return
	for i in range(GOODS.size()):
		var good: String = GOODS[i]
		var price: int = PORTS[port_index]["prices"][i]
		var name_label := _make_label("%s\n%d g" % [good, price], 13, Color("#e8f1f5"))
		name_label.custom_minimum_size = Vector2(86, 42)
		goods_box.add_child(name_label)
		var buy := Button.new()
		buy.text = "+"
		buy.tooltip_text = "Buy one %s for %d gold" % [good, price]
		buy.pressed.connect(_buy.bind(good))
		goods_box.add_child(buy)
		var sell := Button.new()
		sell.text = "−"
		sell.tooltip_text = "Sell one %s"
		sell.pressed.connect(_sell.bind(good))
		goods_box.add_child(sell)

func _buy(good: String) -> void:
	var index := GOODS.find(good)
	var price: int = PORTS[port_index]["prices"][index]
	var used := 0
	for item in GOODS: used += cargo[item]
	if used >= _effective_cargo_capacity():
		_log("Cargo hold is full.")
	elif gold < price:
		_log("Not enough gold to buy %s." % good)
	else:
		gold -= price
		cargo[good] += 1
		_log("Bought 1 %s for %d gold." % [good, price])
	_refresh()

func _sell(good: String) -> void:
	if cargo[good] <= 0:
		_log("You have no %s to sell." % good)
	else:
		var index := GOODS.find(good)
		var price: int = PORTS[port_index]["prices"][index]
		cargo[good] -= 1
		gold += price
		_log("Sold 1 %s for %d gold." % [good, price])
	_refresh()

func _on_destination_selected(index: int) -> void:
	if index == port_index:
		destination_picker.select(destination_index)
		return
	destination_index = index
	_refresh()

func _route_distance(from_index: int, to_index: int) -> int:
	# A simple map-based distance estimate for the prototype.
	var a: Vector2 = PORT_MAP_POSITIONS[from_index]
	var b: Vector2 = PORT_MAP_POSITIONS[to_index]
	return int(round(a.distance_to(b) * 1800.0))

func _on_map_input(event: InputEvent) -> void:
	if state != "port" or not (event is InputEventMouseButton):
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return
	var map_size := sea_view.size
	for i in range(PORT_MAP_POSITIONS.size()):
		var point: Vector2 = PORT_MAP_POSITIONS[i] * map_size
		if event.position.distance_to(point) <= 27.0 and i != port_index:
			destination_index = i
			destination_picker.select(i)
			_log("Destination selected: %s." % PORTS[i]["name"])
			_refresh()
			return

func _choose_weather() -> void:
	# Multipliers affect how quickly voyage progress advances.
	# Lower than 1.0 is faster; higher than 1.0 is slower.
	var roll := randf()
	if roll < 0.30:
		weather_name = "Calm seas"
		weather_multiplier = 1.0
	elif roll < 0.52:
		weather_name = "Favorable winds"
		weather_multiplier = 0.78
	elif roll < 0.72:
		weather_name = "Headwinds"
		weather_multiplier = 1.28
	elif roll < 0.88:
		weather_name = "Heavy storm"
		weather_multiplier = 1.65
	else:
		weather_name = "Sea fog"
		weather_multiplier = 1.18
	weather_change_timer = randf_range(5.0, 9.0)

func _start_voyage() -> void:
	if destination_index == port_index:
		_log("Choose a different destination before setting sail.")
		_refresh()
		return
	state = "sailing"
	day += 1
	voyage_timer = 0.0
	_choose_weather()
	var distance_factor := 1.0 + float((abs(destination_index - port_index) + 1) % 3) * 0.18
	var navigator_bonus := 0.90 if crew.has("Navigator") else 1.0
	voyage_duration = randf_range(13.0, 18.0) * distance_factor * speed_multiplier * navigator_bonus
	pirate_encounter_pending = randf() < 0.42
	pirate_encounter_at = randf_range(0.25, 0.78) * voyage_duration if pirate_encounter_pending else -1.0
	combat_projectiles.clear()
	_log("Departed %s for %s. Your crew begins the automatic voyage." % [PORTS[port_index]["name"], PORTS[destination_index]["name"]])
	_log("Sea conditions: %s." % weather_name)
	_refresh()

func _begin_combat() -> void:
	state = "combat"
	enemy_max_hull = 55 + mission_count * 8
	enemy_hull = enemy_max_hull
	enemy_attack_timer = 3.0
	combat_projectiles.clear()
	_log("Pirates attack! The voyage is paused. Defend your ship!")
	_refresh()

func _fire_cannons() -> void:
	if cannon_cooldown > 0.0:
		_log("Cannons reloading. Wait a moment.")
		return
	var gunner_bonus := 1.15 if crew.has("Gunner") else 1.0
	var damage := int(round(float(randi_range(18, 30)) * cannon_multiplier * gunner_bonus))
	combat_projectiles.append({"from_player":true, "progress":0.0, "damage":damage})
	cannon_cooldown = 1.0
	_log("Your broadside fires!")
	if is_instance_valid(sea_view):
		sea_view.queue_redraw()
	_refresh()

func _brace() -> void:
	bracing_timer = 2.5
	_log("Your crew braces. Incoming damage is reduced for 2.5 seconds.")
	_refresh()

func _enemy_turn(defending: bool = false) -> void:
	var damage := randi_range(8, 17)
	if defending:
		damage = int(damage * 0.45)
	combat_projectiles.append({"from_player":false, "progress":0.0, "damage":damage})
	_log("The pirate ship fires a cannon volley!")
	if is_instance_valid(sea_view):
		sea_view.queue_redraw()

func _win_battle() -> void:
	var reward := 100 + mission_count * 35
	gold += reward
	mission_count += 1
	_log("Victory! Captured cargo and earned %d gold." % reward)
	_gain_reputation(5, "Pirate victory")
	if mission_count % 3 == 0:
		gold += 75
		_log("Campaign milestone! A trade consortium rewards you 75 gold.")
	state = "sailing"
	combat_projectiles.clear()
	_log("The sea is clear. Your ship resumes its automatic voyage.")
	_refresh()

func _flee() -> void:
	if state == "combat":
		hull = max(1, hull - 5)
		_log("You escaped, but took 5 hull damage.")
	else:
		_log("You slipped away from the pirate ship.")
	_arrive()

func _arrive() -> void:
	state = "port"
	port_index = destination_index
	destination_index = (port_index + 1) % PORTS.size()
	voyage_timer = 0.0
	pirate_encounter_pending = false
	combat_projectiles.clear()
	_log("Arrived safely at %s." % PORTS[port_index]["name"])
	_check_contract_arrival()
	_refresh()

func _ensure_contract_offer() -> void:
	if not active_contract.is_empty():
		return
	if offered_contract.is_empty() or int(offered_contract.get("origin", -1)) != port_index:
		var destination := randi_range(0, PORTS.size() - 1)
		while destination == port_index:
			destination = randi_range(0, PORTS.size() - 1)
		var good: String = GOODS[randi_range(0, GOODS.size() - 1)]
		var quantity := randi_range(5, 9)
		var distance := _route_distance(port_index, destination)
		var reward := clampi(140 + int(distance * 0.12) + quantity * 9, 150, 300)
		offered_contract = {"origin":port_index, "destination":destination, "good":good, "quantity":quantity, "reward":reward}

func _accept_contract() -> void:
	if offered_contract.is_empty() or not active_contract.is_empty():
		_log("No delivery contract is available to accept.")
		_refresh()
		return
	active_contract = offered_contract.duplicate(true)
	offered_contract.clear()
	_log("Delivery accepted: carry %d %s to %s for %d gold." % [int(active_contract["quantity"]), str(active_contract["good"]), PORTS[int(active_contract["destination"])]["name"], int(active_contract["reward"])])
	_refresh()

func _contract_info() -> void:
	if active_contract.is_empty():
		return
	var good := str(active_contract.get("good", "Goods"))
	var needed := int(active_contract.get("quantity", 0))
	var carried := int(cargo.get(good, 0))
	_log("Delivery to %s: %d/%d %s aboard. Reward: %d gold." % [PORTS[int(active_contract.get("destination", port_index))]["name"], carried, needed, good, int(active_contract.get("reward", 0))])
	_refresh()

func _abandon_contract() -> void:
	if active_contract.is_empty():
		return
	active_contract.clear()
	_log("You abandoned the delivery contract. No reward was paid.")
	_refresh()

func _check_contract_arrival() -> void:
	if active_contract.is_empty() or port_index != int(active_contract.get("destination", -1)):
		return
	var good := str(active_contract.get("good", ""))
	var needed := int(active_contract.get("quantity", 0))
	var carried := int(cargo.get(good, 0))
	if carried >= needed:
		cargo[good] = carried - needed
		var base_reward := int(active_contract.get("reward", 0))
		var reward := _contract_payout(base_reward)
		var bonus := reward - base_reward
		gold += reward
		_log("Delivery completed! Delivered %d %s and earned %d gold%s." % [needed, good, reward, " (includes %d reputation bonus)" % bonus if bonus > 0 else ""])
		_gain_reputation(10, "Successful delivery")
		active_contract.clear()
		offered_contract.clear()
	else:
		_log("Delivery pending: you have %d/%d %s. Buy the missing cargo and return here." % [carried, needed, good])

func _effective_cargo_capacity() -> int:
	return cargo_capacity + (8 if crew.has("Quartermaster") else 0)

func _tavern_info() -> void:
	_log("Welcome to the tavern. Hire specialists to improve your ship and crew.")
	_refresh()
	# Show a dedicated tavern menu instead of appending recruitment buttons
	# beneath the full harbor action list, where they were easy to miss.
	title_label.text = "Tavern of %s" % PORTS[port_index]["name"]
	status_label.text = "Recruit specialists for your ship. Select a crew member below."
	_clear_actions()
	for recruit in CREW_RECRUITS:
		var role := str(recruit["role"])
		if crew.has(role):
			_add_action("%s — Already hired" % role, _crew_roster)
		else:
			_add_action("Hire %s — %d gold" % [str(recruit["name"]), int(recruit["price"])], _hire_crew.bind(recruit))
	_add_action("View Crew Roster", _crew_roster)
	_add_action("Return to Harbor", _refresh)

func _hire_crew(recruit: Dictionary) -> void:
	var role := str(recruit["role"])
	var price := int(recruit["price"])
	if crew.has(role):
		_log("You already have a %s." % role)
	elif gold < price:
		_log("You need %d gold to hire %s." % [price, str(recruit["name"])])
	else:
		gold -= price
		crew[role] = {"name":str(recruit["name"]), "skill":str(recruit["skill"])}
		_log("%s joined your crew as %s!" % [str(recruit["name"]), role])
	_refresh()
	_tavern_info()

func _crew_roster() -> void:
	_log("Crew roster: %d of %d specialist positions filled." % [crew.size(), CREW_RECRUITS.size()])
	for recruit in CREW_RECRUITS:
		var role := str(recruit["role"])
		if crew.has(role):
			var member: Dictionary = crew[role]
			_log("%s: %s — %s." % [role, str(member.get("name", "Crew member")), str(member.get("skill", "Specialist skill"))])
		else:
			_log("%s: Position vacant." % role)
	_refresh()

func _repair() -> void:
	if gold < 25:
		_log("You need 25 gold to repair.")
	elif hull >= max_hull:
		_log("Your hull is already in excellent condition.")
	else:
		gold -= 25
		var repair_bonus := 15 if crew.has("Boatswain") else 0
		var restored: int = int(min(30 + repair_bonus, max_hull - hull))
		hull += restored
		_log("Ship repaired by %d hull." % restored)
	_sync_active_ship()
	_refresh()

func _upgrade_cargo() -> void:
	if gold < 150:
		_log("You need 150 gold for a larger cargo hold.")
	elif cargo_capacity >= 70:
		_log("Your cargo hold cannot be upgraded further.")
	else:
		gold -= 150
		cargo_capacity += 10
		_sync_active_ship()
		_log("Cargo hold expanded to %d spaces." % cargo_capacity)
	_refresh()

func _shipyard_info() -> void:
	_log("Welcome to the shipyard. Improve your active ship or purchase a new vessel.")
	_refresh()

func _sync_active_ship() -> void:
	if fleet.is_empty():
		return
	active_ship_index = clampi(active_ship_index, 0, fleet.size() - 1)
	fleet[active_ship_index] = {
		"name":str(fleet[active_ship_index].get("name", "Merchant Sloop")),
		"hull":hull, "max_hull":max_hull, "cargo_capacity":cargo_capacity,
		"speed_multiplier":speed_multiplier, "cannon_multiplier":cannon_multiplier
	}

func _apply_active_ship() -> void:
	if fleet.is_empty():
		return
	active_ship_index = clampi(active_ship_index, 0, fleet.size() - 1)
	var vessel: Dictionary = fleet[active_ship_index]
	hull = int(vessel.get("hull", 100))
	max_hull = int(vessel.get("max_hull", 100))
	cargo_capacity = int(vessel.get("cargo_capacity", 40))
	speed_multiplier = float(vessel.get("speed_multiplier", 1.0))
	cannon_multiplier = float(vessel.get("cannon_multiplier", 1.0))
	hull = clampi(hull, 0, max_hull)

func _upgrade_hull() -> void:
	if gold < 180:
		_log("You need 180 gold to reinforce the hull.")
	elif max_hull >= 220:
		_log("This ship's hull cannot be reinforced further.")
	else:
		gold -= 180
		max_hull += 20
		hull = mini(max_hull, hull + 20)
		_sync_active_ship()
		_log("Hull reinforced. Maximum hull is now %d." % max_hull)
	_refresh()

func _upgrade_sails() -> void:
	if gold < 200:
		_log("You need 200 gold to improve the sails.")
	elif speed_multiplier <= 0.72:
		_log("This ship's sails are already fully upgraded.")
	else:
		gold -= 200
		speed_multiplier = maxf(0.72, speed_multiplier - 0.08)
		_sync_active_ship()
		_log("Sails improved. Your ship now travels faster.")
	_refresh()

func _upgrade_cannons() -> void:
	if gold < 220:
		_log("You need 220 gold to upgrade the cannons.")
	elif cannon_multiplier >= 2.0:
		_log("Your cannons are already at maximum power.")
	else:
		gold -= 220
		cannon_multiplier = minf(2.0, cannon_multiplier + 0.2)
		_sync_active_ship()
		_log("Cannons upgraded. Broadside damage increased.")
	_refresh()

func _buy_ship(ship_type: Dictionary) -> void:
	var price := int(ship_type["price"])
	if gold < price:
		_log("You need %d gold to buy the %s." % [price, ship_type["name"]])
		_refresh()
		return
	for vessel in fleet:
		if str(vessel.get("name", "")) == str(ship_type["name"]):
			_log("You already own a %s." % ship_type["name"])
			_refresh()
			return
	gold -= price
	var new_ship := {"name":str(ship_type["name"]), "hull":int(ship_type["max_hull"]), "max_hull":int(ship_type["max_hull"]), "cargo_capacity":int(ship_type["cargo_capacity"]), "speed_multiplier":float(ship_type["speed_multiplier"]), "cannon_multiplier":float(ship_type["cannon_multiplier"])}
	fleet.append(new_ship)
	_log("Purchased a %s. It has joined your fleet." % ship_type["name"])
	_refresh()

func _switch_ship(index: int) -> void:
	if state != "port" or index < 0 or index >= fleet.size():
		return
	_sync_active_ship()
	active_ship_index = index
	_apply_active_ship()
	_log("Now commanding the %s." % str(fleet[active_ship_index].get("name", "ship")))
	_refresh()

func _game_over() -> void:
	state = "port"
	voyage_timer = 0.0
	pirate_encounter_pending = false
	combat_projectiles.clear()
	hull = max_hull
	_sync_active_ship()
	gold = max(0, gold - 100)
	_log("Your ship limped to port. Repairs and emergency supplies cost 100 gold.")
	_refresh()

func _log(message: String) -> void:
	log_lines.push_front("Day %d: %s" % [day, message])
	while log_lines.size() > 7: log_lines.pop_back()
	if is_instance_valid(log_label):
		log_label.text = "\n".join(log_lines)

func _save_game() -> void:
	_sync_active_ship()
	var data := {
		"gold":gold, "reputation":reputation, "crew":crew, "hull":hull, "max_hull":max_hull, "cargo_capacity":cargo_capacity,
		"fleet":fleet, "active_ship_index":active_ship_index,
		"active_contract":active_contract, "offered_contract":offered_contract,
		"cargo":cargo, "port_index":port_index, "destination_index":destination_index,
		"day":day, "mission_count":mission_count,
		"state":state,
		"voyage_timer":voyage_timer, "voyage_duration":voyage_duration,
		"weather_name":weather_name, "weather_multiplier":weather_multiplier,
		"weather_change_timer":weather_change_timer,
		"pirate_encounter_pending":pirate_encounter_pending,
		"pirate_encounter_at":pirate_encounter_at,
		"enemy_hull":enemy_hull, "enemy_max_hull":enemy_max_hull,
		"enemy_attack_timer":enemy_attack_timer, "bracing_timer":bracing_timer,
		"combat_projectiles":combat_projectiles
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		_log("Captain's progress saved.")
	else:
		_log("Could not save game on this device.")
	_refresh()

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		_log("No saved voyage was found on this device.")
		_refresh()
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		_log("Could not open the saved voyage.")
		_refresh()
		return

	var parsed = JSON.parse_string(file.get_as_text())
	file.close()

	if typeof(parsed) != TYPE_DICTIONARY:
		_log("The saved voyage file is invalid or damaged.")
		_refresh()
		return

	gold = int(parsed.get("gold", gold))
	reputation = maxi(0, int(parsed.get("reputation", reputation)))
	var saved_crew = parsed.get("crew", {})
	crew = saved_crew.duplicate(true) if saved_crew is Dictionary else {}
	hull = int(parsed.get("hull", hull))
	max_hull = int(parsed.get("max_hull", max_hull))
	cargo_capacity = int(parsed.get("cargo_capacity", cargo_capacity))
	var saved_cargo = parsed.get("cargo", cargo)
	for good in GOODS:
		cargo[good] = int(saved_cargo.get(good, 0))
	port_index = clampi(int(parsed.get("port_index", 0)), 0, PORTS.size() - 1)
	destination_index = clampi(int(parsed.get("destination_index", 1)), 0, PORTS.size() - 1)
	day = int(parsed.get("day", 1))
	mission_count = int(parsed.get("mission_count", 0))
	var saved_active_contract = parsed.get("active_contract", {})
	active_contract = saved_active_contract.duplicate(true) if saved_active_contract is Dictionary else {}
	var saved_offered_contract = parsed.get("offered_contract", {})
	offered_contract = saved_offered_contract.duplicate(true) if saved_offered_contract is Dictionary else {}
	var saved_state := str(parsed.get("state", "port"))
	state = saved_state if saved_state in ["port", "sailing", "combat"] else "port"
	voyage_timer = maxf(0.0, float(parsed.get("voyage_timer", 0.0)))
	voyage_duration = maxf(1.0, float(parsed.get("voyage_duration", 14.0)))
	weather_name = str(parsed.get("weather_name", "Calm seas"))
	weather_multiplier = clampf(float(parsed.get("weather_multiplier", 1.0)), 0.65, 2.0)
	weather_change_timer = maxf(0.5, float(parsed.get("weather_change_timer", 6.0)))
	pirate_encounter_pending = bool(parsed.get("pirate_encounter_pending", false))
	pirate_encounter_at = float(parsed.get("pirate_encounter_at", -1.0))
	enemy_max_hull = maxi(1, int(parsed.get("enemy_max_hull", 65)))
	enemy_hull = clampi(int(parsed.get("enemy_hull", enemy_max_hull)), 0, enemy_max_hull)
	enemy_attack_timer = maxf(0.5, float(parsed.get("enemy_attack_timer", 3.0)))
	bracing_timer = maxf(0.0, float(parsed.get("bracing_timer", 0.0)))
	var saved_fleet = parsed.get("fleet", null)
	if saved_fleet is Array and not saved_fleet.is_empty():
		fleet.clear()
		for vessel in saved_fleet:
			if vessel is Dictionary:
				fleet.append(vessel.duplicate(true))
		if fleet.is_empty():
			fleet = [{"name":"Merchant Sloop", "hull":hull, "max_hull":max_hull, "cargo_capacity":cargo_capacity, "speed_multiplier":1.0, "cannon_multiplier":1.0}]
		active_ship_index = clampi(int(parsed.get("active_ship_index", 0)), 0, fleet.size() - 1)
		_apply_active_ship()
	else:
		fleet = [{"name":"Merchant Sloop", "hull":hull, "max_hull":max_hull, "cargo_capacity":cargo_capacity, "speed_multiplier":1.0, "cannon_multiplier":1.0}]
		active_ship_index = 0
		speed_multiplier = 1.0
		cannon_multiplier = 1.0
	combat_projectiles.clear()
	var saved_projectiles = parsed.get("combat_projectiles", [])
	if saved_projectiles is Array:
		for item in saved_projectiles:
			if item is Dictionary:
				combat_projectiles.append(item)
	_log("Saved voyage loaded.")
	if not active_contract.is_empty():
		_log("Active delivery: %d %s to %s for %d gold." % [int(active_contract.get("quantity", 0)), str(active_contract.get("good", "goods")), PORTS[int(active_contract.get("destination", port_index))]["name"], int(active_contract.get("reward", 0))])
	if state == "sailing":
		_log("Voyage resumed toward %s. Current conditions: %s." % [PORTS[destination_index]["name"], weather_name])
	elif state == "combat":
		_log("Naval battle resumed. The pirates are still engaged!")
	_refresh()

func _process(delta: float) -> void:
	cannon_cooldown = maxf(0.0, cannon_cooldown - delta)
	bracing_timer = maxf(0.0, bracing_timer - delta)
	if state == "sailing":
		voyage_timer += delta / maxf(0.35, weather_multiplier)
		var remaining_eta := maxf(0.0, (voyage_duration - voyage_timer) * weather_multiplier)
		status_label.text = "Bound for %s  •  %s  •  Estimated arrival: %d sec" % [PORTS[destination_index]["name"], weather_name, int(ceil(remaining_eta))]
		weather_change_timer -= delta
		if weather_change_timer <= 0.0:
			_choose_weather()
			_log("The weather changes: %s." % weather_name)
			_refresh()
		if pirate_encounter_pending and voyage_timer >= pirate_encounter_at:
			pirate_encounter_pending = false
			_begin_combat()
		elif voyage_timer >= voyage_duration:
			_arrive()
	elif state == "combat":
		enemy_motion_time += delta
		enemy_attack_timer -= delta
		if enemy_attack_timer <= 0.0:
			enemy_attack_timer = 3.2
			_enemy_turn(bracing_timer > 0.0)
		_update_combat_projectiles(delta)
	if is_instance_valid(sea_view):
		sea_view.queue_redraw()

func _update_combat_projectiles(delta: float) -> void:
	for i in range(combat_projectiles.size() - 1, -1, -1):
		var projectile: Dictionary = combat_projectiles[i]
		projectile["progress"] = float(projectile["progress"]) + delta * 0.85
		if float(projectile["progress"]) >= 1.0:
			var damage: int = int(projectile["damage"])
			if bool(projectile["from_player"]):
				enemy_hull = maxi(0, enemy_hull - damage)
				_log("Your cannonball hits for %d damage!" % damage)
				if enemy_hull <= 0:
					combat_projectiles.remove_at(i)
					_win_battle()
					return
			else:
				hull = maxi(0, hull - damage)
				_sync_active_ship()
				_log("Enemy cannonball hits for %d hull damage." % damage)
				if hull <= 0:
					combat_projectiles.remove_at(i)
					_game_over()
					return
			combat_projectiles.remove_at(i)
		else:
			combat_projectiles[i] = projectile

func _draw() -> void:
	pass

func _draw_world_map(view: Control) -> void:
	var w := view.size.x
	var h := view.size.y
	view.draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color("#174c65"))
	# Decorative Caribbean island silhouettes.
	var islands := [
		[Vector2(0.06,0.18), Vector2(0.18,0.12), Vector2(0.25,0.20), Vector2(0.20,0.30), Vector2(0.09,0.28)],
		[Vector2(0.29,0.43), Vector2(0.38,0.37), Vector2(0.46,0.44), Vector2(0.43,0.55), Vector2(0.32,0.55)],
		[Vector2(0.55,0.12), Vector2(0.66,0.08), Vector2(0.72,0.16), Vector2(0.66,0.24), Vector2(0.57,0.22)],
		[Vector2(0.70,0.70), Vector2(0.83,0.65), Vector2(0.91,0.74), Vector2(0.85,0.84), Vector2(0.73,0.82)]
	]
	for island in islands:
		var polygon := PackedVector2Array()
		for point in island:
			polygon.append(Vector2(point.x * w, point.y * h))
		view.draw_colored_polygon(polygon, Color("#527d55"))
	# Route line from current port to selected destination.
	var start: Vector2 = PORT_MAP_POSITIONS[port_index] * Vector2(w, h)
	var finish: Vector2 = PORT_MAP_POSITIONS[destination_index] * Vector2(w, h)
	if destination_index != port_index:
		view.draw_line(start, finish, Color("#f5d58b"), 3.0)
		var midpoint := (start + finish) * 0.5
		view.draw_circle(midpoint, 4.0, Color("#fff0b5"))
	for i in range(PORTS.size()):
		var point: Vector2 = PORT_MAP_POSITIONS[i] * Vector2(w, h)
		var marker_color := Color("#f5d58b") if i == port_index else Color("#70d6a5") if i == destination_index else Color("#f2eee0")
		view.draw_circle(point, 11.0 if i == port_index else 9.0, Color("#102b38"))
		view.draw_circle(point, 7.0, marker_color)
		var label_position := point + Vector2(12, -10)
		view.draw_string(ThemeDB.fallback_font, label_position, PORTS[i]["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f5f0df"))
	view.draw_string(ThemeDB.fallback_font, Vector2(12, h - 12), "CARIBBEAN TRADE ROUTES  •  TAP A PORT TO SELECT", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#e0ece8"))

func _draw_sea(view: Control) -> void:
	var w := view.size.x
	var h := view.size.y
	if state == "port":
		_draw_world_map(view)
		return
	view.draw_rect(Rect2(Vector2.ZERO, Vector2(w,h)), Color("#174c65"))
	for i in range(7):
		var y := 25 + i * 34
		view.draw_line(Vector2(0,y), Vector2(w,y+5), Color("#2d7185"), 2.0)
	# distant islands
	view.draw_colored_polygon(PackedVector2Array([Vector2(0,h*0.58),Vector2(w*0.12,h*0.40),Vector2(w*0.27,h*0.53),Vector2(w*0.34,h*0.68),Vector2(0,h*0.68)]), Color("#4e7957"))
	view.draw_colored_polygon(PackedVector2Array([Vector2(w*0.75,h*0.62),Vector2(w*0.86,h*0.43),Vector2(w,h*0.55),Vector2(w,h*0.7),Vector2(w*0.72,h*0.7)]), Color("#527d55"))
	# ship hull and deck
	var sx := w * (0.46 if state != "combat" else 0.30)
	var sy := h * 0.63
	view.draw_colored_polygon(PackedVector2Array([Vector2(sx-75,sy),Vector2(sx+88,sy),Vector2(sx+63,sy+24),Vector2(sx-53,sy+24)]), Color("#573b2b"))
	view.draw_rect(Rect2(sx-48,sy-7,100,8), Color("#b88a52"))
	view.draw_line(Vector2(sx,sy-8), Vector2(sx,sy-105), Color("#e2d2b2"), 5)
	view.draw_line(Vector2(sx+48,sy-5), Vector2(sx+48,sy-77), Color("#e2d2b2"), 4)
	view.draw_colored_polygon(PackedVector2Array([Vector2(sx+4,sy-99),Vector2(sx+4,sy-17),Vector2(sx+62,sy-20),Vector2(sx+62,sy-79)]), Color("#f0e6c9"))
	view.draw_colored_polygon(PackedVector2Array([Vector2(sx-6,sy-91),Vector2(sx-6,sy-22),Vector2(sx-59,sy-23),Vector2(sx-59,sy-67)]), Color("#e9d9b8"))
	view.draw_line(Vector2(sx-80,sy-3), Vector2(sx+95,sy-3), Color("#d8b06d"), 2)
	if state == "sailing":
		# Simple weather overlay communicates the current voyage conditions.
		if weather_name == "Heavy storm":
			for i in range(9):
				var rx := fposmod(float(i * 83) + voyage_timer * 47.0, w)
				view.draw_line(Vector2(rx, 8), Vector2(rx - 18, 35), Color(0.72, 0.84, 0.9, 0.65), 2.0)
		elif weather_name == "Favorable winds":
			for i in range(4):
				var wx := fposmod(float(i * 121) + voyage_timer * 28.0, w)
				view.draw_line(Vector2(wx, 42 + i * 17), Vector2(wx + 28, 38 + i * 17), Color(0.75, 0.9, 0.88, 0.55), 2.0)
		elif weather_name == "Sea fog":
			for i in range(4):
				var fy := 38 + i * 42
				view.draw_line(Vector2(0, fy), Vector2(w, fy + 5), Color(0.82, 0.9, 0.9, 0.22), 11.0)
	if state == "combat":
		var ex := w * 0.76
		var enemy_bob := sin(enemy_motion_time * 2.2) * 3.0
		view.draw_colored_polygon(PackedVector2Array([Vector2(ex-65,sy-5+enemy_bob),Vector2(ex+68,sy-5+enemy_bob),Vector2(ex+48,sy+17+enemy_bob),Vector2(ex-48,sy+17+enemy_bob)]), Color("#49343a"))
		view.draw_line(Vector2(ex,sy-10+enemy_bob),Vector2(ex,sy-85+enemy_bob),Color("#d6c8b0"),4)
		view.draw_colored_polygon(PackedVector2Array([Vector2(ex+3,sy-79+enemy_bob),Vector2(ex+3,sy-17+enemy_bob),Vector2(ex+48,sy-20+enemy_bob),Vector2(ex+48,sy-65+enemy_bob)]),Color("#a8a0a0"))
		view.draw_rect(Rect2(w*0.68, 18, w*0.22, 9), Color("#401f24"))
		view.draw_rect(Rect2(w*0.68, 18, w*0.22 * float(enemy_hull)/float(enemy_max_hull), 9), Color("#e76f51"))
		for projectile in combat_projectiles:
			var progress := float(projectile["progress"])
			var start_x := w * (0.30 if bool(projectile["from_player"]) else 0.76)
			var end_x := w * (0.76 if bool(projectile["from_player"]) else 0.30)
			var px := lerpf(start_x, end_x, progress)
			var py := sy - 35 - sin(progress * PI) * 28.0
			view.draw_circle(Vector2(px, py), 5.0, Color("#252525"))
	view.draw_string(ThemeDB.fallback_font, Vector2(16,h-12), "THE CARIBBEAN  •  TRADE, SAIL, SURVIVE", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#d7e9e9"))
