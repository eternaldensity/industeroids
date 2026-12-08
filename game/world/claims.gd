extends RefCounted

# Persistent claim definitions for Alpha Phase 2.
# Thresholds drive the coherent wave-vein generator:
#   lower iron_threshold  -> more iron veins
#   lower ice_threshold   -> more ice veins
#   regolith_depth        -> thicker soft surface skin

const ORDER: Array[String] = ["cinder_shelf", "rustline_vein", "glass_cryo", "storm_rim", "abyssal_node", "nickel_belt", "carbon_deep", "hollow_shell"]

# Sector license ladder. A claim requires a license tier to be unlocked.
# Licenses are bought with charter marks (earned from contracts) plus credits.
const LICENSE_ORDER: Array[String] = ["D", "C", "B", "A"]
const LICENSE_COSTS := {
    "C": {"marks": 2, "credits": 500},
    "B": {"marks": 5, "credits": 1500},
    "A": {"marks": 10, "credits": 4000},
}

static func license_rank(lic: String) -> int:
    return LICENSE_ORDER.find(lic)

static func next_license(lic: String) -> String:
    var r := license_rank(lic)
    if r < 0 or r + 1 >= LICENSE_ORDER.size():
        return ""
    return LICENSE_ORDER[r + 1]

const CLAIMS := {
    "cinder_shelf": {
        "name": "Cinder Shelf 7",
        "archetype": "cinder",
        "sector": "Cinder Shoal",
        "seed": 12345,
        "radius": 18.0,
        "density": 2.5,
        "iron_threshold": 1.0,
        "ice_threshold": 1.5,
        "copper_threshold": 1.6,
        "silicon_threshold": 1.9,
        "regolith_depth": 1.5,
        "vug_count": 2,
        "unlock_cost": 0,
        "license": "D",
        "tag": "Starter · balanced iron, ice, copper and silicon",
        "description": "The charter shelf. Gentle spin, shallow regolith, and a fair mix of all four ores.",
    },
    "rustline_vein": {
        "name": "Rustline Vein",
        "archetype": "metallic",
        "sector": "Rustline",
        "seed": 54321,
        "radius": 22.0,
        "density": 3.2,
        "iron_threshold": 0.45,
        "ice_threshold": 2.05,
        "copper_threshold": 0.55,
        "silicon_threshold": 2.2,
        "regolith_depth": 0.9,
        "vug_count": 2,
        "unlock_cost": 150,
        "license": "D",
        "tag": "Metallic · iron/copper-rich, ice-poor",
        "description": "A dense metallic remnant. Thick iron and copper seams, little ice, and heavier mass.",
    },
    "glass_cryo": {
        "name": "Glass Cryo Pocket",
        "archetype": "icy",
        "sector": "Glass Belt",
        "seed": 98765,
        "radius": 20.0,
        "density": 1.8,
        "iron_threshold": 1.75,
        "ice_threshold": 0.65,
        "copper_threshold": 2.1,
        "silicon_threshold": 0.8,
        "regolith_depth": 2.2,
        "vug_count": 2,
        "unlock_cost": 250,
        "license": "C",
        "tag": "Volatile · ice/silicon-rich, iron-poor",
        "description": "A bright cryo shard. Deep ice and silicon veins, thin iron, and a thick regolith crust.",
    },
    "storm_rim": {
        "name": "Storm Rim",
        "archetype": "stony",
        "sector": "Storm Belt",
        "seed": 24680,
        "radius": 24.0,
        "density": 2.8,
        "iron_threshold": 0.85,
        "ice_threshold": 0.95,
        "copper_threshold": 0.9,
        "silicon_threshold": 1.1,
        "regolith_depth": 1.2,
        "vug_count": 3,
        "unlock_cost": 400,
        "license": "C",
        "tag": "Storm · balanced veins, high spin",
        "description": "A fast-rotating rim fragment. Balanced ore, thin crust, and a punishing spin rate.",
    },
    "abyssal_node": {
        "name": "Abyssal Node",
        "archetype": "carbonaceous",
        "sector": "Abyss",
        "seed": 13579,
        "radius": 14.0,
        "density": 4.0,
        "iron_threshold": 1.9,
        "ice_threshold": 1.8,
        "copper_threshold": 1.7,
        "silicon_threshold": 0.7,
        "regolith_depth": 0.6,
        "vug_count": 3,
        "unlock_cost": 600,
        "license": "B",
        "tag": "Deep-core · silicon-rich, dense, small",
        "description": "A compact dense node. Silicon-heavy, iron-poor, with a thin crust and high mass.",
    },
    "nickel_belt": {
        "name": "Nickel Belt",
        "archetype": "metallic",
        "sector": "Nickel Reach",
        "seed": 11223,
        "radius": 21.0,
        "density": 3.0,
        "iron_threshold": 1.4,
        "ice_threshold": 1.7,
        "copper_threshold": 1.5,
        "silicon_threshold": 1.6,
        "nickel_threshold": 0.5,
        "bauxite_threshold": 1.2,
        "quartz_threshold": 1.8,
        "carbon_threshold": 1.9,
        "regolith_depth": 1.0,
        "vug_count": 2,
        "unlock_cost": 500,
        "license": "B",
        "tag": "Alloy · nickel/aluminum-rich",
        "description": "A metal-rich belt fragment. Nickel and bauxite seams feed alloy production.",
    },
    "carbon_deep": {
        "name": "Carbon Deep",
        "archetype": "carbonaceous",
        "sector": "Carbon Veil",
        "seed": 44556,
        "radius": 17.0,
        "density": 2.2,
        "iron_threshold": 1.8,
        "ice_threshold": 1.2,
        "copper_threshold": 1.9,
        "silicon_threshold": 1.4,
        "nickel_threshold": 1.9,
        "bauxite_threshold": 1.9,
        "quartz_threshold": 1.3,
        "carbon_threshold": 0.4,
        "regolith_depth": 1.8,
        "vug_count": 2,
        "unlock_cost": 550,
        "license": "A",
        "tag": "Carbon · carbon/quartz-rich",
        "description": "A sooty carbon-rich shard. Carbon and quartz drive polymers and glass.",
    },
    "hollow_shell": {
        "name": "Hollow Shell",
        "archetype": "hollow",
        "sector": "Hollow Reach",
        "seed": 77889,
        "radius": 23.0,
        "density": 2.4,
        "iron_threshold": 0.9,
        "ice_threshold": 1.0,
        "copper_threshold": 1.0,
        "silicon_threshold": 1.1,
        "nickel_threshold": 1.2,
        "bauxite_threshold": 1.3,
        "quartz_threshold": 1.2,
        "carbon_threshold": 1.1,
        "regolith_depth": 1.1,
        "vug_count": 4,
        "unlock_cost": 700,
        "license": "A",
        "tag": "Hollow · void core, rich shell",
        "description": "A hollowed shell asteroid. A void core leaves a rich outer shell for low-mass hauling.",
    },
}

static func get_def(id: String) -> Dictionary:
    return CLAIMS.get(id, {})
