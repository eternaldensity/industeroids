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
    return mat == IRON or mat == ICE
