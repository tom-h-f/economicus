extends Node3D

const WorldView := preload("res://src/Game/world.gd")

const TauPlotLib := preload("res://addons/tau-plot/plot/plot.gd")
const TauAxisConfigLib := preload("res://addons/tau-plot/plot/axis_config.gd")
const TauPaneConfigLib := preload("res://addons/tau-plot/plot/xy/pane_config.gd")
const TauXYConfigLib := preload("res://addons/tau-plot/plot/xy/xy_config.gd")
const TauScatterConfigLib := preload("res://addons/tau-plot/plot/xy/scatter/scatter_config.gd")
const TauXYSeriesBindingLib := preload("res://addons/tau-plot/plot/xy/xy_series_binding.gd")

const WINDOW := 300

var _sim: SimHost
var _world: WorldView
var _plot: TauPlotLib
var _status: Label

func _ready() -> void:
	_sim = SimHost.new()
	_sim.name = "SimHost"
	add_child(_sim)

	_world = WorldView.new()
	_world.name = "World"
	add_child(_world)

	_build_ui()
	_sim.connect("TickAdvanced", _on_tick)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 8
	top.offset_top = 8
	top.offset_right = -8
	top.add_theme_constant_override("separation", 8)
	layer.add_child(top)

	_status = Label.new()
	_status.text = "starting..."
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_status)

	var pause_btn := Button.new()
	pause_btn.text = "Pause/Resume"
	pause_btn.pressed.connect(func() -> void: _sim.TogglePause())
	top.add_child(pause_btn)

	for speed: float in [1.0, 4.0, 20.0]:
		var btn := Button.new()
		btn.text = "x%d" % int(speed)
		btn.pressed.connect(func() -> void: _sim.SetSpeed(speed))
		top.add_child(btn)

	var chart_panel := PanelContainer.new()
	chart_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	chart_panel.offset_left = -620
	chart_panel.offset_top = -340
	chart_panel.offset_right = -8
	chart_panel.offset_bottom = -8
	layer.add_child(chart_panel)

	_plot = TauPlotLib.new()
	_plot.title = "Heartland prices over time"
	chart_panel.add_child(_plot)


func _on_tick() -> void:
	_world.sync(_sim.BuildingNames())

	var x: PackedFloat64Array = _sim.TickAxis()
	if x.size() < 2:
		return

	var grain: PackedFloat64Array = _sim.PriceSeries("grain")
	var food: PackedFloat64Array = _sim.PriceSeries("food")

	x = x.slice(-WINDOW)
	grain = grain.slice(-WINDOW)
	food = food.slice(-WINDOW)

	_refresh_chart(x, grain, food)
	_status.text = "tick %d   grain %.2f   food %.2f" % [
		_sim.GetTick(), _sim.CurrentPrice("grain"), _sim.CurrentPrice("food")
	]


func _refresh_chart(x: PackedFloat64Array, grain: PackedFloat64Array, food: PackedFloat64Array) -> void:
	var ys: Array[PackedFloat64Array] = [grain, food]
	var dataset := TauPlotLib.Dataset.make_shared_x_continuous(
		PackedStringArray(["Grain", "Food"]), x, ys
	)

	var x_axis := TauAxisConfigLib.new()
	x_axis.title = "Tick"

	var y_axis := TauAxisConfigLib.new()
	y_axis.title = "Price"

	var pane := TauPaneConfigLib.new()
	pane.y_left_axis = y_axis
	pane.overlays = [TauScatterConfigLib.new()]

	var config := TauXYConfigLib.new()
	config.x_axis = x_axis
	config.panes = [pane]

	var bindings: Array[TauXYSeriesBindingLib] = []
	for i in 2:
		var b := TauXYSeriesBindingLib.new()
		b.series_id = dataset.get_series_id_by_index(i)
		b.pane_index = 0
		b.overlay_type = TauXYSeriesBindingLib.PaneOverlayType.SCATTER
		b.y_axis_id = TauPlotLib.AxisId.LEFT
		bindings.append(b)

	_plot.plot_xy(dataset, config, bindings)
