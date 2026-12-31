extends RefCounted
static func mat(c, metal = 0.0, rough = 0.8):
    var m = StandardMaterial3D.new()
    m.albedo_color = c
    m.metallic = metal
    m.roughness = rough
    return m
static func put(p, mesh, pos, m, rot = Vector3.ZERO):
    var n = MeshInstance3D.new()
    mesh.material = m
    n.mesh = mesh
    n.position = pos
    n.rotation_degrees = rot
    n.visibility_range_end = 300.0
    p.add_child(n)
    return n
static func box(p, s, pos, m):
    var b = BoxMesh.new()
    b.size = s
    return put(p, b, pos, m)
static func cyl(p, r, h, pos, m, rot = Vector3(0, 0, 90)):
    var c = CylinderMesh.new()
    c.top_radius = r
    c.bottom_radius = r
    c.height = h
    return put(p, c, pos, m, rot)
static func cap(p, r, h, pos, m, rot = Vector3.ZERO):
    var c = CapsuleMesh.new()
    c.radius = r
    c.height = h
    return put(p, c, pos, m, rot)
static func prism(p, pts, width, m):
    var g = CSGPolygon3D.new()
    g.polygon = PackedVector2Array(pts)
    g.depth = width
    g.material = m
    g.position.x = -width / 2.0
    g.rotation_degrees.y = -90
    p.add_child(g)
static func wheel(p, x, z):
    cyl(p, 0.55, 0.42, Vector3(x, 0.55, z), mat(Color("111111")))
    cyl(p, 0.3, 0.45, Vector3(x, 0.55, z), mat(Color("b0bec5"), 0.9, 0.3))
    cyl(p, 0.1, 0.5, Vector3(x, 0.55, z), mat(Color("455a64"), 0.8, 0.4))
static func truck(root, t, cargo):
    for c in root.get_children(): c.queue_free()
    var paint = mat(Color(t[2]), 0.5, 0.3)
    var glass = mat(Color("1c313a"), 0.9, 0.05)
    var black = mat(Color("1b1b1b"))
    var steel = mat(Color("cfd8dc"), 0.9, 0.25)
    var h = t[3] + 0.9
    var f = -2.15
    var nose = t[4]
    prism(root, [[f, 0.95], [f - 0.08, 1.9], [f + 0.25, h - 0.3], [f + 0.6, h], [0.25, h], [0.25, 0.95]], 2.45, paint)
    if nose > 0: prism(root, [[f - nose, 0.95], [f - nose, 1.8], [f - nose + 0.3, 2.05], [f, 2.15], [f, 0.95]], 2.0, paint)
    box(root, Vector3(2.15, 0.95, 0.08), Vector3(0, h - 0.95, f + 0.02), glass).rotation_degrees.x = 13
    for k in 5:
        box(root, Vector3(1.5, 0.07, 0.08), Vector3(0, 1.15 + k * 0.14, f - nose - 0.07), steel)
    box(root, Vector3(2.55, 0.42, 0.4), Vector3(0, 0.75, f - nose), black)
    for s in [-1.0, 1.0]:
        box(root, Vector3(0.05, 0.75, 0.95), Vector3(s * 1.245, h - 0.85, -1.35), glass)
        box(root, Vector3(0.04, 0.06, 0.25), Vector3(s * 1.25, 1.75, -0.7), steel)
        box(root, Vector3(0.45, 0.04, 0.04), Vector3(s * 1.45, h - 0.6, f + 0.1), black)
        box(root, Vector3(0.12, 0.65, 0.28), Vector3(s * 1.68, h - 0.9, f + 0.1), black)
        box(root, Vector3(0.45, 0.22, 0.06), Vector3(s * 0.9, 0.78, f - nose - 0.22), mat(Color("fffde7"), 0.3, 0.1))
        box(root, Vector3(0.2, 0.15, 3.6), Vector3(s * 0.55, 0.85, -0.1), black)
        cyl(root, 0.38, 1.2, Vector3(s * 0.95, 0.75, -0.55), steel, Vector3(90, 0, 0))
        wheel(root, s * 1.1, -1.65)
        wheel(root, s * 1.1, 0.7)
    cyl(root, 0.11, 2.4, Vector3(0.95, 2.4, 0.45), steel, Vector3.ZERO)
    var tr = Node3D.new()
    tr.position = Vector3(0, 0, 0.5)
    root.add_child(tr)
    box(tr, Vector3(2.3, 0.22, 9.2), Vector3(0, 1.25, 4.8), black)
    var body = mat(Color("eceff1"), 0.4, 0.35)
    if cargo == 0:
        cap(tr, 1.2, 9.0, Vector3(0, 2.55, 4.8), steel, Vector3(90, 0, 0))
        box(tr, Vector3(2.45, 0.25, 0.9), Vector3(0, 2.5, 4.8), mat(Color("c62828")))
    elif cargo == 2:
        for k in 3:
            cap(tr, 1.15, 2.9, Vector3(0, 2.6, 1.8 + k * 2.9), mat(Color("9e9e9e"), 0.5, 0.4))
    else:
        box(tr, Vector3(2.55, 2.6, 9.0), Vector3(0, 2.66, 4.8), body)
        box(tr, Vector3(2.58, 0.5, 9.02), Vector3(0, 2.3, 4.8), paint)
    for s in [-1.0, 1.0]:
        for z in [6.2, 7.5, 8.8]: wheel(tr, s * 1.1, z)
        box(tr, Vector3(0.35, 0.18, 0.06), Vector3(s * 0.85, 1.1, 9.45), mat(Color("ff1744")))
    return tr
static func person(p, pos, shirt):
    var skin = mat(Color("6d4230"))
    var pants = mat(Color("1a237e"))
    var top = mat(shirt)
    var black = mat(Color("101010"))
    for s in [-1.0, 1.0]:
        cap(p, 0.12, 1.0, pos + Vector3(s * 0.14, 0.52, 0), pants)
        box(p, Vector3(0.2, 0.12, 0.36), pos + Vector3(s * 0.14, 0.07, 0.07), black)
        cap(p, 0.085, 0.72, pos + Vector3(s * 0.39, 1.3, 0), top, Vector3(0, 0, s * 10))
        cap(p, 0.06, 0.18, pos + Vector3(s * 0.45, 0.9, 0), skin)
        cap(p, 0.028, 0.08, pos + Vector3(s * 0.085, 1.94, 0.205), mat(Color.WHITE))
        cap(p, 0.015, 0.03, pos + Vector3(s * 0.085, 1.94, 0.235), black)
        cap(p, 0.035, 0.1, pos + Vector3(s * 0.23, 1.9, 0), skin)
    cap(p, 0.27, 0.85, pos + Vector3(0, 1.35, 0), top)
    box(p, Vector3(0.56, 0.08, 0.4), pos + Vector3(0, 1.05, 0), black)
    cap(p, 0.09, 0.2, pos + Vector3(0, 1.72, 0), skin)
    cap(p, 0.23, 0.54, pos + Vector3(0, 1.91, 0), skin)
    cap(p, 0.04, 0.11, pos + Vector3(0, 1.87, 0.23), skin)
    box(p, Vector3(0.13, 0.03, 0.03), pos + Vector3(0, 1.78, 0.21), mat(Color("5d2a2a")))
    cyl(p, 0.25, 0.13, pos + Vector3(0, 2.14, 0), black, Vector3.ZERO)
    box(p, Vector3(0.3, 0.03, 0.18), pos + Vector3(0, 2.09, 0.25), black)
