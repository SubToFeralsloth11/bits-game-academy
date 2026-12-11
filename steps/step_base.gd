class_name StepBase
extends Control
## Base for one lesson step. The LessonScreen listens to these signals.

signal solved(message: String) # step completed successfully; lesson shows the success bar
signal advance # move on without a success bar (read cards)
signal mistake(message: String)
signal hint_used
signal revealed

var step: Dictionary
var lesson: Dictionary
var step_index := 0
var accent := UI.ACCENT


func code_key() -> String:
	return "%s:%d" % [lesson.get("id", "x"), step_index]


## Called by LessonScreen when the learner presses Enter / Continue with nothing pending.
func on_enter_pressed() -> void:
	pass


static func card(width := 900) -> PanelContainer:
	var p := UI.panel(UI.PANEL, 22, 28)
	p.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 22, 2, UI.LINE, 28))
	p.custom_minimum_size.x = width
	return p


static func chip(text: String, col: Color) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.box(Color(col, 0.18), 10, 2, Color(col, 0.6), 6))
	var l := UI.label(text, 13, col.lightened(0.2), UI.black())
	p.add_child(l)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return p


## Read-only code view sized to its content.
static func code_view(code: String, max_lines := 18) -> CodeEdit:
	var c := UI.code_edit(false)
	c.text = Checker.code_text(code).trim_suffix("\n")
	var lines := mini(c.get_line_count(), max_lines)
	c.custom_minimum_size.y = lines * 31 + 34
	c.gutters_draw_line_numbers = true
	c.context_menu_enabled = false
	c.selecting_enabled = true
	return c
