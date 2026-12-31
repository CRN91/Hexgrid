# Precomputed constants for hex geometry conversions
const SQRT_3 = 1.7320508075688772
const SQRT_3_OVER_2 = SQRT_3 / 2.0
const SQRT_3_OVER_3 = SQRT_3 / 3.0
const THREE_OVER_2 = 3.0 / 2.0
const TWO_OVER_3 = 2.0 / 3.0
const NEG_ONE_OVER_3 = -1.0 / 3.0

# The 6 direction vectors for cube coordinates
var cube_direction_vectors = [
#   E                    NE                   NW                                    
	Vector3i(+1, 0, -1), Vector3i(+1, -1, 0), Vector3i(0, -1, +1), 
#   W                    SW                   SE
	Vector3i(-1, 0, +1), Vector3i(-1, +1, 0), Vector3i(0, +1, -1), 
]

# The 6 direction vectors for axial coordinates
var axial_direction_vectors = [
#   E                 NE                NW
	Vector2i(+1, 0),  Vector2i(+1, -1), Vector2i(0, -1),
#   W                 SW                SE
	Vector2i(-1, 0),  Vector2i(-1, +1), Vector2i(0, +1),
]

func axial_to_cube(ax):
	return Vector3i(ax.x, ax.y, -(ax.x + ax.y))

# Converts axial to odd right offset coordinates
func axial_to_oddr(hex):
	var col = hex.x + (hex.y - (hex.y&1)) / 2
	var row = hex.y
	return Vector2i(col, row)
	
func oddr_to_axial(hex):
	var q = hex.x - (hex.y - (hex.y&1)) / 2
	var r = hex.y
	return Vector2i(q, r)

# Returns the distance between two cube coordinates
func cube_distance(a, b):
	var vec = a - b
	return max(abs(vec.x), abs(vec.y), abs(vec.z)) 

# Returns the distance between two axial coordinates
func axial_distance(a, b):
	var vec = a - b
	return (abs(vec.x) + abs(vec.x + vec.y) + abs(vec.y)) / 2

# Returns the neighbouring hex in a given direction
func cube_neighbour(cube, direction):
	return cube + cube_direction_vectors[direction]

# Returns the neighbouring axial hex in a given direction
func axial_neighbour(axial, direction):
	return axial + axial_direction_vectors[direction]

# Returns all axial neighbours of a given axial hex
func axial_neighbours(axial):
	var neighbours = []
	for direction in axial_direction_vectors:
		neighbours.append(axial + direction)
	return neighbours

# Returns a list of cube coordinates that make up a ring of hexagons
# of radius distance away from the center
func cube_ring(center, radius):
	var results = []
	var hex = center + cube_direction_vectors[4] * radius

	for i in range(6):
		for j in range(radius):
			results.append(hex)
			hex = cube_neighbour(hex, i)
	return results

# Returns a list of cube coordinates that make up a spiral hexagons
func cube_spiral(center, radius):
	var results = [center]
	for k in range(1,radius+1):
		results = results + cube_ring(center, k)
	return results

# Returns all axial coordinates within specific radius of center (excluding center itself).
# Uses cube_ring to build outward ring by ring so results are ordered nearest → furthest.
func axial_radius(center_axial, radius: int) -> Array:
	var cube_center = axial_to_cube(center_axial)
	var results = []
	for r in range(1, radius + 1):
		for cube_hex in cube_ring(cube_center, r):
			results.append(Vector2i(cube_hex.x, cube_hex.y))
	return results

# Returns cube coordinates along the straight hex axis between cube_a and cube_b
# (empty if they do not share a cube axis).
func cube_line(cube_a: Vector3i, cube_b: Vector3i, include_endpoints: bool = false) -> Array[Vector3i]:
	if cube_a.x != cube_b.x and cube_a.y != cube_b.y and cube_a.z != cube_b.z:
		return []

	var dist: int = cube_distance(cube_a, cube_b)
	var results: Array[Vector3i] = []
	if dist == 0:
		if include_endpoints:
			results.append(cube_a)
		return results

	var step: Vector3i = (cube_b - cube_a) / dist
	var start: int = 0 if include_endpoints else 1
	var stop: int = dist + 1 if include_endpoints else dist
	for i in range(start, stop):
		results.append(cube_a + step * i)
	return results

# Returns axial coordinates along the straight hex axis between axial_a and axial_b
# (empty if they do not share a cube axis).
func axial_line(axial_a: Vector2i, axial_b: Vector2i, include_endpoints: bool = false) -> Array[Vector2i]:
	var results: Array[Vector2i] = []
	for cube_hex in cube_line(axial_to_cube(axial_a), axial_to_cube(axial_b), include_endpoints):
		results.append(Vector2i(cube_hex.x, cube_hex.y))
	return results
