class_name Kit
extends RefCounted
## Склеивает простые фигуры в одну сетку с цветом вершин: одна модель — один-два вызова отрисовки.

var _st := {}

func add(mesh: PrimitiveMesh, at: Vector3, color: Color, rot := Vector3.ZERO, glow := false) -> void:
	if not _st.has(glow):
		_st[glow] = SurfaceTool.new()
		_st[glow].begin(Mesh.PRIMITIVE_TRIANGLES)
	var t := Transform3D(Basis.from_euler(rot), at)
	var a := mesh.get_mesh_arrays()
	var s: SurfaceTool = _st[glow]
	for i: int in a[Mesh.ARRAY_INDEX]:
		s.set_color(color)
		s.set_normal(t.basis * a[Mesh.ARRAY_NORMAL][i])
		s.add_vertex(t * a[Mesh.ARRAY_VERTEX][i])

func done() -> ArrayMesh:
	var m := ArrayMesh.new()
	for glow: bool in _st:
		_st[glow].index()
		_st[glow].commit(m)
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = 0.55
		if glow: mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.surface_set_material(m.get_surface_count() - 1, mat)
	return m

static func box(x: float, y: float, z: float) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = Vector3(x, y, z)
	return m

static func cone(bottom: float, top: float, h: float, sides := 8) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.bottom_radius = bottom; m.top_radius = top; m.height = h; m.radial_segments = sides; m.rings = 1
	return m

static func ball(r: float, h := 0.0, sides := 10) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r; m.height = h if h > 0.0 else r * 2.0; m.radial_segments = sides; m.rings = maxi(sides / 2, 3)
	return m

static func node(mesh: Mesh, at := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.position = at
	return n
