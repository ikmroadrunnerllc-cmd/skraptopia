class_name BattleHud
extends Control
## Battle-entry HUD:
##  1. member / monster panels and the turn-order bar fade in while the screen fades in from black,
##  2. after a short pause (16 frames) the first member's turn opens the command window.
## Layout is authored at 1920x1080; the root scales to fit the viewport.

signal entryFinished
signal commandChosen(memberIndex: int, commandIndex: int)  ## 0 Attack, 1 Job ability, 2 Sub job, 3 Skip Turn
signal enemyInfoRequested(memberIndex: int)
signal turnOrderRequested(memberIndex: int)

const PANEL_SCENE := preload("res://battle/battler_panel.tscn")
const ICONS_SYSTEM_A := preload("res://GameAssets/UI/IconsSystemA.png")
const ICONS_COMMAND := preload("res://GameAssets/UI/IconsCommand.png")
const ICONS_STATUS_A := preload("res://GameAssets/UI/IconsStatusA.png")
const ICONS_STATUS_B := preload("res://GameAssets/UI/IconsStatusB.png")
const DESIGN_SIZE := Vector2(1920, 1080)
const WINDOW_Y := 57  # top edge of the side panels (title-safe margin)

@export var playDemoOnReady := true

@onready var monsterWindow: Control = $Monsters
@onready var memberWindow: Control = $Members
@onready var turnOrder: TurnOrderBar = $TurnOrder
@onready var commandWindow: BattleCommandWindow = $CommandWindow
@onready var fade: ColorRect = $Fade

var party: Array = []
var troop: Array = []
var memberPanels: Array[BattlerPanel] = []
var monsterPanels: Array[BattlerPanel] = []
var hudVisibility := 0.0
var activeMember := -1


func _ready() -> void:
	get_viewport().size_changed.connect(FitToViewport)
	FitToViewport()
	commandWindow.commandChosen.connect(OnCommandChosen)
	commandWindow.enemyInfoRequested.connect(func() -> void: enemyInfoRequested.emit(activeMember))
	commandWindow.turnOrderRequested.connect(func() -> void: turnOrderRequested.emit(activeMember))
	if playDemoOnReady:
		var demoParty := DemoParty()
		var demoTroop := DemoTroop()
		StartBattle(demoParty, demoTroop, DemoOrder(demoParty, demoTroop))


func FitToViewport() -> void:
	var viewportSize := get_viewport_rect().size
	var fit := minf(viewportSize.x / DESIGN_SIZE.x, viewportSize.y / DESIGN_SIZE.y)
	scale = Vector2(fit, fit)
	position = ((viewportSize - DESIGN_SIZE * fit) / 2.0).floor()


## party: [{name, hp, hpMax, mp, mpMax, ap, apMax, abilitiesName, jobIcon, portrait, statuses}]
## troop: [{name, hp, hpMax, portrait, focus, statuses}]   (statuses: see BattlerPanel.SetStatuses)
## order: battlers in turn order, or {battler, charge, intent} entries (see TurnOrderBar.SetOrder);
##        defaults to member/monster alternating.
func StartBattle(partyData: Array, troopData: Array, order: Array = []) -> void:
	party = partyData
	troop = troopData
	for battler in party:
		battler.isMember = true
	for battler in troop:
		battler.isMember = false
	SpawnPanels()
	turnOrder.SetOrder(order if not order.is_empty() else DefaultOrder())
	fade.modulate.a = 1.0
	create_tween().tween_property(self, "hudVisibility", 1.0, 5 * BattleStyle.FRAME)
	turnOrder.Open()
	# Fade in from black over ~45 frames.
	var fadeTween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fadeTween.tween_property(fade, "modulate:a", 0.0, 45 * BattleStyle.FRAME)
	await fadeTween.finished
	await get_tree().create_timer(16 * BattleStyle.FRAME).timeout
	entryFinished.emit()
	NextTurn()


func SpawnPanels() -> void:
	for panel in memberPanels + monsterPanels:
		panel.queue_free()
	memberPanels.clear()
	monsterPanels.clear()
	for i in party.size():
		var panel: BattlerPanel = PANEL_SCENE.instantiate()
		memberWindow.add_child(panel)
		panel.position = Vector2(0, 42 + (156 + 18) * i)  # 156px cards, 18px gap
		panel.Setup(party[i], true)
		memberPanels.append(panel)
	var compact := troop.size() >= 6
	for i in troop.size():
		var panel: BattlerPanel = PANEL_SCENE.instantiate()
		monsterWindow.add_child(panel)
		panel.position = Vector2(0, 42 + (118 + (8 if compact else 18)) * i + (-22 if compact else 0))
		panel.Setup(troop[i], false)
		monsterPanels.append(panel)


func NextTurn() -> void:
	var front: Dictionary = turnOrder.views[0].battler
	if front.isMember:
		BeginMemberInput(party.find(front))
	elif playDemoOnReady:
		await get_tree().create_timer(0.6).timeout  # demo only: monsters "act" by waiting
		turnOrder.Advance()
		NextTurn()


func BeginMemberInput(memberIndex: int) -> void:
	activeMember = memberIndex
	SetBackdrops(true)
	memberPanels[memberIndex].SetInputActive(true)
	turnOrder.SetMemberInput(true)
	commandWindow.Setup(CommandsFor(party[memberIndex]))


func EndMemberInput() -> void:
	memberPanels[activeMember].SetInputActive(false)
	SetBackdrops(false)
	turnOrder.SetMemberInput(false)
	commandWindow.Close()


func SetBackdrops(visibleNow: bool) -> void:
	for panel in memberPanels + monsterPanels:
		panel.SetBackdrop(visibleNow)


## Command list for a member: Attack, job ability, sub-job ability, Skip Turn.
func CommandsFor(member: Dictionary) -> Array:
	return [
		{"icon": ICONS_SYSTEM_A, "iconIndex": 0, "text": "Attack", "enabled": true},
		{"icon": ICONS_COMMAND, "iconIndex": member.jobIcon, "text": member.abilitiesName, "enabled": true},
		{"icon": null, "iconIndex": 0, "text": "", "enabled": false},  # no sub job
		{"icon": ICONS_COMMAND, "iconIndex": 0, "text": "Skip Turn", "enabled": true},
	]


func OnCommandChosen(commandIndex: int) -> void:
	commandChosen.emit(activeMember, commandIndex)
	if playDemoOnReady:
		EndMemberInput()
		turnOrder.Advance()
		await get_tree().create_timer(0.5).timeout
		NextTurn()


func _process(_delta: float) -> void:
	for window: Control in [memberWindow, monsterWindow]:
		window.modulate.a = hudVisibility
		window.position.y = WINDOW_Y + int(10.0 * (1.0 - hudVisibility))


func DefaultOrder() -> Array:
	var order := []
	var i := 0
	while order.size() < TurnOrderBar.MAX_SLOTS:
		order.append(party[i % party.size()])
		if order.size() < TurnOrderBar.MAX_SLOTS:
			order.append(troop[i % troop.size()])
		i += 1
	return order


## Builds a status entry: icon sheet, icon index, category, turns left.
func Status(sheet: Texture2D, index: int, category: int, count: int, permanent := false) -> Dictionary:
	return {"sheet": sheet, "index": index, "category": category, "count": count, "permanent": permanent}


func DemoParty() -> Array:
	var portraits := "res://GameAssets/UI/Portraits/"
	var a := ICONS_STATUS_A
	return [
		{"name": "Warrior", "hp": 52, "hpMax": 52, "mp": 8, "mpMax": 8, "ap": 2, "apMax": 3, "abilitiesName": "Battle Skill", "jobIcon": 7, "portrait": load(portraits + "WarriorMale.png"),
			"statuses": [Status(a, 28, 1, 3)]},  # Power Up
		{"name": "Wizard", "hp": 31, "hpMax": 31, "mp": 24, "mpMax": 24, "ap": 1, "apMax": 3, "abilitiesName": "Black Magic", "jobIcon": 10, "portrait": load(portraits + "WizardFemale.png"),
			"statuses": [Status(a, 7, 2, 2)]},  # Poison
		{"name": "Cleric", "hp": 36, "hpMax": 38, "mp": 20, "mpMax": 22, "ap": 1, "apMax": 3, "abilitiesName": "White Magic", "jobIcon": 11, "portrait": load(portraits + "ClericMale.png")},
		{"name": "Fencer", "hp": 44, "hpMax": 44, "mp": 6, "mpMax": 10, "ap": 3, "apMax": 3, "abilitiesName": "Swordplay", "jobIcon": 8, "portrait": load(portraits + "FencerFemale.png"),
			# 7 statuses -> scrolls; Power Up 8 shows the gold pip tier
			"statuses": [Status(a, 18, 1, 3), Status(a, 16, 1, 4), Status(ICONS_STATUS_B, 14, 3, 0, true), Status(a, 28, 1, 8),
				Status(a, 29, 1, 2), Status(a, 30, 1, 2), Status(a, 19, 2, 1)]},  # Haste Regen MindStance PowerUp ArmorUp MagicUp Slow
	]


func DemoTroop() -> Array:
	var portraits := "res://GameAssets/UI/Portraits/"
	return [
		{"name": "Slime", "hp": 50, "hpMax": 50, "portrait": load(portraits + "Slime.png"), "focus": Vector2(42, 15),
			"statuses": [Status(ICONS_STATUS_A, 8, 2, 3)]},  # Burn
		{"name": "Zoo Bat", "hp": 130, "hpMax": 130, "portrait": load(portraits + "ZooBat.png"), "focus": Vector2(66, 33),
			"statuses": [Status(ICONS_STATUS_A, 10, 2, 2)]},  # Blind
		{"name": "Slime", "hp": 50, "hpMax": 50, "portrait": load(portraits + "Slime.png"), "focus": Vector2(42, 15)},
	]


## Slimes telegraph a plain Attack (charge bubble); the Zoo Bat telegraphs a charged
## Monster Magic: intent bubble on its next turn, then the charge bubble on the turn it fires.
func DemoOrder(p: Array, t: Array) -> Array:
	var attack := {"icon": ICONS_SYSTEM_A, "iconIndex": 0}         # Attack icon
	var monsterMagic := {"icon": ICONS_SYSTEM_A, "iconIndex": 10}  # Monster Magic icon
	return [
		{"battler": p[0]}, {"battler": t[0], "charge": attack},
		{"battler": p[1]}, {"battler": t[1], "intent": true},
		{"battler": p[2]}, {"battler": t[2], "charge": attack},
		{"battler": p[3]}, {"battler": t[1], "charge": monsterMagic},
		{"battler": p[0]}, {"battler": t[0]},
		{"battler": p[1]}, {"battler": t[2]},
	]
