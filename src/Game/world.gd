extends Node3D

const SPACING := 1.4
const ORTHO_SIZE := 7.0

const BUILDING_GLBS: Array[String] = [
	"res://assets/buildings/building-a.glb",
	"res://assets/buildings/building-b.glb",
	"res://assets/buildings/building-c.glb",
	"res://assets/buildings/building-d.glb",
	"res://assets/buildings/building-e.glb",
	"res://assets/buildings/building-f.glb",
	"res://assets/buildings/building-g.glb",
	"res://assets/buildings/building-h.glb",
	"res://assets/buildings/building-i.glb",
	"res://assets/buildings/building-j.glb",
	"res://assets/buildings/building-k.glb",
	"res://assets/buildings/building-l.glb",
	"res://assets/buildings/building-m.glb",
	"res://assets/buildings/building-n.glb",
	"res://assets/buildings/building-skyscraper-a.glb",
	"res://assets/buildings/building-skyscraper-b.glb",
	"res://assets/buildings/building-skyscraper-c.glb",
	"res://assets/buildings/building-skyscraper-d.glb",
	"res://assets/buildings/building-skyscraper-e.glb",
]

var _buildings_root: Node3D
var _scene_cache := {}
var _placed := 0


func _ready() -> void:
	_setup_environment()
	_setup_camera()
	_setup_light()
	_buildings_root = Node3D.new()
	_buildings_root.name = "Buildings"
	add_child(_buildings_root)


func sync(names: PackedStringArray) -> void:
	while _placed < names.size():
		var cell := _spiral_cell(_placed)
		var inst: Node3D = _scene_for(names[_placed]).instantiate()
		inst.position = Vector3(cell.x * SPACING, 0.0, cell.y * SPACING)
		inst.rotation_degrees.y = 90.0 * (_placed % 4)
		_buildings_root.add_child(inst)
		_placed += 1


func _scene_for(building_name: String) -> PackedScene:
	var idx := absi(building_name.hash()) % BUILDING_GLBS.size()
	var path := BUILDING_GLBS[idx]
	if not _scene_cache.has(path):
		_scene_cache[path] = load(path)
	return _scene_cache[path]


func _spiral_cell(index: int) -> Vector2i:
	var x := 0
	var y := 0
	if index == 0:
		return Vector2i(x, y)

	var dirs := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
	var dir_i := 0
	var step := 1
	var placed := 0

	while placed < index:
		for _leg in 2:
			for _s in step:
				x += dirs[dir_i].x
				y += dirs[dir_i].y
				placed += 1
				if placed == index:
					return Vector2i(x, y)
			dir_i = (dir_i + 1) % 4
		step += 1

	return Vector2i(x, y)


func _setup_camera() -> void:
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = ORTHO_SIZE
	cam.position = Vector3(12.0, 12.0, 12.0)
	add_child(cam)
	cam.look_at(Vector3.ZERO, Vector3.UP)
	cam.h_offset = 4.0
	cam.v_offset = -3.0
	cam.current = true


func _setup_light() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55.0, -45.0, 0.0)
	light.light_energy = 1.1
	add_child(light)


func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.17, 0.21)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.78)
	env.ambient_light_energy = 0.55

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
