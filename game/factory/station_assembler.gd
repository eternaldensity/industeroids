extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "station_assembler"
    recipe_ids = ["assemble_hab2", "assemble_medbay2", "assemble_lab", "assemble_hab3", "assemble_medbay3", "make_shipyard_module", "make_hab_ring", "make_station_kit", "make_research_module", "make_orbital_tether", "make_charter_beacon", "assemble_hab_ring"]
    power_kw = 160.0
    accent_color = Color(0.75, 0.72, 0.62)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Station Assembler"
    base_shape = "box"
    super._ready()
