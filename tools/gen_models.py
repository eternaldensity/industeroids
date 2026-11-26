#!/usr/bin/env python3
"""Procedural Blender 5.3 3D asset generator for Industeroids.

Generates low-poly hard-surface industrial .glb models for:
  * First-person multi-tier tool viewmodel (viewmodel_drill.glb)
  * Co-op remote prospector EVA suit & tool (remote_prospector.glb)
  * 12 modular animated machine mechanism toppers (machine_*.glb)

Run with Blender:
  "/mnt/c/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python tools/gen_models.py
"""
from __future__ import annotations

import math
import os
from pathlib import Path

import bpy
import bmesh
from mathutils import Euler, Matrix, Vector


ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "game" / "models"


def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_material(
    name: str,
    color: tuple[float, float, float],
    metallic: float = 0.4,
    roughness: float = 0.55,
    emission: tuple[float, float, float] | None = None,
    emission_strength: float = 0.0,
) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
        if emission is not None and "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = (
                emission[0],
                emission[1],
                emission[2],
                1.0,
            )
            bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def create_empty(name: str, parent: bpy.types.Object | None = None, location=(0.0, 0.0, 0.0)) -> bpy.types.Object:
    obj = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(obj)
    obj.location = Vector(location)
    if parent is not None:
        obj.parent = parent
    return obj


def create_node(name: str, parent: bpy.types.Object | None = None, location=(0.0, 0.0, 0.0)) -> bpy.types.Object:
    mesh = bpy.data.meshes.new(name + "_Mesh")
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.location = Vector(location)
    if parent is not None:
        obj.parent = parent
    return obj


def add_box(
    bm: bmesh.types.BMesh,
    size: tuple[float, float, float],
    center: tuple[float, float, float] = (0.0, 0.0, 0.0),
    rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
    bevel: float = 0.0,
) -> None:
    sx, sy, sz = size
    mat = Euler(tuple(math.radians(a) for a in rot_deg), "XYZ").to_matrix().to_4x4()
    mat.translation = Vector(center)
    scale = Matrix.Diagonal((sx, sy, sz, 1.0))
    res = bmesh.ops.create_cube(bm, size=1.0, matrix=mat @ scale)
    if bevel > 0.0:
        verts = res["verts"]
        edges = list({e for v in verts for e in v.link_edges})
        bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=1, affect="EDGES")


def add_cylinder(
    bm: bmesh.types.BMesh,
    r1: float,
    r2: float,
    depth: float,
    segments: int = 12,
    center: tuple[float, float, float] = (0.0, 0.0, 0.0),
    rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> None:
    mat = Euler(tuple(math.radians(a) for a in rot_deg), "XYZ").to_matrix().to_4x4()
    mat.translation = Vector(center)
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=True,
        segments=segments,
        radius1=r1,
        radius2=r2,
        depth=depth,
        matrix=mat,
    )


def add_sphere(
    bm: bmesh.types.BMesh,
    radius: float,
    segments: int = 12,
    ring_count: int = 8,
    center: tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> None:
    mat = Matrix.Translation(Vector(center))
    bmesh.ops.create_uvsphere(
        bm,
        u_segments=segments,
        v_segments=ring_count,
        radius=radius,
        matrix=mat,
    )


def finalize_mesh(obj: bpy.types.Object, bm: bmesh.types.BMesh, mat: bpy.types.Material) -> None:
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.materials.clear()
    obj.data.materials.append(mat)


def export_glb(filename: str) -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    filepath = OUT_DIR / filename
    bpy.ops.export_scene.gltf(
        filepath=str(filepath),
        export_format="GLB",
        export_yup=True,
        export_apply=True,
    )
    print(f"Exported {filepath.relative_to(ROOT)} ({filepath.stat().st_size} bytes)")


def build_viewmodel_drill() -> None:
    """First-person hand drill, scanner, and hologram projector viewmodel.
    Note: Blender +Y becomes Godot -Z (forward) or Blender -Y/Z depending on Y-up export.
    With export_yup=True:
      Blender X -> Godot X (right)
      Blender Z -> Godot Y (up)
      Blender -Y -> Godot -Z (forward)
    So forward along the tool barrel is Blender +Y (which maps to Godot -Z).
    """
    clear_scene()
    root = create_empty("ViewmodelRoot")

    mat_body = make_material("DrillBody", (0.22, 0.25, 0.29), metallic=0.55, roughness=0.48)
    mat_accent = make_material("DrillAccent", (0.88, 0.56, 0.16), metallic=0.35, roughness=0.42)
    mat_steel = make_material("DrillSteel", (0.68, 0.72, 0.78), metallic=0.82, roughness=0.28)
    mat_tier2 = make_material(
        "Tier2Plasma",
        (0.25, 0.78, 0.96),
        metallic=0.5,
        roughness=0.25,
        emission=(0.20, 0.72, 0.95),
        emission_strength=2.2,
    )
    mat_tier3 = make_material(
        "Tier3Overdrive",
        (0.98, 0.45, 0.15),
        metallic=0.6,
        roughness=0.22,
        emission=(1.0, 0.48, 0.12),
        emission_strength=2.8,
    )
    mat_scan = make_material(
        "ScannerMat",
        (0.25, 0.90, 0.75),
        metallic=0.45,
        roughness=0.30,
        emission=(0.20, 0.88, 0.70),
        emission_strength=1.8,
    )
    mat_proj = make_material(
        "ProjectorMat",
        (0.30, 0.95, 0.45),
        metallic=0.4,
        roughness=0.28,
        emission=(0.25, 0.95, 0.40),
        emission_strength=2.2,
    )

    # 1. Body chassis
    body = create_node("Body", root)
    bm = bmesh.new()
    add_box(bm, (0.14, 0.36, 0.14), center=(0.0, 0.04, 0.0), bevel=0.015)
    # Rear battery pack & top rail
    add_box(bm, (0.16, 0.14, 0.16), center=(0.0, -0.17, -0.01), bevel=0.012)
    add_box(bm, (0.07, 0.30, 0.035), center=(0.0, 0.04, 0.088), bevel=0.006)
    # Ergonomic lower grip & trigger guard
    add_box(bm, (0.06, 0.08, 0.16), center=(0.0, -0.06, -0.12), rot_deg=(-18.0, 0.0, 0.0), bevel=0.008)
    add_box(bm, (0.05, 0.12, 0.025), center=(0.0, 0.02, -0.15), bevel=0.004)
    # Side cooling ribs
    for i in range(4):
        y = -0.04 + i * 0.055
        add_box(bm, (0.165, 0.022, 0.09), center=(0.0, y, 0.0), bevel=0.003)
    finalize_mesh(body, bm, mat_body)

    # Jacket / hazard shroud
    shroud = create_node("Shroud", body)
    bm = bmesh.new()
    add_box(bm, (0.152, 0.16, 0.085), center=(0.0, 0.12, 0.025), bevel=0.01)
    add_cylinder(bm, 0.068, 0.062, 0.10, segments=12, center=(0.0, 0.24, 0.0), rot_deg=(-90.0, 0.0, 0.0))
    finalize_mesh(shroud, bm, mat_accent)

    # 2. Counter-rotating Chuck collar
    chuck = create_node("Chuck", root, location=(0.0, 0.30, 0.0))
    bm = bmesh.new()
    add_cylinder(bm, 0.058, 0.048, 0.09, segments=10, center=(0.0, 0.0, 0.0), rot_deg=(-90.0, 0.0, 0.0))
    for i in range(4):
        ang = i * (math.pi * 0.5)
        cx = math.cos(ang) * 0.048
        cz = math.sin(ang) * 0.048
        add_box(bm, (0.022, 0.075, 0.022), center=(cx, 0.01, cz), bevel=0.003)
    finalize_mesh(chuck, bm, mat_body)

    # 3. Spinning Auger Drill Bit
    bit = create_node("Bit", root, location=(0.0, 0.35, 0.0))
    bm = bmesh.new()
    add_cylinder(bm, 0.042, 0.008, 0.24, segments=8, center=(0.0, 0.12, 0.0), rot_deg=(-90.0, 0.0, 0.0))
    # Helical cutter collars along the bit
    for i in range(4):
        t = i / 4.0
        r = 0.040 * (1.0 - t * 0.65)
        y = 0.04 + i * 0.048
        add_box(bm, (r * 2.3, 0.016, r * 0.65), center=(0.0, y, 0.0), rot_deg=(0.0, i * 40.0, 0.0))
    finalize_mesh(bit, bm, mat_steel)

    # 4. Tier Mk II lateral plasma coils
    tier2 = create_node("TierMk2", root)
    bm = bmesh.new()
    for sx in (-1.0, 1.0):
        add_cylinder(bm, 0.022, 0.018, 0.26, segments=10, center=(sx * 0.095, 0.10, -0.01), rot_deg=(-90.0, 0.0, 0.0))
        for j in range(3):
            add_cylinder(bm, 0.028, 0.028, 0.018, segments=10, center=(sx * 0.095, 0.03 + j * 0.07, -0.01), rot_deg=(-90.0, 0.0, 0.0))
    finalize_mesh(tier2, bm, mat_tier2)

    # 5. Tier Mk III dorsal overdrive rails & prongs
    tier3 = create_node("TierMk3", root)
    bm = bmesh.new()
    add_box(bm, (0.09, 0.28, 0.028), center=(0.0, 0.14, 0.105), bevel=0.004)
    for sx in (-1.0, 0.0, 1.0):
        add_box(bm, (0.016, 0.14, 0.018), center=(sx * 0.045, 0.30, 0.075), bevel=0.002)
    finalize_mesh(tier3, bm, mat_tier3)

    # 6. Foldable Scanner Dish Arm (left side)
    scanner = create_node("ScannerArm", root, location=(-0.095, 0.14, 0.04))
    bm = bmesh.new()
    add_box(bm, (0.06, 0.03, 0.03), center=(-0.03, 0.0, 0.0))
    add_cylinder(bm, 0.055, 0.018, 0.03, segments=12, center=(-0.06, 0.02, 0.0), rot_deg=(-90.0, 0.0, 0.0))
    add_sphere(bm, 0.016, segments=8, ring_count=6, center=(-0.06, 0.045, 0.0))
    finalize_mesh(scanner, bm, mat_scan)

    # 7. Build Hologram Projector Head (top-front emitter)
    proj = create_node("ProjectorHead", root, location=(0.0, 0.24, 0.085))
    bm = bmesh.new()
    add_cylinder(bm, 0.028, 0.036, 0.05, segments=10, center=(0.0, 0.02, 0.0), rot_deg=(-90.0, 0.0, 0.0))
    for i in range(4):
        ang = i * (math.pi * 0.5) + math.pi * 0.25
        add_box(bm, (0.012, 0.045, 0.012), center=(math.cos(ang) * 0.034, 0.045, math.sin(ang) * 0.034))
    finalize_mesh(proj, bm, mat_proj)

    export_glb("viewmodel_drill.glb")


def build_remote_prospector() -> None:
    """Articulated EVA prospector suit for remote co-op players."""
    clear_scene()
    root = create_empty("ProspectorRoot")

    mat_suit = make_material("SuitArmor", (0.34, 0.58, 0.78), metallic=0.35, roughness=0.50)
    mat_dark = make_material("SuitJoints", (0.18, 0.20, 0.24), metallic=0.5, roughness=0.6)
    mat_visor = make_material(
        "SuitVisor",
        (0.95, 0.72, 0.20),
        metallic=0.85,
        roughness=0.18,
        emission=(0.45, 0.32, 0.08),
        emission_strength=0.6,
    )
    mat_pack = make_material("SuitPack", (0.28, 0.32, 0.38), metallic=0.6, roughness=0.45)

    # Torso + backpack (origin at feet z=0, height ~1.8m)
    torso = create_node("Torso", root, location=(0.0, 0.0, 1.05))
    bm = bmesh.new()
    add_box(bm, (0.46, 0.28, 0.56), center=(0.0, 0.0, 0.0), bevel=0.04)
    # Backpack
    add_box(bm, (0.38, 0.22, 0.48), center=(0.0, -0.22, 0.04), bevel=0.03)
    for sx in (-0.12, 0.12):
        add_cylinder(bm, 0.055, 0.075, 0.14, segments=10, center=(sx, -0.28, -0.22))
    finalize_mesh(torso, bm, mat_suit)

    # Helmet + Visor
    helmet = create_node("Helmet", torso, location=(0.0, 0.0, 0.44))
    bm = bmesh.new()
    add_box(bm, (0.32, 0.34, 0.32), center=(0.0, 0.0, 0.0), bevel=0.06)
    finalize_mesh(helmet, bm, mat_suit)

    visor = create_node("Visor", helmet, location=(0.0, 0.15, 0.02))
    bm = bmesh.new()
    add_box(bm, (0.26, 0.08, 0.16), center=(0.0, 0.0, 0.0), bevel=0.02)
    finalize_mesh(visor, bm, mat_visor)

    # Arms
    for side, sx in (("LeftArm", -0.31), ("RightArm", 0.31)):
        arm = create_node(side, torso, location=(sx, 0.0, 0.18))
        bm = bmesh.new()
        add_box(bm, (0.14, 0.14, 0.52), center=(0.0, 0.0, -0.20), bevel=0.025)
        if side == "RightArm":
            # Hand drill attached to right forearm
            add_box(bm, (0.10, 0.28, 0.10), center=(0.0, 0.16, -0.40), bevel=0.01)
            add_cylinder(bm, 0.035, 0.008, 0.20, segments=8, center=(0.0, 0.36, -0.40), rot_deg=(-90.0, 0.0, 0.0))
        finalize_mesh(arm, bm, mat_pack if side == "RightArm" else mat_suit)

    # Legs
    for side, sx in (("LeftLeg", -0.14), ("RightLeg", 0.14)):
        leg = create_node(side, root, location=(sx, 0.0, 0.74))
        bm = bmesh.new()
        add_box(bm, (0.17, 0.18, 0.72), center=(0.0, 0.0, -0.36), bevel=0.025)
        add_box(bm, (0.19, 0.26, 0.12), center=(0.0, 0.04, -0.68), bevel=0.015)
        finalize_mesh(leg, bm, mat_dark)

    export_glb("remote_prospector.glb")


def build_machine_models() -> None:
    """Build 12 modular machine mechanism toppers in game/models/."""
    mat_dark = make_material("IndDark", (0.18, 0.20, 0.23), metallic=0.65, roughness=0.50)
    mat_steel = make_material("IndSteel", (0.64, 0.68, 0.74), metallic=0.80, roughness=0.32)
    mat_copper = make_material("IndCopper", (0.85, 0.48, 0.22), metallic=0.78, roughness=0.35)
    mat_glow_orange = make_material(
        "IndGlowOrange", (1.0, 0.48, 0.14), metallic=0.2, roughness=0.25, emission=(1.0, 0.45, 0.12), emission_strength=2.4
    )
    mat_glow_cyan = make_material(
        "IndGlowCyan", (0.22, 0.85, 0.98), metallic=0.2, roughness=0.22, emission=(0.20, 0.82, 0.96), emission_strength=2.4
    )
    mat_glow_violet = make_material(
        "IndGlowViolet", (0.72, 0.32, 0.96), metallic=0.25, roughness=0.22, emission=(0.68, 0.28, 0.95), emission_strength=2.6
    )
    mat_solar = make_material("IndSolar", (0.12, 0.26, 0.58), metallic=0.75, roughness=0.22)

    # 1. Crusher dual toothed drums
    clear_scene()
    root = create_empty("CrusherTopper")
    frame = create_node("Frame", root)
    bm = bmesh.new()
    for sx in (-0.68, 0.68):
        add_box(bm, (0.14, 1.15, 0.44), center=(sx, 0.0, 0.22), bevel=0.02)
    for sy in (-0.52, 0.52):
        add_box(bm, (1.42, 0.12, 0.40), center=(0.0, sy, 0.22), bevel=0.015)
    finalize_mesh(frame, bm, make_material("M1", (0.20, 0.22, 0.25), 0.65, 0.5))

    for name, sy in (("Rotor", -0.22), ("SecondaryRotor", 0.22)):
        r = create_node(name, root, location=(0.0, sy, 0.22))
        bm = bmesh.new()
        add_cylinder(bm, 0.20, 0.20, 1.16, segments=12, rot_deg=(0.0, 90.0, 0.0))
        for i in range(6):
            ang = i * (math.pi / 3.0)
            add_box(bm, (1.05, 0.06, 0.46), rot_deg=(math.degrees(ang), 0.0, 0.0))
        finalize_mesh(r, bm, make_material("M2_" + name, (0.66, 0.70, 0.76), 0.8, 0.32))
    export_glb("machine_rotor_crusher.glb")

    # 2. Arc / Refinery dome & electrodes
    clear_scene()
    root = create_empty("ArcTopper")
    hood = create_node("Frame", root)
    bm = bmesh.new()
    add_cylinder(bm, 0.78, 0.56, 0.42, segments=14, center=(0.0, 0.0, 0.21))
    for i in range(3):
        ang = i * (2.0 * math.pi / 3.0)
        add_cylinder(
            bm,
            0.09,
            0.07,
            0.70,
            segments=10,
            center=(math.cos(ang) * 0.32, math.sin(ang) * 0.32, 0.52),
        )
    finalize_mesh(hood, bm, make_material("ArcM", (0.26, 0.24, 0.23), 0.6, 0.5))
    core = create_node("Reciprocator", root, location=(0.0, 0.0, 0.46))
    bm = bmesh.new()
    add_cylinder(bm, 0.42, 0.42, 0.14, segments=12)
    finalize_mesh(core, bm, make_material("ArcGlow", (1.0, 0.46, 0.12), 0.2, 0.25, (1.0, 0.44, 0.1), 2.4))
    export_glb("machine_arc_hood.glb")

    # 3. Centrifuge / Magnetic Separator drum
    clear_scene()
    root = create_empty("CentrifugeTopper")
    cage = create_node("Frame", root)
    bm = bmesh.new()
    for i in range(4):
        ang = i * (math.pi * 0.5) + math.pi * 0.25
        add_box(bm, (0.10, 0.10, 0.72), center=(math.cos(ang) * 0.58, math.sin(ang) * 0.58, 0.36))
    add_cylinder(bm, 0.64, 0.64, 0.08, segments=16, center=(0.0, 0.0, 0.72))
    finalize_mesh(cage, bm, make_material("CentFrame", (0.22, 0.26, 0.32), 0.65, 0.45))

    drum = create_node("Rotor", root, location=(0.0, 0.0, 0.36))
    bm = bmesh.new()
    add_cylinder(bm, 0.48, 0.48, 0.56, segments=14)
    for i in range(6):
        add_box(bm, (1.04, 0.08, 0.50), rot_deg=(0.0, 0.0, i * 30.0))
    finalize_mesh(drum, bm, make_material("CentDrum", (0.72, 0.76, 0.82), 0.82, 0.28))
    export_glb("machine_centrifuge_drum.glb")

    # 4. Chemical / Electrolysis / Leach Column
    clear_scene()
    root = create_empty("ChemTopper")
    col = create_node("Frame", root)
    bm = bmesh.new()
    add_cylinder(bm, 0.42, 0.42, 0.92, segments=14, center=(-0.26, 0.0, 0.46))
    add_cylinder(bm, 0.26, 0.26, 0.74, segments=12, center=(0.38, -0.22, 0.37))
    add_box(bm, (0.64, 0.10, 0.10), center=(0.06, -0.11, 0.62))
    finalize_mesh(col, bm, make_material("ChemCol", (0.34, 0.48, 0.56), 0.55, 0.40))

    imp = create_node("Rotor", root, location=(-0.26, 0.0, 0.95))
    bm = bmesh.new()
    add_cylinder(bm, 0.28, 0.28, 0.08, segments=10)
    add_box(bm, (0.68, 0.08, 0.06))
    add_box(bm, (0.08, 0.68, 0.06))
    finalize_mesh(imp, bm, make_material("ChemRotor", (0.25, 0.85, 0.72), 0.5, 0.3, (0.2, 0.82, 0.68), 1.6))
    export_glb("machine_chem_column.glb")

    # 5. Roller / Drawer / Wire Mill stand
    clear_scene()
    root = create_empty("RollerTopper")
    stand = create_node("Frame", root)
    bm = bmesh.new()
    for sx in (-0.64, 0.64):
        add_box(bm, (0.14, 0.36, 0.76), center=(sx, 0.0, 0.38), bevel=0.015)
    add_box(bm, (1.42, 0.24, 0.12), center=(0.0, 0.0, 0.76), bevel=0.015)
    finalize_mesh(stand, bm, make_material("RollStand", (0.24, 0.27, 0.32), 0.7, 0.45))

    r1 = create_node("Rotor", root, location=(0.0, 0.0, 0.50))
    bm = bmesh.new()
    add_cylinder(bm, 0.15, 0.15, 1.14, segments=14, rot_deg=(0.0, 90.0, 0.0))
    add_box(bm, (1.18, 0.34, 0.06))
    finalize_mesh(r1, bm, make_material("Roll1", (0.78, 0.62, 0.34), 0.82, 0.28))

    r2 = create_node("SecondaryRotor", root, location=(0.0, 0.0, 0.22))
    bm = bmesh.new()
    add_cylinder(bm, 0.15, 0.15, 1.14, segments=14, rot_deg=(0.0, 90.0, 0.0))
    add_box(bm, (1.18, 0.06, 0.34))
    finalize_mesh(r2, bm, make_material("Roll2", (0.68, 0.72, 0.78), 0.82, 0.28))
    export_glb("machine_roller_mill.glb")

    # 6. Robotic Gantry & Assembler Arm
    clear_scene()
    root = create_empty("GantryTopper")
    bridge = create_node("Frame", root)
    bm = bmesh.new()
    for sx in (-0.74, 0.74):
        add_box(bm, (0.12, 1.24, 0.64), center=(sx, 0.0, 0.32), bevel=0.015)
    add_box(bm, (1.58, 0.18, 0.14), center=(0.0, 0.0, 0.62), bevel=0.015)
    finalize_mesh(bridge, bm, make_material("GantryFrame", (0.22, 0.26, 0.32), 0.65, 0.48))

    arm = create_node("Oscillator", root, location=(0.0, 0.0, 0.62))
    bm = bmesh.new()
    add_box(bm, (0.28, 0.28, 0.22), center=(0.0, 0.0, 0.06), bevel=0.015)
    add_cylinder(bm, 0.08, 0.05, 0.42, segments=10, center=(0.0, 0.0, -0.22))
    finalize_mesh(arm, bm, make_material("GantryArm", (0.88, 0.64, 0.18), 0.6, 0.38))

    head = create_node("Rotor", arm, location=(0.0, 0.0, -0.42))
    bm = bmesh.new()
    add_cylinder(bm, 0.16, 0.12, 0.10, segments=10)
    add_box(bm, (0.36, 0.06, 0.06))
    add_box(bm, (0.06, 0.36, 0.06))
    finalize_mesh(head, bm, make_material("GantryHead", (0.25, 0.90, 0.68), 0.4, 0.25, (0.2, 0.88, 0.62), 2.0))
    export_glb("machine_gantry_arm.glb")

    # 7. Hydraulic Press / Sinter / Heat-pipe Ram
    clear_scene()
    root = create_empty("PressTopper")
    frame = create_node("Frame", root)
    bm = bmesh.new()
    for sx in (-0.56, 0.56):
        for sy in (-0.42, 0.42):
            add_cylinder(bm, 0.07, 0.07, 0.88, segments=10, center=(sx, sy, 0.44))
    add_box(bm, (1.30, 1.02, 0.16), center=(0.0, 0.0, 0.88), bevel=0.02)
    finalize_mesh(frame, bm, make_material("PressFrame", (0.26, 0.25, 0.28), 0.7, 0.45))

    ram = create_node("Reciprocator", root, location=(0.0, 0.0, 0.56))
    bm = bmesh.new()
    add_cylinder(bm, 0.18, 0.18, 0.48, segments=12, center=(0.0, 0.0, 0.14))
    add_box(bm, (0.86, 0.68, 0.14), center=(0.0, 0.0, -0.10), bevel=0.015)
    finalize_mesh(ram, bm, make_material("PressRam", (0.76, 0.52, 0.24), 0.65, 0.38))
    export_glb("machine_press_ram.glb")

    # 8. Comms / Nav / Sensor Parabolic Radar Dish
    clear_scene()
    root = create_empty("RadarTopper")
    base = create_node("Frame", root)
    bm = bmesh.new()
    add_cylinder(bm, 0.32, 0.22, 0.36, segments=12, center=(0.0, 0.0, 0.18))
    finalize_mesh(base, bm, make_material("RadarBase", (0.24, 0.28, 0.34), 0.65, 0.48))

    dish = create_node("Rotor", root, location=(0.0, 0.0, 0.44))
    bm = bmesh.new()
    add_cylinder(bm, 0.68, 0.16, 0.26, segments=16, center=(0.0, 0.0, 0.14), rot_deg=(32.0, 0.0, 0.0))
    add_cylinder(bm, 0.04, 0.02, 0.48, segments=8, center=(0.0, -0.18, 0.34), rot_deg=(32.0, 0.0, 0.0))
    add_sphere(bm, 0.07, segments=10, ring_count=8, center=(0.0, -0.28, 0.50))
    finalize_mesh(dish, bm, make_material("RadarDish", (0.74, 0.82, 0.92), 0.72, 0.32))
    export_glb("machine_radar_dish.glb")

    # 9. Defense Turret / Shield Projector Head
    clear_scene()
    root = create_empty("TurretTopper")
    mount = create_node("Frame", root)
    bm = bmesh.new()
    add_cylinder(bm, 0.58, 0.50, 0.24, segments=14, center=(0.0, 0.0, 0.12))
    finalize_mesh(mount, bm, make_material("TurretMount", (0.22, 0.20, 0.22), 0.7, 0.48))

    turret = create_node("Oscillator", root, location=(0.0, 0.0, 0.36))
    bm = bmesh.new()
    add_box(bm, (0.68, 0.74, 0.38), center=(0.0, -0.06, 0.10), bevel=0.04)
    for sx in (-0.18, 0.18):
        add_cylinder(bm, 0.065, 0.055, 0.78, segments=10, center=(sx, 0.52, 0.12), rot_deg=(-90.0, 0.0, 0.0))
    finalize_mesh(turret, bm, make_material("TurretHead", (0.58, 0.34, 0.30), 0.65, 0.42))
    export_glb("machine_turret_head.glb")

    # 10. Solar Array / Radiator Tracking Wings
    clear_scene()
    root = create_empty("SolarTopper")
    mast = create_node("Frame", root)
    bm = bmesh.new()
    add_cylinder(bm, 0.14, 0.12, 0.62, segments=10, center=(0.0, 0.0, 0.31))
    finalize_mesh(mast, bm, make_material("SolarMast", (0.30, 0.34, 0.40), 0.7, 0.45))

    wings = create_node("Oscillator", root, location=(0.0, 0.0, 0.62))
    bm = bmesh.new()
    add_box(bm, (1.88, 0.82, 0.06), center=(0.0, 0.0, 0.06), rot_deg=(24.0, 0.0, 0.0), bevel=0.01)
    finalize_mesh(wings, bm, make_material("SolarWing", (0.14, 0.32, 0.68), 0.78, 0.22))
    export_glb("machine_solar_wing.glb")

    # 11. Reactor / Fusion / Quantum / Antimatter Core
    clear_scene()
    root = create_empty("ReactorTopper")
    cframe = create_node("Frame", root)
    bm = bmesh.new()
    for i in range(4):
        ang = i * (math.pi * 0.5)
        add_box(bm, (0.12, 0.16, 0.86), center=(math.cos(ang) * 0.62, math.sin(ang) * 0.62, 0.43), rot_deg=(0.0, 0.0, math.degrees(ang)))
    finalize_mesh(cframe, bm, make_material("CoreFrame", (0.22, 0.24, 0.28), 0.75, 0.4))

    ring = create_node("Rotor", root, location=(0.0, 0.0, 0.46))
    bm = bmesh.new()
    for i in range(8):
        ang = i * (math.pi * 0.25)
        add_box(bm, (0.14, 0.38, 0.14), center=(math.cos(ang) * 0.46, math.sin(ang) * 0.46, 0.0), rot_deg=(0.0, 0.0, math.degrees(ang)))
    finalize_mesh(ring, bm, make_material("CoreRing", (0.85, 0.52, 0.20), 0.7, 0.3, (0.95, 0.48, 0.14), 1.8))

    orb = create_node("SecondaryRotor", root, location=(0.0, 0.0, 0.46))
    bm = bmesh.new()
    add_sphere(bm, 0.26, segments=14, ring_count=10)
    finalize_mesh(orb, bm, make_material("CoreOrb", (0.45, 0.82, 1.0), 0.2, 0.15, (0.38, 0.78, 1.0), 3.2))
    export_glb("machine_reactor_core.glb")

    # 12. Drone Pad / Shipyard / Station Beacon
    clear_scene()
    root = create_empty("DronePadTopper")
    pad = create_node("Frame", root)
    bm = bmesh.new()
    add_cylinder(bm, 0.86, 0.92, 0.14, segments=8, center=(0.0, 0.0, 0.07))
    for sx in (-0.68, 0.68):
        add_box(bm, (0.12, 0.84, 0.10), center=(sx, 0.0, 0.18))
    finalize_mesh(pad, bm, make_material("PadBase", (0.26, 0.30, 0.36), 0.65, 0.48))

    beacon = create_node("Rotor", root, location=(0.0, -0.68, 0.32))
    bm = bmesh.new()
    add_box(bm, (0.34, 0.14, 0.18), bevel=0.015)
    finalize_mesh(beacon, bm, make_material("PadBeacon", (0.32, 0.95, 0.75), 0.4, 0.25, (0.25, 0.92, 0.7), 2.2))
    export_glb("machine_drone_pad.glb")


def main() -> None:
    build_viewmodel_drill()
    build_remote_prospector()
    build_machine_models()
    print("Blender model generation complete.")


if __name__ == "__main__":
    main()
