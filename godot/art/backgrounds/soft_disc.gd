class_name SoftDisc
## Builds a unit disc mesh that is opaque white in the middle and fades to clear at the edge.
## Draw it with [method CanvasItem.draw_mesh], scaled to size and modulated to color, for soft
## clouds and glows without hard edges.

const SEGMENTS := 48
## Radius of each ring as a fraction of the disc, and its alpha. Smooth falloff to 0 at the edge.
const RING_RADII := [0.0, 0.3, 0.55, 0.78, 1.0]
const RING_ALPHAS := [1.0, 0.85, 0.55, 0.22, 0.0]


static func build() -> ArrayMesh:
	var vertices := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	vertices.append(Vector2.ZERO)
	colors.append(Color(1.0, 1.0, 1.0, RING_ALPHAS[0]))
	for ring in range(1, RING_RADII.size()):
		var radius: float = RING_RADII[ring]
		var alpha: float = RING_ALPHAS[ring]
		for i in SEGMENTS:
			vertices.append(Vector2.from_angle(TAU * i / SEGMENTS) * radius)
			colors.append(Color(1.0, 1.0, 1.0, alpha))

	# Center fan to the first ring.
	for i in SEGMENTS:
		indices.append_array([0, 1 + i, 1 + (i + 1) % SEGMENTS])

	# Quads between rings.
	for ring in range(1, RING_RADII.size() - 1):
		var inner := 1 + (ring - 1) * SEGMENTS
		var outer := inner + SEGMENTS
		for i in SEGMENTS:
			var next := (i + 1) % SEGMENTS
			indices.append_array([inner + i, outer + i, outer + next])
			indices.append_array([inner + i, outer + next, inner + next])

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
