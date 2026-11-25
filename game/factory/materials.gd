extends RefCounted

# Shared material definitions for the vertical slice.
# Loaded with preload() by machines and the player so there is one source of
# truth for ids, display names, colours and terminal prices.

const AIR: int = 0
const BASALT: int = 1
const IRON: int = 2
const ICE: int = 3
const REGOLITH: int = 4
const INGOT: int = 5
const STEEL: int = 6
const BEAM: int = 7
const CONCENTRATE: int = 8
const FRAME: int = 9
const BRICK: int = 10
const COPPER_ORE: int = 11
const SILICON_ORE: int = 12
const COPPER_INGOT: int = 13
const WAFER: int = 14
const WIRE: int = 15
const CIRCUIT: int = 16
const CONTROL_UNIT: int = 17

const NAMES := {
    AIR: "air",
    BASALT: "basalt",
    IRON: "iron ore",
    ICE: "ice",
    REGOLITH: "regolith",
    INGOT: "iron ingot",
    STEEL: "steel",
    BEAM: "steel beam",
    CONCENTRATE: "iron concentrate",
    FRAME: "machine frame",
    BRICK: "regolith brick",
    COPPER_ORE: "copper ore",
    SILICON_ORE: "silicon ore",
    COPPER_INGOT: "copper ingot",
    WAFER: "silicon wafer",
    WIRE: "copper wire",
    CIRCUIT: "circuit",
    CONTROL_UNIT: "control unit",
}

const COLORS := {
    BASALT: Color(0.45, 0.41, 0.37),
    IRON: Color(0.75, 0.35, 0.20),
    ICE: Color(0.55, 0.80, 0.95),
    REGOLITH: Color(0.58, 0.54, 0.46),
    INGOT: Color(0.82, 0.82, 0.88),
    STEEL: Color(0.62, 0.68, 0.76),
    BEAM: Color(0.45, 0.52, 0.62),
    CONCENTRATE: Color(0.56, 0.34, 0.22),
    FRAME: Color(0.38, 0.50, 0.66),
    BRICK: Color(0.62, 0.50, 0.38),
    COPPER_ORE: Color(0.22, 0.70, 0.48),
    SILICON_ORE: Color(0.82, 0.82, 0.56),
    COPPER_INGOT: Color(0.86, 0.48, 0.22),
    WAFER: Color(0.76, 0.84, 0.92),
    WIRE: Color(0.92, 0.58, 0.26),
    CIRCUIT: Color(0.20, 0.68, 0.36),
    CONTROL_UNIT: Color(0.58, 0.46, 0.88),
}

const DESCRIPTIONS := {
    BASALT: "Inert rock. Worthless to the charter; jettison it to free cargo space.",
    REGOLITH: "Loose surface rock. Worthless to the charter; jettison it to free cargo space.",
    IRON: "Raw ore. Ten iron plus five ice smelts into eight steel; iron alone makes ingots.",
    ICE: "Volatile ice. Used as furnace flux to turn iron into steel.",
    INGOT: "Smelted iron. Sells for 5 cr each.",
    STEEL: "Refined steel. Feed four into a fabricator to make two beams. Sells for 12 cr.",
    BEAM: "Charter cargo. Deliver six at the terminal. Sells for 30 cr.",
    CONCENTRATE: "Crushed iron ore. Ten smelt into fourteen ingots in a furnace, or twelve steel in an arc furnace.",
    FRAME: "A fabricated machine frame. Used by advanced construction and the Cold Forge contract. Sells for 80 cr.",
    BRICK: "Sintered waste rock. Low-value construction stock and ballast. Sells for 2 cr.",
    COPPER_ORE: "Copper-bearing rock. Ten smelt into ten copper ingots.",
    SILICON_ORE: "Silicate ore. Ten smelt into eight silicon wafers.",
    COPPER_INGOT: "Refined copper. Wound into wire for electronics.",
    WAFER: "A doped silicon wafer. Paired with wire to print circuits.",
    WIRE: "Copper conductor. The backbone of every circuit.",
    CIRCUIT: "A printed control board. Feeds sensors and control units.",
    CONTROL_UNIT: "A complete control package. High-value electronics cargo.",
}

# Terminal sell price per unit. Ore is deliberately not sellable raw: the
# charter pays for processed goods, which forces the factory loop.
const SELL_PRICE := {
    INGOT: 5,
    STEEL: 12,
    BEAM: 30,
    CONCENTRATE: 3,
    FRAME: 80,
    BRICK: 2,
    COPPER_INGOT: 8,
    WAFER: 10,
    WIRE: 6,
    CIRCUIT: 25,
    CONTROL_UNIT: 120,
}

static func name_of(mat: int) -> String:
    return NAMES.get(mat, "material %d" % mat)

static func color_of(mat: int) -> Color:
    return COLORS.get(mat, Color(0.6, 0.6, 0.6))

static func sell_price(mat: int) -> int:
    return SELL_PRICE.get(mat, 0)

static func description_of(mat: int) -> String:
    return DESCRIPTIONS.get(mat, "Cargo material.")

static func is_ore(mat: int) -> bool:
    return mat == IRON or mat == ICE or mat == COPPER_ORE or mat == SILICON_ORE
