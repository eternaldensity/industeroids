extends RefCounted

# Persistent claim definitions for Alpha Phase 2.
# Thresholds drive the coherent wave-vein generator:
#   lower iron_threshold  -> more iron veins
#   lower ice_threshold   -> more ice veins
#   regolith_depth        -> thicker soft surface skin

const ORDER: Array[String] = ["cinder_shelf", "rustline_vein", "glass_cryo", "storm_rim", "abyssal_node"]

const CLAIMS := {
    "cinder_shelf": {
        "name": "Cinder Shelf 7",
        "sector": "Cinder Shoal",
        "seed": 12345,
        "radius": 18.0,
        "density": 2.5,
        "iron_threshold": 1.0,
        "ice_threshold": 1.5,
        "copper_threshold": 1.6,
        "silicon_threshold": 1.9,
        "regolith_depth": 1.5,
        "unlock_cost": 0,
        "tag": "Starter · balanced iron, ice, copper and silicon",
        "description": "The charter shelf. Gentle spin, shallow regolith, and a fair mix of all four ores.",
    },
    "rustline_vein": {
        "name": "Rustline Vein",
        "sector": "Rustline",
        "seed": 54321,
        "radius": 22.0,
        "density": 3.2,
        "iron_threshold": 0.45,
        "ice_threshold": 2.05,
        "copper_threshold": 0.55,
        "silicon_threshold": 2.2,
        "regolith_depth": 0.9,
        "unlock_cost": 150,
        "tag": "Metallic · iron/copper-rich, ice-poor",
        "description": "A dense metallic remnant. Thick iron and copper seams, little ice, and heavier mass.",
    },
    "glass_cryo": {
        "name": "Glass Cryo Pocket",
        "sector": "Glass Belt",
        "seed": 98765,
        "radius": 20.0,
        "density": 1.8,
        "iron_threshold": 1.75,
        "ice_threshold": 0.65,
        "copper_threshold": 2.1,
        "silicon_threshold": 0.8,
        "regolith_depth": 2.2,
        "unlock_cost": 250,
        "tag": "Volatile · ice/silicon-rich, iron-poor",
        "description": "A bright cryo shard. Deep ice and silicon veins, thin iron, and a thick regolith crust.",
    },
    "storm_rim": {
        "name": "Storm Rim",
        "sector": "Storm Belt",
        "seed": 24680,
        "radius": 24.0,
        "density": 2.8,
        "iron_threshold": 0.85,
        "ice_threshold": 0.95,
        "copper_threshold": 0.9,
        "silicon_threshold": 1.1,
        "regolith_depth": 1.2,
        "unlock_cost": 400,
        "tag": "Storm · balanced veins, high spin",
        "description": "A fast-rotating rim fragment. Balanced ore, thin crust, and a punishing spin rate.",
    },
    "abyssal_node": {
        "name": "Abyssal Node",
        "sector": "Abyss",
        "seed": 13579,
        "radius": 14.0,
        "density": 4.0,
        "iron_threshold": 1.9,
        "ice_threshold": 1.8,
        "copper_threshold": 1.7,
        "silicon_threshold": 0.7,
        "regolith_depth": 0.6,
        "unlock_cost": 600,
        "tag": "Deep-core · silicon-rich, dense, small",
        "description": "A compact dense node. Silicon-heavy, iron-poor, with a thin crust and high mass.",
    },
}

static func get_def(id: String) -> Dictionary:
    return CLAIMS.get(id, {})
