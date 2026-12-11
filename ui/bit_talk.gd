class_name BitTalk
extends HBoxContainer
## Bit with a speech bubble that types its text out.

var face: BitFace
var _bubble: PanelContainer
var _text: RichTextLabel
var _tw: Tween


func _init(face_px := 76, text_size := 17) -> void:
	add_theme_constant_override("separation", 6)
	face = BitFace.new()
	face.custom_minimum_size = Vector2(face_px, face_px)
	face.size_flags_vertical = Control.SIZE_SHRINK_END
	add_child(face)
	_bubble = PanelContainer.new()
	_bubble.add_theme_stylebox_override("panel", _bubble_style(UI.PANEL2))
	_bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bubble.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_bubble)
	_text = UI.rich("", text_size)
	_text.custom_minimum_size.x = 120
	_bubble.add_child(_text)
	_bubble.visible = false


func _bubble_style(c: Color) -> StyleBoxFlat:
	var s := UI.box(c, 16, 2, c.lightened(0.15), 12)
	s.corner_radius_bottom_left = 4
	return s


## Shows a message. mood: normal, happy, sad, think, wow, love. tone: "", "good", "bad", "tip".
func say(bb: String, mood := "normal", tone := "") -> void:
	if bb == "":
		_bubble.visible = false
		return
	_bubble.visible = true
	var col := UI.PANEL2
	match tone:
		"good":
			col = Color("#1f4d3a")
		"bad":
			col = Color("#4d1f2c")
		"tip":
			col = Color("#3d3520")
	_bubble.add_theme_stylebox_override("panel", _bubble_style(col))
	_text.text = UI.style_bb(bb)
	_text.visible_ratio = 0.0
	if _tw:
		_tw.kill()
	_tw = create_tween()
	var dur := clampf(_text.get_parsed_text().length() / 90.0, 0.2, 1.2)
	_tw.tween_property(_text, "visible_ratio", 1.0, dur)
	if mood != "normal":
		face.react(mood, 2.5)
	else:
		face.hop()
