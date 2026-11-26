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

// Face directions: 0=+X, 1=-X, 2=+Y, 3=-Y, 4=+Z, 5=-Z
// For each face direction, we need:
//   - face_axis: the axis perpendicular to the face (0=X, 1=Y, 2=Z)
//   - perp1, perp2: the two perpendicular axes
//   - neighbor_offset: +1 or -1 along face_axis
//   - slice_count: number of slices along face_axis
//   - slice_dim: dimensions of each slice (perp1, perp2)

fn face_axis(d: usize) -> usize { d / 2 }
fn face_positive(d: usize) -> bool { d % 2 == 0 }
fn perp_axes(d: usize) -> (usize, usize) {
    match d / 2 {
        0 => (1, 2), // X face -> Y, Z
        1 => (0, 2), // Y face -> X, Z
        2 => (0, 1), // Z face -> X, Y
        _ => (0, 1),
    }
}

fn get_voxel_flat(voxels: &[u8], x: i32, y: i32, z: i32, sx: usize, sy: usize, sz: usize) -> u8 {
    if x < 0 || x >= sx as i32 || y < 0 || y >= sy as i32 || z < 0 || z >= sz as i32 {
        return 0;
    }
    let idx = (x as usize) + (y as usize) * sx + (z as usize) * sx * sy;
    if idx >= voxels.len() { return 0; }
    voxels[idx]
}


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

    /// Greedy mesh builder. Returns Dictionary with "vertices", "normals", "indices".
    #[func]
    fn build_mesh(&self, voxels: PackedByteArray, sx: i64, sy: i64, sz: i64, voxel_size: f64, origin_x: f64, origin_y: f64, origin_z: f64) -> Dictionary<Variant, Variant> {
        let sx = sx as usize;
        let sy = sy as usize;
        let sz = sz as usize;
        let vs = voxel_size as f32;
        let ox = origin_x as f32;
        let oy = origin_y as f32;
        let oz = origin_z as f32;
        let dims = [sx, sy, sz];

        let mut vertices: PackedVector3Array = PackedVector3Array::default();
        let mut normals: PackedVector3Array = PackedVector3Array::default();
        let mut indices: PackedInt32Array = PackedInt32Array::default();
        let mut colors: PackedColorArray = PackedColorArray::default();
        let mut vert_count: i32 = 0;

        // Process each of 6 face directions
        for d in 0..6usize {
            let fa = face_axis(d);
            let positive = face_positive(d);
            let (pa1, pa2) = perp_axes(d);
            let slice_count = dims[fa];
            let u_dim = dims[pa1];
            let v_dim = dims[pa2];

            // Neighbor offset along face axis
            let neighbor_offset: i32 = if positive { 1 } else { -1 };

            for s in 0..slice_count {
                // Build 2D mask: (u, v) -> material (0 = air/no face)
                let mut mask = vec![0u8; u_dim * v_dim];
                let mut covered = vec![false; u_dim * v_dim];

                for v in 0..v_dim {
                    for u in 0..u_dim {
                        // Get voxel at (slice, u, v) mapped to (x, y, z)
                        let mut coords = [0i32; 3];
                        coords[fa] = s as i32;
                        coords[pa1] = u as i32;
                        coords[pa2] = v as i32;
                        let (x, y, z) = (coords[0], coords[1], coords[2]);

                        let mat = get_voxel_flat(voxels.as_slice(), x, y, z, sx, sy, sz);
                        if mat == 0 { continue; }

                        // Check neighbor along face normal
                        let mut ncoords = coords;
                        ncoords[fa] = coords[fa] + neighbor_offset;
                        let nmat = get_voxel_flat(voxels.as_slice(), ncoords[0], ncoords[1], ncoords[2], sx, sy, sz);
                        if nmat != 0 {
                            continue; // solid neighbor: face is fully covered
                        }

                        mask[u + v * u_dim] = mat;
                    }
                }

                // Greedy merge
                for v in 0..v_dim {
                    for u in 0..u_dim {
                        let idx = u + v * u_dim;
                        if mask[idx] == 0 || covered[idx] {
                            continue;
                        }
                        let mat = mask[idx];

                        // Determine width
                        let mut w: usize = 1;
                        while u + w < u_dim {
                            let wi = u + w + v * u_dim;
                            if mask[wi] != mat || covered[wi] {
                                break;
                            }
                            w += 1;
                        }

                        // Determine height
                        let mut h: usize = 1;
                        'height_loop: while v + h < v_dim {
                            for k in 0..w {
                                let ci = (u + k) + (v + h) * u_dim;
                                if mask[ci] != mat || covered[ci] {
                                    break 'height_loop;
                                }
                            }
                            h += 1;
                        }

                        // Mark covered
                        for dy in 0..h {
                            for dx in 0..w {
                                covered[(u + dx) + (v + dy) * u_dim] = true;
                            }
                        }

                        // Add quad
                        // The face is at slice s (or s+1 for positive direction)
                        let slice_pos = if positive { s + 1 } else { s };
                        let (nxn, nyn, nzn) = match d {
                            0 => (1.0f32, 0.0, 0.0),
                            1 => (-1.0f32, 0.0, 0.0),
                            2 => (0.0, 1.0f32, 0.0),
                            3 => (0.0, -1.0f32, 0.0),
                            4 => (0.0, 0.0, 1.0f32),
                            5 => (0.0, 0.0, -1.0f32),
                            _ => (0.0, 0.0, 0.0),
                        };

                        // Map (slice_pos, u, v) and (u+w, v+h) to 3D coords
                        // u spans perp1, v spans perp2
                        // We need to generate 4 vertices for the rectangle

                        // Corner (u, v) in perp coords
                        let mut c0 = [0i32; 3];
                        c0[fa] = slice_pos as i32;
                        c0[pa1] = u as i32;
                        c0[pa2] = v as i32;

                        let mut c1 = [0i32; 3];
                        c1[fa] = slice_pos as i32;
                        c1[pa1] = (u + w) as i32;
                        c1[pa2] = v as i32;

                        let mut c2 = [0i32; 3];
                        c2[fa] = slice_pos as i32;
                        c2[pa1] = (u + w) as i32;
                        c2[pa2] = (v + h) as i32;

                        let mut c3 = [0i32; 3];
                        c3[fa] = slice_pos as i32;
                        c3[pa1] = u as i32;
                        c3[pa2] = (v + h) as i32;

                        // Winding: base order for positive faces is CCW.
                        // Reverse for negative faces. Y-axis faces are left-handed
                        // in (perp1, perp2, face_axis), so flip them too.
                        let mut corners = if positive {
                            [c0, c1, c2, c3]
                        } else {
                            [c0, c3, c2, c1]
                        };
                        if fa == 1 {
                            corners = [corners[0], corners[3], corners[2], corners[1]];
                        }

                        let base_idx = vert_count;
                        let col = match mat {
                            1 => Color::from_rgb(0.42, 0.36, 0.30), // basalt
                            2 => Color::from_rgb(0.70, 0.32, 0.20), // iron ore
                            3 => Color::from_rgb(0.55, 0.75, 0.88), // ice
                            4 => Color::from_rgb(0.52, 0.48, 0.42), // regolith
                            11 => Color::from_rgb(0.22, 0.70, 0.48), // copper ore
                            12 => Color::from_rgb(0.82, 0.82, 0.56), // silicon ore
                            18 => Color::from_rgb(0.55, 0.58, 0.62), // nickel ore
                            19 => Color::from_rgb(0.78, 0.62, 0.48), // bauxite
                            20 => Color::from_rgb(0.88, 0.90, 0.96), // quartz
                            21 => Color::from_rgb(0.22, 0.22, 0.24), // carbon
                            _ => Color::from_rgb(0.45, 0.38, 0.32),
                        };
                        for ci in 0..4 {
                            let (cx, cy, cz) = (corners[ci][0], corners[ci][1], corners[ci][2]);
                            let px = cx as f32 * vs + ox;
                            let py = cy as f32 * vs + oy;
                            let pz = cz as f32 * vs + oz;
                            vertices.push(Vector3::new(px, py, pz));
                            normals.push(Vector3::new(nxn, nyn, nzn));
                            colors.push(col);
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
    result.set("colors", &colors);
    result.set("vertex_count", vert_count as i64);
    result
}
}
