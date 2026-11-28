class_name Shop
extends CanvasLayer

signal closed

const FRAME: Texture2D = preload("res://assets/ui/retro_inventory/Inventory_9Slices.png")
const ICON_SIZE := 16
const COMPARE := [["attack", "ATK"], ["defense", "DEF"], ["speed", "SPD"], ["max_hp", "HP"], ["max_mp", "MP"]]
const UP_COLOR := "#7ee08a"
const DOWN_COLOR := "#ff7a7a"

var _stock: Array[ItemData] = []
var _gear: Array[EquipmentData] = []
var _list: ChoiceList
var _info: RichTextLabel
var _wallet: Label


static func open(host: Node, stock: Array[ItemData]) -> void:
	var shop := Shop.new()
	shop._stock = stock
	shop._gear = GameState.gear_for_sale()
	host.get_tree().root.add_child(shop)
	await shop.closed


func _ready() -> void:
	layer = 20
	GameState.lock(&"shop")
	var style := StyleBoxTexture.new()
	style.texture = FRAME
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_texture_margin(side, 8)
		style.set_content_margin(side, 12)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style)
	panel.position = Vector2(80, 50)
	panel.custom_minimum_size = Vector2(480, 260)
	add_child(panel)
	var col := VBoxContainer.new()
	panel.add_child(col)
	var title := Label.new()
	title.text = "Shop"
	col.add_child(title)
	_wallet = Label.new()
	col.add_child(_wallet)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(row)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(230, 190)
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(scroll)
	_list = ChoiceList.new()
	_list.vertical = true
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 0)
	scroll.add_child(_list)
	_info = RichTextLabel.new()
	_info.bbcode_enabled = true
	_info.fit_content = true
	_info.custom_minimum_size = Vector2(200, 0)
	_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_info)
	_list.chosen.connect(_on_chosen)
	_fill()
	_info.text = "What would you like?"


func _fill(focus := 0) -> void:
	var names: Array[String] = []
	for i in _stock:
		names.append("%s  %d  (have %d)" % [i.display_name, i.price, GameState.inventory.get(i.id, 0)])
	for e in _gear:
		names.append("%s  %d  (have %d)" % [e.display_name, e.price, _owned(e.id)])
	names.append("Leave")
	_list.set_choices(names)
	for n in _stock.size():
		var b := _list.get_child(n) as Button
		_set_icon(b, _stock[n].icon, Color.WHITE)
		b.focus_entered.connect(func() -> void: _info.text = _stock[n].description)
	for n in _gear.size():
		var b := _list.get_child(_stock.size() + n) as Button
		_set_icon(b, _gear[n].icon, _gear[n].tint)
		b.focus_entered.connect(func() -> void: _info.text = _gear_text(_gear[n]))
	_wallet.text = "Buttons: %d" % GameState.buttons
	(_list.get_child(mini(focus, _stock.size() + _gear.size())) as Button).grab_focus()


func _on_chosen(index: int) -> void:
	var count := _stock.size() + _gear.size()
	if index >= count:
		_close()
		return
	var bought := false
	var label := ""
	if index < _stock.size():
		bought = GameState.buy(_stock[index].id)
		label = _stock[index].display_name
	else:
		bought = GameState.buy_gear(_gear[index - _stock.size()].id)
		label = _gear[index - _stock.size()].display_name
	_play("ui/shop_buy" if bought else "ui/denied")
	_fill(index)
	_info.text = ("You bought a %s!" % label) if bought else "Not enough Buttons."


func _gear_text(e: EquipmentData) -> String:
	var lines: Array[String] = [e.description]
	if e.set_id != &"":
		lines.append("Set: %s (%s)" % [String(e.set_id).capitalize(), GameState.SET_BONUS[e.set_id].text])
	var users := 0
	for who: StringName in GameState.party:
		if not e.fits(who):
			continue
		users += 1
		lines.append(_compare(who, e))
	if users == 0:
		lines.append("[color=%s]Nobody in the party can use this.[/color]" % DOWN_COLOR)
	return "\n".join(PackedStringArray(lines))


func _compare(who: StringName, e: EquipmentData) -> String:
	var worn: Dictionary = GameState.equipped.get(who, {}).duplicate()
	var slot := StringName(e.slot)
	if e.slot == "accessory":
		slot = &"acc2" if worn.has(&"acc1") and not worn.has(&"acc2") else &"acc1"
	var now := GameState.stats_with(who, worn)
	worn[slot] = e.id
	var after := GameState.stats_with(who, worn)
	var parts: Array[String] = []
	for pair in COMPARE:
		if after[pair[0]] != now[pair[0]]:
			var up: bool = after[pair[0]] > now[pair[0]]
			parts.append("%s[color=%s]%s%d[/color]" % [pair[1], UP_COLOR if up else DOWN_COLOR, "▲" if up else "▼", after[pair[0]]])
	var change := " ".join(PackedStringArray(parts)) if parts.size() > 0 else "no change"
	return "%s: %s" % [GameState.member(who).display_name, change]


func _owned(id: StringName) -> int:
	var n: int = GameState.gear_bag.get(id, 0)
	for who: StringName in GameState.equipped:
		n += GameState.equipped[who].values().count(id)
	return n


func _set_icon(b: Button, tex: Texture2D, tint: Color) -> void:
	if tex == null:
		return
	var img := tex.get_image()
	img.resize(ICON_SIZE, ICON_SIZE, Image.INTERPOLATE_NEAREST)
	b.icon = ImageTexture.create_from_image(img)
	b.add_theme_color_override("icon_normal_color", tint)
	b.add_theme_color_override("icon_focus_color", tint)
	b.add_theme_color_override("icon_hover_color", tint)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _play(id: String) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://assets/audio/game/sfx/%s.wav" % id)
	add_child(p)
	p.play()


func _close() -> void:
	_list.disarm()
	GameState.unlock(&"shop")
	closed.emit()
	queue_free()
