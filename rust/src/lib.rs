use godot::prelude::*;

struct IndusteroidsExtension;

#[gdextension]
unsafe impl ExtensionLibrary for IndusteroidsExtension {}

#[derive(GodotClass)]
#[class(base=RefCounted)]
struct VoxelMesher {
    base: Base<RefCounted>,
}

#[godot_api]
impl IRefCounted for VoxelMesher {
    fn init(base: Base<RefCounted>) -> Self {
        Self { base }
    }
}

// Face directions: +X, -X, +Y, -Y, +Z, -Z
const DIRS: [(i32, i32, i32); 6] = [
    (1, 0, 0), (-1, 0, 0),
    (0, 1, 0), (0, -1, 0),
    (0, 0, 1), (0, 0, -1),
];

// Vertex offsets for each face (4 corners) in voxel-local space [0,1]
const FACE_VERTS: [[(f32, f32, f32); 4]; 6] = [
    // +X
    [(1.0,0.0,0.0),(1.0,0.0,1.0),(1.0,1.0,1.0),(1.0,1.0,0.0)],
    // -X
    [(0.0,0.0,1.0),(0.0,0.0,0.0),(0.0,1.0,0.0),(0.0,1.0,1.0)],
    // +Y
    [(0.0,1.0,0.0),(1.0,1.0,0.0),(1.0,1.0,1.0),(0.0,1.0,1.0)],
    // -Y
    [(0.0,0.0,1.0),(1.0,0.0,1.0),(1.0,0.0,0.0),(0.0,0.0,0.0)],
    // +Z
    [(1.0,0.0,1.0),(0.0,0.0,1.0),(0.0,1.0,1.0),(1.0,1.0,1.0)],
    // -Z
    [(0.0,0.0,0.0),(1.0,0.0,0.0),(1.0,1.0,0.0),(0.0,1.0,0.0)],
];

const FACE_NORMALS: [(f32, f32, f32); 6] = [
    (1.0,0.0,0.0),(-1.0,0.0,0.0),
    (0.0,1.0,0.0),(0.0,-1.0,0.0),
    (0.0,0.0,1.0),(0.0,0.0,-1.0),
];

#[godot_api]
impl VoxelMesher {
    #[func]
    fn hello(&self) -> GString {
        "Industeroids Rust GDExtension: voxel mesher ready".into()
    }

    #[func]
    fn add(&self, a: i64, b: i64) -> i64 {
        a + b
    }

    /// Build a mesh from a flat voxel array.
    /// voxels: PackedByteArray of size sx*sy*sz, row-major (x + y*sx + z*sx*sy)
    /// Returns a Dictionary with keys "vertices" (PackedVector3Array),
    /// "normals" (PackedVector3Array), "indices" (PackedInt32Array).
    #[func]
    fn build_mesh(&self, voxels: PackedByteArray, sx: i64, sy: i64, sz: i64, voxel_size: f64, origin_x: f64, origin_y: f64, origin_z: f64) -> Dictionary<Variant, Variant> {
        let sx = sx as usize;
        let sy = sy as usize;
        let sz = sz as usize;
        let vs = voxel_size as f32;
        let ox = origin_x as f32;
        let oy = origin_y as f32;
        let oz = origin_z as f32;

        let mut vertices: PackedVector3Array = PackedVector3Array::default();
        let mut normals: PackedVector3Array = PackedVector3Array::default();
        let mut indices: PackedInt32Array = PackedInt32Array::default();

        let get_voxel = |x: i32, y: i32, z: i32| -> u8 {
            if x < 0 || x >= sx as i32 || y < 0 || y >= sy as i32 || z < 0 || z >= sz as i32 {
                return 0; // air
            }
            let idx = (x as usize) + (y as usize) * sx + (z as usize) * sx * sy;
            if idx >= voxels.len() { return 0; }
            voxels[idx]
        };

        let mut vert_count: i32 = 0;

        for z in 0..sz {
            for y in 0..sy {
                for x in 0..sx {
                    let mat = voxels[x + y * sx + z * sx * sy];
                    if mat == 0 { continue; } // air

                    for fi in 0..6 {
                        let (dx, dy, dz) = DIRS[fi];
                        let nx = x as i32 + dx;
                        let ny = y as i32 + dy;
                        let nz = z as i32 + dz;
                        let nmat = get_voxel(nx, ny, nz);
                        if nmat != 0 && nmat == mat {
                            continue; // same material, no face
                        }

                        let (nxn, nyn, nzn) = FACE_NORMALS[fi];
                        let base_idx = vert_count;

                        for vi in 0..4 {
                            let (cx, cy, cz) = FACE_VERTS[fi][vi];
                            let px = (x as f32 + cx) * vs + ox;
                            let py = (y as f32 + cy) * vs + oy;
                            let pz = (z as f32 + cz) * vs + oz;
                            vertices.push(Vector3::new(px, py, pz));
                            normals.push(Vector3::new(nxn, nyn, nzn));
                            vert_count += 1;
                        }

                        indices.push(base_idx);
                        indices.push(base_idx + 1);
                        indices.push(base_idx + 2);
                        indices.push(base_idx);
                        indices.push(base_idx + 2);
                        indices.push(base_idx + 3);
                    }
                }
            }
        }

        let mut result = Dictionary::<Variant, Variant>::new();
        result.set("vertices", &vertices);
        result.set("normals", &normals);
        result.set("indices", &indices);
        result.set("vertex_count", vert_count as i64);
        result
    }
}