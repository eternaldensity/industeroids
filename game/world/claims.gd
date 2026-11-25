extends RefCounted

# Persistent claim definitions for Alpha Phase 2.
# Thresholds drive the coherent wave-vein generator:
#   lower iron_threshold  -> more iron veins
#   lower ice_threshold   -> more ice veins
#   regolith_depth        -> thicker soft surface skin

const ORDER: Array[String] = ["cinder_shelf", "rustline_vein", "glass_cryo"]

const CLAIMS := {
    "cinder_shelf": {
        "name": "Cinder Shelf 7",
        "sector": "Cinder Shoal",
        "seed": 12345,
        "radius": 18.0,
        "density": 2.5,
        "iron_threshold": 1.0,
        "ice_threshold": 1.5,
        "regolith_depth": 1.5,
        "unlock_cost": 0,
        "tag": "Starter · balanced iron and ice",
        "description": "The charter shelf. Gentle spin, shallow regolith, and a fair mix of iron and ice.",
    },
    "rustline_vein": {
        "name": "Rustline Vein",
        "sector": "Rustline",
        "seed": 54321,
        "radius": 22.0,
        "density": 3.2,
        "iron_threshold": 0.45,
        "ice_threshold": 2.05,
        "regolith_depth": 0.9,
        "unlock_cost": 150,
        "tag": "Metallic · iron-rich, ice-poor",
        "description": "A dense metallic remnant. Thick iron seams, little volatile ice, and heavier mass.",
    },
    "glass_cryo": {
        "name": "Glass Cryo Pocket",
        "sector": "Glass Belt",
        "seed": 98765,
        "radius": 20.0,
        "density": 1.8,
        "iron_threshold": 1.75,
        "ice_threshold": 0.65,
        "regolith_depth": 2.2,
        "unlock_cost": 250,
        "tag": "Volatile · ice-rich, iron-poor",
        "description": "A bright cryo shard. Deep ice veins, thin iron, and a thick regolith crust.",
    },
}

static func get_def(id: String) -> Dictionary:
    return CLAIMS.get(id, {})
