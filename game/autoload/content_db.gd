extends Node

# Data-driven recipe database for Alpha processors.
# Recipes are authored in res://data/content/recipes.json with string material
# keys and converted to integer material ids at load time.

const Materials = preload("res://game/factory/materials.gd")

const RECIPE_PATH := "res://data/content/recipes.json"

const MATERIAL_KEYS := {
    "basalt": Materials.BASALT,
    "regolith": Materials.REGOLITH,
    "iron_ore": Materials.IRON,
    "ice": Materials.ICE,
    "iron_ingot": Materials.INGOT,
    "steel": Materials.STEEL,
    "steel_beam": Materials.BEAM,
    "iron_concentrate": Materials.CONCENTRATE,
    "machine_frame": Materials.FRAME,
    "regolith_brick": Materials.BRICK,
    "copper_ore": Materials.COPPER_ORE,
    "silicon_ore": Materials.SILICON_ORE,
    "copper_ingot": Materials.COPPER_INGOT,
    "silicon_wafer": Materials.WAFER,
    "copper_wire": Materials.WIRE,
    "circuit": Materials.CIRCUIT,
    "control_unit": Materials.CONTROL_UNIT,
    "nickel_ore": Materials.NICKEL_ORE,
    "bauxite": Materials.BAUXITE,
    "quartz": Materials.QUARTZ,
    "carbon": Materials.CARBON,
    "nickel_ingot": Materials.NICKEL_INGOT,
    "aluminum_ingot": Materials.ALUMINUM_INGOT,
    "glass": Materials.GLASS,
    "carbon_powder": Materials.CARBON_POWDER,
    "polymer": Materials.POLYMER,
    "water": Materials.WATER,
    "oxygen": Materials.OXYGEN,
    "acid": Materials.ACID,
    "plate": Materials.PLATE,
    "pipe": Materials.PIPE,
    "rod": Materials.ROD,
    "sheet": Materials.SHEET,
    "gear": Materials.GEAR,
    "bearing": Materials.BEARING,
    "motor": Materials.MOTOR,
    "battery": Materials.BATTERY,
    "sensor": Materials.SENSOR,
    "servo": Materials.SERVO,
    "computer": Materials.COMPUTER,
    "radiator_panel": Materials.RADIATOR_PANEL,
    "solar_cell": Materials.SOLAR_CELL,
    "heat_pipe": Materials.HEAT_PIPE,
    "tank": Materials.TANK,
    "drill_head": Materials.DRILL_HEAD,
    "mining_head": Materials.MINING_HEAD,
    "fabricator_head": Materials.FABRICATOR_HEAD,
    "ship_engine": Materials.SHIP_ENGINE,
    "thruster": Materials.THRUSTER,
    "ai_core": Materials.AI_CORE,
    "reactor_core": Materials.REACTOR_CORE,
    "drone_frame": Materials.DRONE_FRAME,
    "drone_brain": Materials.DRONE_BRAIN,
    "nav_computer": Materials.NAV_COMPUTER,
    "comms_array": Materials.COMMS_ARRAY,
    "shield_emitter": Materials.SHIELD_EMITTER,
    "defense_turret": Materials.DEFENSE_TURRET,
    "hab_panel": Materials.HAB_PANEL,
    "medbay_module": Materials.MEDBAY_MODULE,
    "solar_array": Materials.SOLAR_ARRAY,
    "fusion_core": Materials.FUSION_CORE,
    "quantum_processor": Materials.QUANTUM_PROCESSOR,
    "antimatter_cell": Materials.ANTIMATTER_CELL,
    "research_data": Materials.RESEARCH_DATA,
    "science_pack": Materials.SCIENCE_PACK,
    "ceramic": Materials.CERAMIC,
    "insulation": Materials.INSULATION,
    "lubricant": Materials.LUBRICANT,
    "coolant": Materials.COOLANT,
    "explosive": Materials.EXPLOSIVE,
    "propellant": Materials.PROPELLANT,
    "fuel_cell": Materials.FUEL_CELL,
    "magnet": Materials.MAGNET,
    "capacitor": Materials.CAPACITOR,
    "resistor": Materials.RESISTOR,
    "transistor": Materials.TRANSISTOR,
    "microchip": Materials.MICROCHIP,
    "processor": Materials.PROCESSOR,
    "memory_module": Materials.MEMORY_MODULE,
    "power_regulator": Materials.POWER_REGULATOR,
    "cooling_tower": Materials.COOLING_TOWER,
    "heat_sink": Materials.HEAT_SINK,
    "structural_truss": Materials.STRUCTURAL_TRUSS,
}

var recipes: Dictionary = {}
var errors: Array[String] = []

func _ready() -> void:
    load_recipes()

func load_recipes() -> void:
    recipes.clear()
    errors.clear()
    if not FileAccess.file_exists(RECIPE_PATH):
        errors.append("missing recipe file: %s" % RECIPE_PATH)
        return
    var file := FileAccess.open(RECIPE_PATH, FileAccess.READ)
    if file == null:
        errors.append("cannot open recipe file: %s" % RECIPE_PATH)
        return
    var json := JSON.new()
    var err := json.parse(file.get_as_text())
    file.close()
    if err != OK:
        errors.append("recipe JSON parse error: %s" % json.get_error_message())
        return
    var root: Variant = json.data
    if not (root is Dictionary) or not root.has("recipes"):
        errors.append("recipe root must contain a recipes object")
        return
    for id in root["recipes"]:
        var raw: Dictionary = root["recipes"][id]
        var recipe := _build_recipe(str(id), raw)
        if not recipe.is_empty():
            recipes[str(id)] = recipe
    for e in errors:
        push_error("ContentDB: " + e)
    if errors.is_empty():
        print("ContentDB: loaded %d recipes" % recipes.size())

func _build_recipe(id: String, raw: Dictionary) -> Dictionary:
    var out := {
        "id": id,
        "name": str(raw.get("name", id.capitalize())),
        "time_s": float(raw.get("time_s", 1.0)),
        "power_kw": float(raw.get("power_kw", 0.0)),
        "machine": str(raw.get("machine", "")),
        "inputs": {},
        "outputs": {},
    }
    if out["time_s"] <= 0.0:
        errors.append("recipe %s has non-positive time_s" % id)
        return {}
    out["inputs"] = _convert_items(id, raw.get("inputs", {}), "input")
    out["outputs"] = _convert_items(id, raw.get("outputs", {}), "output")
    if out["inputs"].is_empty():
        errors.append("recipe %s has no valid inputs" % id)
        return {}
    if out["outputs"].is_empty():
        errors.append("recipe %s has no valid outputs" % id)
        return {}
    return out

func _convert_items(id: String, raw: Variant, kind: String) -> Dictionary:
    var out := {}
    if not (raw is Dictionary):
        errors.append("recipe %s %s list is not an object" % [id, kind])
        return out
    for key in raw:
        var k := str(key)
        if not MATERIAL_KEYS.has(k):
            errors.append("recipe %s has unknown %s material '%s'" % [id, kind, k])
            continue
        var qty := int(raw[key])
        if qty <= 0:
            errors.append("recipe %s has non-positive %s quantity for %s" % [id, kind, k])
            continue
        out[MATERIAL_KEYS[k]] = qty
    return out

func get_recipe(id: String) -> Dictionary:
    return recipes.get(id, {})

func recipe_summary(id: String) -> String:
    var r := get_recipe(id)
    if r.is_empty():
        return "unknown recipe"
    return "%s -> %s" % [_fmt_items(r["inputs"]), _fmt_items(r["outputs"])]

func _fmt_items(items: Dictionary) -> String:
    var parts := PackedStringArray()
    for mat in items:
        parts.append("%d %s" % [items[mat], Materials.name_of(mat)])
    return " + ".join(parts)
