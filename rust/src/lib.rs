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
}