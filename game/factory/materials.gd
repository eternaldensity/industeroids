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
const NICKEL_ORE: int = 18
const BAUXITE: int = 19
const QUARTZ: int = 20
const CARBON: int = 21
const NICKEL_INGOT: int = 22
const ALUMINUM_INGOT: int = 23
const GLASS: int = 24
const CARBON_POWDER: int = 25
const POLYMER: int = 26
const WATER: int = 27
const OXYGEN: int = 28
const ACID: int = 29
const PLATE: int = 30
const PIPE: int = 31
const ROD: int = 32
const SHEET: int = 33
const GEAR: int = 34
const BEARING: int = 35
const MOTOR: int = 36
const BATTERY: int = 37
const SENSOR: int = 38
const SERVO: int = 39
const COMPUTER: int = 40
const RADIATOR_PANEL: int = 41
const SOLAR_CELL: int = 42
const HEAT_PIPE: int = 43
const TANK: int = 44
const DRILL_HEAD: int = 45
const MINING_HEAD: int = 46
const FABRICATOR_HEAD: int = 47
const SHIP_ENGINE: int = 48
const THRUSTER: int = 49
const AI_CORE: int = 50
const REACTOR_CORE: int = 51

const DRONE_FRAME: int = 52
const DRONE_BRAIN: int = 53
const NAV_COMPUTER: int = 54
const COMMS_ARRAY: int = 55
const SHIELD_EMITTER: int = 56
const DEFENSE_TURRET: int = 57
const HAB_PANEL: int = 58
const MEDBAY_MODULE: int = 59
const SOLAR_ARRAY: int = 60
const FUSION_CORE: int = 61
const QUANTUM_PROCESSOR: int = 62
const ANTIMATTER_CELL: int = 63
const RESEARCH_DATA: int = 64
const SCIENCE_PACK: int = 65

const CERAMIC: int = 66
const INSULATION: int = 67
const LUBRICANT: int = 68
const COOLANT: int = 69
const EXPLOSIVE: int = 70
const PROPELLANT: int = 71
const FUEL_CELL: int = 72
const MAGNET: int = 73
const CAPACITOR: int = 74
const RESISTOR: int = 75
const TRANSISTOR: int = 76
const MICROCHIP: int = 77
const PROCESSOR: int = 78
const MEMORY_MODULE: int = 79
const POWER_REGULATOR: int = 80
const COOLING_TOWER: int = 81
const HEAT_SINK: int = 82
const STRUCTURAL_TRUSS: int = 83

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
    NICKEL_ORE: "nickel ore",
    BAUXITE: "bauxite",
    QUARTZ: "quartz",
    CARBON: "carbon",
    NICKEL_INGOT: "nickel ingot",
    ALUMINUM_INGOT: "aluminum ingot",
    GLASS: "glass",
    CARBON_POWDER: "carbon powder",
    POLYMER: "polymer",
    WATER: "water",
    OXYGEN: "oxygen",
    ACID: "acid",
    PLATE: "steel plate",
    PIPE: "pipe",
    ROD: "rod",
    SHEET: "sheet",
    GEAR: "gear",
    BEARING: "bearing",
    MOTOR: "motor",
    BATTERY: "battery",
    SENSOR: "sensor",
    SERVO: "servo",
    COMPUTER: "computer",
    RADIATOR_PANEL: "radiator panel",
    SOLAR_CELL: "solar cell",
    HEAT_PIPE: "heat pipe",
    TANK: "tank",
    DRILL_HEAD: "drill head",
    MINING_HEAD: "mining head",
    FABRICATOR_HEAD: "fabricator head",
    SHIP_ENGINE: "ship engine",
    THRUSTER: "thruster",
    AI_CORE: "AI core",
    REACTOR_CORE: "reactor core",
    DRONE_FRAME: "drone frame",
    DRONE_BRAIN: "drone brain",
    NAV_COMPUTER: "navigation computer",
    COMMS_ARRAY: "comms array",
    SHIELD_EMITTER: "shield emitter",
    DEFENSE_TURRET: "defense turret",
    HAB_PANEL: "hab panel",
    MEDBAY_MODULE: "medbay module",
    SOLAR_ARRAY: "solar array",
    FUSION_CORE: "fusion core",
    QUANTUM_PROCESSOR: "quantum processor",
    ANTIMATTER_CELL: "antimatter cell",
    RESEARCH_DATA: "research data",
    SCIENCE_PACK: "science pack",
    CERAMIC: "ceramic",
    INSULATION: "insulation",
    LUBRICANT: "lubricant",
    COOLANT: "coolant",
    EXPLOSIVE: "explosive",
    PROPELLANT: "propellant",
    FUEL_CELL: "fuel cell",
    MAGNET: "magnet",
    CAPACITOR: "capacitor",
    RESISTOR: "resistor",
    TRANSISTOR: "transistor",
    MICROCHIP: "microchip",
    PROCESSOR: "processor",
    MEMORY_MODULE: "memory module",
    POWER_REGULATOR: "power regulator",
    COOLING_TOWER: "cooling tower",
    HEAT_SINK: "heat sink",
    STRUCTURAL_TRUSS: "structural truss",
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
    NICKEL_ORE: Color(0.55, 0.58, 0.62),
    BAUXITE: Color(0.78, 0.62, 0.48),
    QUARTZ: Color(0.88, 0.90, 0.96),
    CARBON: Color(0.22, 0.22, 0.24),
    NICKEL_INGOT: Color(0.72, 0.76, 0.80),
    ALUMINUM_INGOT: Color(0.82, 0.85, 0.88),
    GLASS: Color(0.70, 0.85, 0.92),
    CARBON_POWDER: Color(0.18, 0.18, 0.20),
    POLYMER: Color(0.45, 0.55, 0.65),
    WATER: Color(0.25, 0.50, 0.85),
    OXYGEN: Color(0.80, 0.90, 1.00),
    ACID: Color(0.70, 0.85, 0.25),
    PLATE: Color(0.60, 0.66, 0.74),
    PIPE: Color(0.50, 0.56, 0.64),
    ROD: Color(0.55, 0.60, 0.67),
    SHEET: Color(0.64, 0.70, 0.78),
    GEAR: Color(0.48, 0.52, 0.58),
    BEARING: Color(0.66, 0.68, 0.72),
    MOTOR: Color(0.52, 0.44, 0.38),
    BATTERY: Color(0.30, 0.65, 0.40),
    SENSOR: Color(0.35, 0.70, 0.85),
    SERVO: Color(0.60, 0.50, 0.40),
    COMPUTER: Color(0.30, 0.55, 0.75),
    RADIATOR_PANEL: Color(0.70, 0.74, 0.80),
    SOLAR_CELL: Color(0.18, 0.30, 0.55),
    HEAT_PIPE: Color(0.72, 0.55, 0.40),
    TANK: Color(0.55, 0.60, 0.55),
    DRILL_HEAD: Color(0.50, 0.45, 0.40),
    MINING_HEAD: Color(0.55, 0.48, 0.42),
    FABRICATOR_HEAD: Color(0.45, 0.55, 0.65),
    SHIP_ENGINE: Color(0.40, 0.42, 0.48),
    THRUSTER: Color(0.45, 0.47, 0.52),
    AI_CORE: Color(0.60, 0.35, 0.85),
    REACTOR_CORE: Color(0.90, 0.45, 0.20),
    DRONE_FRAME: Color(0.50, 0.58, 0.66),
    DRONE_BRAIN: Color(0.40, 0.70, 0.60),
    NAV_COMPUTER: Color(0.35, 0.55, 0.80),
    COMMS_ARRAY: Color(0.55, 0.75, 0.90),
    SHIELD_EMITTER: Color(0.45, 0.65, 0.95),
    DEFENSE_TURRET: Color(0.60, 0.35, 0.30),
    HAB_PANEL: Color(0.75, 0.72, 0.62),
    MEDBAY_MODULE: Color(0.85, 0.90, 0.92),
    SOLAR_ARRAY: Color(0.20, 0.40, 0.70),
    FUSION_CORE: Color(0.95, 0.60, 0.20),
    QUANTUM_PROCESSOR: Color(0.65, 0.30, 0.90),
    ANTIMATTER_CELL: Color(0.90, 0.25, 0.75),
    RESEARCH_DATA: Color(0.30, 0.80, 0.90),
    SCIENCE_PACK: Color(0.80, 0.90, 0.35),
    CERAMIC: Color(0.78, 0.64, 0.46),
    INSULATION: Color(0.60, 0.66, 0.58),
    LUBRICANT: Color(0.82, 0.72, 0.30),
    COOLANT: Color(0.35, 0.70, 0.85),
    EXPLOSIVE: Color(0.85, 0.35, 0.20),
    PROPELLANT: Color(0.55, 0.45, 0.35),
    FUEL_CELL: Color(0.40, 0.80, 0.45),
    MAGNET: Color(0.55, 0.60, 0.70),
    CAPACITOR: Color(0.45, 0.55, 0.85),
    RESISTOR: Color(0.65, 0.50, 0.40),
    TRANSISTOR: Color(0.40, 0.65, 0.55),
    MICROCHIP: Color(0.25, 0.55, 0.35),
    PROCESSOR: Color(0.55, 0.35, 0.75),
    MEMORY_MODULE: Color(0.45, 0.40, 0.70),
    POWER_REGULATOR: Color(0.60, 0.55, 0.30),
    COOLING_TOWER: Color(0.55, 0.70, 0.75),
    HEAT_SINK: Color(0.70, 0.62, 0.55),
    STRUCTURAL_TRUSS: Color(0.62, 0.58, 0.52),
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
    NICKEL_ORE: "Nickel-bearing rock. Smelts into nickel ingots for alloys.",
    BAUXITE: "Aluminum ore. Refines into aluminum ingots for light structures.",
    QUARTZ: "Crystalline silicate. Melts into glass.",
    CARBON: "Carbon-rich rock. Burns, reduces, and polymerizes.",
    NICKEL_INGOT: "Refined nickel. Used in stainless steel and batteries.",
    ALUMINUM_INGOT: "Light metal. Used in plates, sheets, and tanks.",
    GLASS: "Transparent silicate. Used in sensors and radiators.",
    CARBON_POWDER: "Powdered carbon. Feedstock for polymers and acid.",
    POLYMER: "Synthetic polymer. Used in seals, servos, and insulation.",
    WATER: "Volatile water. Electrolyzes into oxygen and acid.",
    OXYGEN: "Stored oxygen. Life support and oxidizer.",
    ACID: "Industrial acid. Leaches ore and etches circuits.",
    PLATE: "Rolled steel plate. Structural component.",
    PIPE: "Drawn pipe. Fluid and heat transport.",
    ROD: "Drawn rod. Axles and struts.",
    SHEET: "Rolled sheet. Panels and hulls.",
    GEAR: "Cut gear. Motor and drivetrain component.",
    BEARING: "Precision bearing. Rotor and servo component.",
    MOTOR: "Electric motor. Drives belts, rigs, and servos.",
    BATTERY: "Battery cell. Buffers power.",
    SENSOR: "Sensor package. Feeds computers and scanners.",
    SERVO: "Servo actuator. Robotics component.",
    COMPUTER: "Computer board. Controls systems.",
    RADIATOR_PANEL: "Radiator panel. Rejects heat.",
    SOLAR_CELL: "Solar cell. Generates power.",
    HEAT_PIPE: "Heat pipe. Moves heat between systems.",
    TANK: "Pressure tank. Stores fluids and gases.",
    DRILL_HEAD: "Drill head. Hand drill and rig component.",
    MINING_HEAD: "Mining head. Rig component.",
    FABRICATOR_HEAD: "Fabricator head. Assembler component.",
    SHIP_ENGINE: "Ship engine. Main propulsion.",
    THRUSTER: "Maneuvering thruster. RCS component.",
    AI_CORE: "AI core. High-value control system.",
    REACTOR_CORE: "Reactor core. High-energy power system.",
    DRONE_FRAME: "A compact drone chassis. Ready for a brain and power.",
    DRONE_BRAIN: "A drone control brain. Autonomy in a box.",
    NAV_COMPUTER: "Navigation computer. Plots routes and docking burns.",
    COMMS_ARRAY: "Comms array. Long-range telemetry and control.",
    SHIELD_EMITTER: "Shield emitter. Projects a protective field.",
    DEFENSE_TURRET: "Defense turret. Point defense for claims and ships.",
    HAB_PANEL: "Habitat panel. Pressurized crew living space.",
    MEDBAY_MODULE: "Medbay module. Keeps the crew alive.",
    SOLAR_ARRAY: "Solar array. Large-area power generation.",
    FUSION_CORE: "Fusion core. High-energy ship and station power.",
    QUANTUM_PROCESSOR: "Quantum processor. Exotic computation.",
    ANTIMATTER_CELL: "Antimatter cell. The densest power source.",
    RESEARCH_DATA: "Research data. Advances the tech tree.",
    SCIENCE_PACK: "Science pack. Unlocks advanced technologies.",
    CERAMIC: "Fired ceramic. Heat-resistant components.",
    INSULATION: "Insulation. Protects systems from heat and current.",
    LUBRICANT: "Lubricant. Keeps bearings and servos moving.",
    COOLANT: "Coolant. Moves heat out of reactors.",
    EXPLOSIVE: "Explosive charge. Mining and demolition.",
    PROPELLANT: "Propellant. Thruster fuel.",
    FUEL_CELL: "Fuel cell. Compact power.",
    MAGNET: "Magnet. Motors and separators.",
    CAPACITOR: "Capacitor. Power buffering.",
    RESISTOR: "Resistor. Circuit component.",
    TRANSISTOR: "Transistor. Logic component.",
    MICROCHIP: "Microchip. Integrated logic.",
    PROCESSOR: "Processor. Advanced computation.",
    MEMORY_MODULE: "Memory module. Data storage.",
    POWER_REGULATOR: "Power regulator. Stabilizes reactor output.",
    COOLING_TOWER: "Cooling tower. Rejects reactor heat.",
    HEAT_SINK: "Heat sink. Passive thermal mass.",
    STRUCTURAL_TRUSS: "Structural truss. Habitat and ship frames.",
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
    NICKEL_INGOT: 7,
    ALUMINUM_INGOT: 6,
    GLASS: 4,
    CARBON_POWDER: 2,
    POLYMER: 8,
    WATER: 1,
    OXYGEN: 2,
    ACID: 5,
    PLATE: 14,
    PIPE: 12,
    ROD: 12,
    SHEET: 16,
    GEAR: 20,
    BEARING: 18,
    MOTOR: 45,
    BATTERY: 30,
    SENSOR: 35,
    SERVO: 32,
    COMPUTER: 90,
    RADIATOR_PANEL: 40,
    SOLAR_CELL: 55,
    HEAT_PIPE: 25,
    TANK: 60,
    DRILL_HEAD: 70,
    MINING_HEAD: 80,
    FABRICATOR_HEAD: 100,
    SHIP_ENGINE: 260,
    THRUSTER: 120,
    AI_CORE: 320,
    REACTOR_CORE: 400,
    DRONE_FRAME: 140,
    DRONE_BRAIN: 220,
    NAV_COMPUTER: 260,
    COMMS_ARRAY: 300,
    SHIELD_EMITTER: 340,
    DEFENSE_TURRET: 380,
    HAB_PANEL: 90,
    MEDBAY_MODULE: 420,
    SOLAR_ARRAY: 240,
    FUSION_CORE: 900,
    QUANTUM_PROCESSOR: 760,
    ANTIMATTER_CELL: 1200,
    RESEARCH_DATA: 150,
    SCIENCE_PACK: 320,
    CERAMIC: 12,
    INSULATION: 8,
    LUBRICANT: 10,
    COOLANT: 10,
    EXPLOSIVE: 18,
    PROPELLANT: 22,
    FUEL_CELL: 35,
    MAGNET: 25,
    CAPACITOR: 28,
    RESISTOR: 12,
    TRANSISTOR: 20,
    MICROCHIP: 55,
    PROCESSOR: 75,
    MEMORY_MODULE: 60,
    POWER_REGULATOR: 80,
    COOLING_TOWER: 90,
    HEAT_SINK: 40,
    STRUCTURAL_TRUSS: 24,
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
    return mat == IRON or mat == ICE or mat == COPPER_ORE or mat == SILICON_ORE or mat == NICKEL_ORE or mat == BAUXITE or mat == QUARTZ or mat == CARBON
