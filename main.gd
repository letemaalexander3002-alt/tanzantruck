extends Node3D
const P = preload("res://physics.gd")
var R
var save = {"xp": 0.0, "cash": 200000.0}
var ui = CanvasLayer.new()
var hud
var menu_box
var cam
var truck
var trailer
var env = Environment.new()
var held = {}
var btns = {}
var things = []
var marks = []
var cars = []
var run = false
var far = false
var T = {}
var truck_i = -1
var town = []
var snd
var phase = 0.0
const A = preload("res://art.gd")
var pts = []

func _ready():
    R = JSON.parse_string(FileAccess.get_file_as_string("res://rules.json"))
    if FileAccess.file_exists("user://save.json"):
        var d = JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
        if d is Dictionary: save = d
    var route = JSON.parse_string(FileAccess.get_file_as_string("res://route.json"))
    for k in route: R[k] = route[k]
    for q in R.pts: pts.append(Vector3(q[0], 0, q[1]))
    world()
    add_child(ui)
    hud = label(Vector2(20, 10), 26)
    var names = {"<": Vector2(30, 570), ">": Vector2(200, 570), "BREKI": Vector2(900, 570), "GESI": Vector2(1080, 570), "TENDA": Vector2(1080, 430), "CAM": Vector2(900, 430), "MENYU": Vector2(1080, 20)}
    for n in names:
        var r = ColorRect.new()
        r.position = names[n]
        r.size = Vector2(160, 120)
        r.color = Color(1, 0.8, 0, 0.6)
        var l = Label.new()
        l.text = n
        l.position = Vector2(40, 40)
        l.add_theme_font_size_override("font_size", 30)
        r.add_child(l)
        ui.add_child(r)
        btns[n] = r
    var gen = AudioStreamGenerator.new()
    gen.mix_rate = 22050.0
    gen.buffer_length = 0.2
    var pl = AudioStreamPlayer.new()
    pl.stream = gen
    pl.volume_db = -16
    add_child(pl)
    pl.play()
    snd = pl.get_stream_playback()
    menu()
    if "--smoke" in OS.get_cmdline_user_args():
        truck_i = 5
        start(0, 1)
        T.km = 34.0

func label(pos, size):
    var l = Label.new()
    l.position = pos
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_outline_color", Color.BLACK)
    l.add_theme_constant_override("outline_size", 6)
    ui.add_child(l)
    return l

func box(parent, size, pos, color):
    var m = MeshInstance3D.new()
    var b = BoxMesh.new()
    b.size = size
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    b.material = mat
    m.mesh = b
    m.visibility_range_end = 300.0
    m.position = pos
    parent.add_child(m)
    return m

func at(d):
    var i = clampi(int(d / 12.5), 0, pts.size() - 2)
    var dir = (pts[i + 1] - pts[i]).normalized()
    return [pts[i] + dir * (d - i * 12.5), dir, Vector3(-dir.z, 0, dir.x)]

func world():
    var we = WorldEnvironment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.5, 0.7, 0.9)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.55, 0.6)
    we.environment = env
    add_child(we)
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-50, 30, 0)
    add_child(sun)
    box(self, Vector3(14000, 1, 14000), Vector3(pts[-1].x / 2, -0.6, pts[-1].z / 2), Color(0.32, 0.45, 0.2)).visibility_range_end = 0.0
    var st = SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in pts.size() - 1:
        var a = at(i * 12.5)
        var b = at((i + 1) * 12.5)
        for v in [a[0] - a[2] * 4.5, b[0] - b[2] * 4.5, a[0] + a[2] * 4.5, a[0] + a[2] * 4.5, b[0] - b[2] * 4.5, b[0] + b[2] * 4.5]:
            st.set_normal(Vector3.UP)
            st.add_vertex(v)
    var road = MeshInstance3D.new()
    road.mesh = st.commit()
    var rm = A.mat(Color(0.14, 0.14, 0.15))
    rm.cull_mode = BaseMaterial3D.CULL_DISABLED
    road.material_override = rm
    add_child(road)
    var total = (pts.size() - 1) * 12.5
    var d = 0.0
    while d < total:
        var q = at(d)
        var line = box(self, Vector3(0.2, 0.04, 4), q[0] + Vector3(0, 0.03, 0), Color.WHITE)
        line.rotation.y = atan2(-q[1].x, -q[1].z)
        var urban = R.towns.any(func(w): return d / 25.0 >= w[1] and d / 25.0 <= w[2])
        for side in [-1.0, 1.0]:
            if urban:
                house(q[0] + q[2] * side * randf_range(13, 20)).rotation.y = line.rotation.y
            if not urban or randf() < 0.3:
                tree(q[0] + q[2] * side * randf_range(7, 10))
        d += 16.0
    truck = Node3D.new()
    add_child(truck)
    cam = Camera3D.new()
    add_child(cam)
    build_truck(0)

func ball(parent, r, pos, color, mesh = null):
    var m = box(parent, Vector3.ONE, pos, color)
    var mat = m.mesh.material
    if mesh == null:
        mesh = SphereMesh.new()
        mesh.radius = r
        mesh.height = r * 2
    mesh.material = mat
    m.mesh = mesh
    return m

func tree(pos):
    var n = Node3D.new()
    n.position = pos
    add_child(n)
    box(n, Vector3(0.4, 3, 0.4), Vector3(0, 1.5, 0), Color(0.35, 0.22, 0.1))
    for k in 3:
        ball(n, randf_range(1.0, 1.7), Vector3(randf_range(-0.8, 0.8), 3.4 + k * 0.6, 0), Color(0.1, randf_range(0.3, 0.45), 0.1))
    return n

func house(pos):
    var n = Node3D.new()
    n.position = pos
    add_child(n)
    var h = randf_range(3.0, 4.0) if randf() < 0.75 else randf_range(9.0, 18.0)
    box(n, Vector3(5, h, 6), Vector3(0, h / 2, 0), [Color("e8d8b0"), Color("c97b5a"), Color("9fc5e8"), Color("eeeeee")].pick_random())
    var roof = ball(n, 1, Vector3(0, h + 0.8, 0), Color("8d3b2b"), PrismMesh.new())
    roof.scale = Vector3(5.6, 1.6, 6.4)
    box(n, Vector3(5.05, 2, 1), Vector3(0, 1, 0), Color(0.25, 0.15, 0.1))
    return n

func person(parent, pos, shirt):
    A.person(parent, pos, shirt)

func build_truck(i, cargo = 1):
    trailer = A.truck(truck, R.trucks[i], cargo)

func pick(i):
    truck_i = i
    build_truck(i)
    menu()

func menu(msg = ""):
    run = false
    if menu_box: menu_box.queue_free()
    menu_box = VBoxContainer.new()
    menu_box.position = Vector2(340, 60)
    ui.add_child(menu_box)
    hud.text = "TanzanTruck  XP %d  TZS %d\n%s\nRamani (c) OpenStreetMap" % [save.xp, save.cash, msg]
    if truck_i < 0:
        for k in R.trucks.size():
            var tb = Button.new()
            tb.text = "Chagua lori: %s  (%d kW)" % [R.trucks[k][0], R.trucks[k][1]]
            tb.add_theme_font_size_override("font_size", 30)
            tb.pressed.connect(pick.bind(k))
            menu_box.add_child(tb)
        return
    var back = Button.new()
    back.text = "< Badili lori"
    back.pressed.connect(func(): pick_again())
    menu_box.add_child(back)
    for i in R.co.size():
        for p in 3:
            var c = R.co[i][1]
            var a = P.axles(c, p)
            var b = Button.new()
            b.text = "%s %dt, mzigo %s (%.1f/%.1f/%.1f)" % [R.co[i][0], c, ["mbele", "kati", "nyuma"][p], a[0], a[1], a[2]]
            b.add_theme_font_size_override("font_size", 22)
            b.pressed.connect(start.bind(i, p))
            menu_box.add_child(b)

func pick_again():
    truck_i = -1
    menu()

func start(i, p):
    menu_box.queue_free()
    menu_box = null
    T = {"c": R.co[i][1], "p": p, "km": 0.0, "v": 0.0, "x": -2.0, "fuel": 130.0, "fines": 0.0, "dmg": 0.0, "seen": {}, "msg": "Dar -> Morogoro. Endesha kushoto.", "spawn": 4.0}
    for m in marks: m.node.queue_free()
    for c in cars: c.node.queue_free()
    marks = []
    cars = []
    var list = [[R.scale_km, "MIZANI"], [R.km, "MOROGORO"]]
    for k in R.police: list.append([k, "POLISI"])
    for k in R.fuel: list.append([k, "MAFUTA"])
    for k in R.rest: list.append([k, "PUMZIKO"])
    for w in R.towns: list.append([max(w[1], 1.0), w[0]])
    for e in list:
        var root = Node3D.new()
        add_child(root)
        var n = Label3D.new()
        n.text = e[1]
        n.font_size = 200
        n.outline_size = 40
        n.position = Vector3(-7, 6, 0)
        root.add_child(n)
        if e[1] == "POLISI":
            person(root, Vector3(-5.2, 0, 0), Color.WHITE)
            person(root, Vector3(5.2, 0, 2), Color.WHITE)
            for k in 6:
                box(root, Vector3(0.5, 0.3, 0.3), Vector3(4.6 - k * 0.5, 1.1, 0), Color.RED if k % 2 == 0 else Color.WHITE)
        if e[1] == "MIZANI":
            box(root, Vector3(4.2, 0.15, 14), Vector3(-2, 0.05, 0), Color("9e9e9e"))
            box(root, Vector3(4, 3, 4), Vector3(-8, 1.5, 0), Color("eeeeee"))
            box(root, Vector3(7, 0.3, 6), Vector3(-2, 6.5, 0), Color("1565c0"))
            for x in [-5.3, 1.3]:
                box(root, Vector3(0.3, 6.5, 0.3), Vector3(x, 3.25, 0), Color("616161"))
            person(root, Vector3(-5.6, 0, 3), Color("2e7d32"))
        marks.append({"km": e[0], "node": root})
    build_truck(truck_i, i)
    for m in marks:
        var q = at(m.km * 25.0)
        m.node.position = q[0]
        m.node.rotation.y = atan2(-q[1].x, -q[1].z)
    run = true

func _input(e):
    if e is InputEventScreenTouch:
        if e.pressed:
            for n in btns:
                if btns[n].get_global_rect().has_point(e.position):
                    held[e.index] = n
                    press(n)
        else:
            held.erase(e.index)
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode == KEY_F: press("TENDA")
        if e.keycode == KEY_C: press("CAM")
        if e.keycode == KEY_ESCAPE: press("MENYU")

func on(n, key):
    return n in held.values() or Input.is_physical_key_pressed(key)

func press(n):
    if n == "CAM": far = not far
    if not run: return
    if n == "MENYU": menu()
    if n == "TENDA":
        if T.v > 1.0:
            T.msg = "Simama kwanza"
        elif abs(T.km - R.scale_km) < 1.5 and not T.seen.has("w"):
            T.seen["w"] = true
            var a = P.axles(T.c, T.p)
            var over = 0.0
            for i in 3: over = max(over, a[i] - R.axle_max[i])
            if over > 0:
                T.fines += R.fine.tani * ceil(over)
                T.c = 24
                T.p = 1
                T.msg = "Uzito umezidi: faini, mzigo umepangwa upya"
            else:
                T.msg = "Mizani: sawa"
        else:
            for k in R.fuel:
                if abs(T.km - k) < 1.5:
                    T.fuel += 80
                    save.cash -= 80 * R.diesel
                    T.msg = "Lita 80 zimeongezwa"

func _process(dt):
    var q = at(T.get("km", 0.2) * 25.0)
    var base = q[0] + q[2] * T.get("x", -2.0)
    truck.position = base
    cam.position = base - q[1] * (30.0 if far else 16.0) + Vector3(0, 15 if far else 6.5, 0)
    cam.look_at(base + q[1] * 8.0 + Vector3(0, 2, 0))
    for n in btns: btns[n].visible = run
    if not run: return
    var grade = 0.0
    for g in R.grade:
        if T.km >= g[0]: grade = g[1]
    var gas = (on("GESI", KEY_W) or Input.is_physical_key_pressed(KEY_UP)) and T.fuel > 0
    var brake = on("BREKI", KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
    T.v = P.step(T.v, gas, brake, (16.0 + T.c) * 1000.0, grade, dt, R.trucks[truck_i][1] * 1000.0)
    var steer = float(on(">", KEY_D)) - float(on("<", KEY_A))
    T.x = clamp(T.x + steer * min(T.v, 8.0) * 0.5 * dt, -3.5, 3.5)
    truck.rotation.y = atan2(-q[1].x, -q[1].z) - steer * 0.08
    trailer.rotation.y = lerp(trailer.rotation.y, steer * 0.12, 2.0 * dt)
    var dz = T.v * dt
    T.km += dz * R.scale / 1000.0
    if gas: T.fuel -= dz * R.scale / 100000.0 * (40.0 + max(0.0, grade) * 1500.0)
    if T.fuel <= 0 and T.v < 0.5:
        T.fuel = 20.0
        save.cash -= 150000
    var hz = 35.0 + fmod(T.v, 6.0) * 9.0 + T.v
    for k in snd.get_frames_available():
        phase = fmod(phase + hz / 22050.0, 1.0)
        snd.push_frame(Vector2.ONE * (phase - 0.5) * (0.5 if gas else 0.25))
    traffic(dt)
    var limit = 50 if T.km < 15 or T.km > 180 else 80
    for k in R.police:
        if T.km > k and not T.seen.has(k):
            T.seen[k] = true
            if T.v * 3.6 > limit + 5:
                T.fines += R.fine.spidi
                T.msg = "Faini ya mwendo kasi"
    if T.km > R.scale_km + 2 and not T.seen.has("w"):
        T.seen["w"] = true
        T.fines += R.fine.mizani
        T.msg = "Umeruka mizani: faini"
    hud.text = "%d km/h (kikomo %d)  Mafuta %d L  Zimebaki %d km  FPS %d\n%s" % [T.v * 3.6, limit, T.fuel, max(0.0, R.km - T.km), Engine.get_frames_per_second(), T.msg]
    if T.km >= R.km and T.v < 0.5: finish()

func traffic(dt):
    T.spawn -= dt
    if T.spawn < 0 and cars.size() < 3:
        T.spawn = randf_range(3.0, 7.0)
        var coming = randf() < 0.5
        var n = Node3D.new()
        add_child(n)
        var paint = A.mat(Color.from_hsv(randf(), 0.7, 0.8), 0.5, 0.3)
        A.box(n, Vector3(1.9, 0.8, 4.2), Vector3(0, 0.9, 0), paint)
        A.box(n, Vector3(1.8, 0.7, 2.2), Vector3(0, 1.6, 0.2), A.mat(Color("263238"), 0.8, 0.1))
        for sx in [-0.95, 0.95]:
            for z in [-1.4, 1.4]: A.cyl(n, 0.4, 0.3, Vector3(sx, 0.4, z), A.mat(Color.BLACK))
        cars.append({"node": n, "v": -18.0 if coming else 8.0, "x": 2.0 if coming else -2.0, "d": 180.0})
    for c in cars.duplicate():
        c.d -= (T.v - c.v) * dt
        var q = at(T.km * 25.0 + c.d)
        c.node.position = q[0] + q[2] * c.x
        c.node.rotation.y = atan2(-q[1].x, -q[1].z)
        var hit = abs(c.d) < 3.0 and abs(c.x - T.x) < 2.2
        if hit:
            T.dmg += 25
            T.v *= 0.3
            T.msg = "AJALI!"
        if hit or c.d < -20 or c.d > 250:
            c.node.queue_free()
            cars.erase(c)

func finish():
    var q = max(0.0, 100.0 - T.dmg)
    var pay = T.c * R.km * R.tzs_tkm * R.pay if q >= 30 else 0.0
    save.cash += pay - T.fines
    save.xp += round(R.km / 2.0 * q / 100.0)
    var f = FileAccess.open("user://save.json", FileAccess.WRITE)
    f.store_string(JSON.stringify(save))
    menu("POD: alama %d, mshahara %d, faini %d" % [q, pay, T.fines])
