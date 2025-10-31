extends CanvasLayer
class_name IosLayout

enum ScreenOrientation {
	PORTRAIT	= 0,
	LANDSCAPE_L	= 1,
	LANDSCAPE_R	= 2,
}

@onready var dynamic_island = $DynamicIsland
@onready var notch = $Notch
@onready var safe_areas = $SafeAreas

var big_island = false
var orientation = ScreenOrientation.PORTRAIT

# 
# https://useyourloaf.com/blog/iphone-17-screen-sizes/
# https://useyourloaf.com/blog/iphone-15-screen-sizes/
# https://useyourloaf.com/blog/iphone-16-screen-sizes/
# https://useyourloaf.com/blog/iphone-14-screen-sizes/
# https://useyourloaf.com/blog/iphone-13-screen-sizes/
#
# https://useyourloaf.com/blog/ipad-2024-screen-sizes/
#
# safe zone order is:
#	portrait top
#	portrait bottom
#	landscape top
#	landscape bottom
#

const PRESETS = [
	# label 				width,	height,	scaling,	dynamic_island	safe zones			notch size

	['iPhone 17 Pro Max',	440,	956,	3,			true,			62, 34, 20, 20,		0, 0],
	['iPhone 17 Pro',		402,	874,	3,			true,			62, 34, 20, 20,		0, 0],
	['iPhone 17',			402,	874,	3,			true,			62, 34, 20, 20,		0, 0],

	['iPhone Air',			420,	912,	3,			true,			68, 34, 20, 29,		0, 0],

	['iPhone 16 Pro Max', 	440,	956,	3,			true,			62, 34, 0, 21,		0, 0],
	['iPhone 16 Pro',		402,	874,	3,			true,			62, 34, 0, 21,		0, 0],
	['iPhone 16 Plus',		430,	932,	3,			true,			59, 34, 0, 21,		0, 0],
	['iPhone 16',			393,	852,	3,			true,			59, 34, 0, 21,		0, 0],

	['iPhone 15 Pro Max',	430,	932,	3,			true,			59, 34, 0, 21,		0, 0],
	['iPhone 15 Pro',		393,	852,	3,			true,			59, 34, 0, 21,		0, 0],
	['iPhone 15 Plus',		430,	932,	3,			true,			59, 34, 0, 21,		0, 0],
	['iPhone 15',			393,	852,	3,			true,			59, 34, 0, 21,		0, 0],

	['iPhone 14 Pro Max',	430,	932,	3,			true,			59, 34, 0, 21,		0, 0],
	['iPhone 14 Pro',		393,	852,	3,			true,			59, 34, 0, 21,		0, 0],
	['iPhone 14 Plus',		428,	926,	3,			false,			47, 34, 0, 21,		0, 0],
	['iPhone 14',			390,	844,	3,			false,			47, 34, 0, 21,		0, 0],

	['iPhone SE (3rd)',		375,	667,	2,			false,			47, 34, 0, 21,		500, 104],  # safe zones and notch sizes are a guess

	['iPhone 13 Pro Max',	428,	926,	3,			false,			47, 34, 0, 21,		496, 103],
	['iPhone 13 Pro',		390,	844,	3,			false,			47, 34, 0, 21,		500, 104],
	['iPhone 13 Mini',		375,	812,	3,			false,			50, 34, 0, 21,		500, 104], # notch size is a guess
	['iPhone 13',			390,	844,	3,			false,			47, 34, 0, 21,		506, 108],

	#from iPad Pro (5th gen 11") onwards (2021+)
	['iPad Mini (7th)',		744,	1133,	2,			true,			],
	['iPad Air 11" (6th)',	820,	1180,	2,			true,			],
]

# when in portrait:
#	top and bottom are variable
# when in landscape:
#	left and right are both same as portrait-top
#	top and bottom are variable

var content_scale = 1

func _ready() -> void:
	get_viewport().size_changed.connect(on_resize)	

	$Toolbar/ColorRect/OptionButton.clear()
	for i in PRESETS.size():
		$Toolbar/ColorRect/OptionButton.add_item(PRESETS[i][0], i)

	update_all()

func on_resize():
	pass

func get_config() -> Array:
	return PRESETS[$Toolbar/ColorRect/OptionButton.get_selected_id()]

func _on_button_pressed() -> void:
	big_island = not big_island
	update_island()

func _on_orientation_button_pressed() -> void:
	# shuffle
	if orientation == ScreenOrientation.PORTRAIT:
		orientation = ScreenOrientation.LANDSCAPE_L
	elif orientation == ScreenOrientation.LANDSCAPE_L:
		orientation = ScreenOrientation.LANDSCAPE_R
	else:
		orientation = ScreenOrientation.PORTRAIT
	
	update_all()

func update_all() -> void:
	update_dimensions()
	update_island()
	update_notch()
	update_safe_areas()

func update_island() -> void:
	var config = get_config()
	
	dynamic_island.orientation = orientation

	if config[4]:
		dynamic_island.show()
	else:
		dynamic_island.hide()
	
	if orientation == ScreenOrientation.PORTRAIT and big_island:

		dynamic_island.top_border = 11 * config[3]
		dynamic_island.side_border = 10 * config[3]
		dynamic_island.island_height = 83 * config[3]

	else:
		#side_bdr = floor((screen.x - 125) / 2)
		dynamic_island.top_border = 11 * config[3]
		dynamic_island.side_border = 134 * config[3]
		dynamic_island.island_height = 37 * config[3]

	dynamic_island.queue_redraw()

func update_notch() -> void:
	var config = get_config()
	
	notch.orientation = orientation

	if config[4]:
		notch.hide()
	else:
		notch.show()

	notch.notch_w = config[9]
	notch.notch_h = config[10]

	notch.queue_redraw()

func update_safe_areas() -> void:
	var config = get_config()

	if orientation == ScreenOrientation.PORTRAIT:
		safe_areas.top = config[5] * config[3]
		safe_areas.bottom = config[6] * config[3]
		safe_areas.left = 0
		safe_areas.right = 0
	else:
		safe_areas.left = config[5] * config[3]
		safe_areas.right = config[5] * config[3]
		safe_areas.top = config[7] * config[3]
		safe_areas.bottom = config[8] * config[3]
		
	safe_areas.queue_redraw()

func update_dimensions() -> void:
	var config = get_config()
	var window = get_window()

	if orientation == ScreenOrientation.PORTRAIT:
		window.size = Vector2(config[1], config[2])
	else:
		window.size = Vector2(config[2], config[1])
		
	window.content_scale_factor = 1.0 / config[3]

func _on_option_button_item_selected(_index: int) -> void:
	update_all()
