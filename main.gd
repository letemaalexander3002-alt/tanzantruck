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

func _ready():
    R = JSON.parse_string(FileAccess.get_file_as_string("res://rules.json"))
    if FileAccess.file_exists("user://save.json"):
        var d = JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
        if d is Dictionary: save = d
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
    m.position = pos
    parent.add_child(m)
    return m

func world():
    var we = WorldEnvironment.new()
    env.background_mode = Environment.BG_COLOR
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.6, 0.6, 0.6)
    we.environment = env
    add_child(we)
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-50, 30, 0)
    add_child(sun)
    box(self, Vector3(300, 1, 600), Vector3(0, -0.6, -200), Color(0.3, 0.45, 0.2))
    box(self, Vector3(9, 0.1, 600), Vector3(0, -0.05, -200), Color(0.15, 0.15, 0.15))
    for i in 40:
        things.append(box(self, Vector3(0.2, 0.05, 4), Vector3(0, 0.02, -i * 10), Color.WHITE))
        var side = -9 if i % 2 == 0 else 9
        things.append(tree(Vector3(side + randf_range(-2, 2), 0, -i * 10)))
        var h = house(Vector3(-side * randf_range(1.6, 2.6), 0, -i * 10 - 5))
        things.append(h)
        town.append(h)
    truck = Node3D.new()
    add_child(truck)
    build_truck(0)
    cam = Camera3D.new()
    add_child(cam)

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
    for x in [-0.15, 0.15]:
        box(parent, Vector3(0.22, 0.9, 0.25), pos + Vector3(x, 0.45, 0), Color(0.1, 0.1, 0.2))
        box(parent, Vector3(0.16, 0.75, 0.2), pos + Vector3(x * 2.6, 1.25, 0), shirt)
        ball(parent, 0.035, pos + Vector3(x * 0.6, 1.93, 0.23), Color.BLACK)
    box(parent, Vector3(0.6, 0.8, 0.35), pos + Vector3(0, 1.3, 0), shirt)
    ball(parent, 0.25, pos + Vector3(0, 1.9, 0), Color(0.4, 0.25, 0.15))
    box(parent, Vector3(0.5, 0.12, 0.5), pos + Vector3(0, 2.15, 0), Color(0.05, 0.05, 0.15))

func build_truck(i):
    var t = R.trucks[i]
    var col = Color(t[2])
    var hh = t[3]
    for c in truck.get_children(): c.queue_free()
    box(truck, Vector3(2.5, hh, 2.3), Vector3(0, 0.9 + hh / 2, -0.9), col)
    box(truck, Vector3(2.3, 0.9, 0.05), Vector3(0, hh + 0.2, -2.07), Color("263238"))
    box(truck, Vector3(2.6, 0.45, 0.3), Vector3(0, 0.8, -2.1 - t[4]), Color("212121"))
    if t[4] > 0: box(truck, Vector3(2.0, 1.2, t[4]), Vector3(0, 1.5, -2.05 - t[4] / 2), col)
    for x in [-0.8, 0.8]:
        ball(truck, 0.18, Vector3(x, 1.25, -2.1 - t[4]), Color("fff9c4"))
    trailer = Node3D.new()
    trailer.position = Vector3(0, 0, 0.5)
    truck.add_child(trailer)
    box(trailer, Vector3(2.6, 2.6, 9), Vector3(0, 2.3, 4.8), Color(0.85, 0.85, 0.85))
    for w in [[truck, -1.6], [truck, 0.3], [trailer, 6.3], [trailer, 7.8]]:
        for x in [-1.15, 1.15]:
            var m = CylinderMesh.new()
            m.top_radius = 0.55
            m.bottom_radius = 0.55
            m.height = 0.45
            ball(w[0], 0, Vector3(x, 0.55, w[1]), Color(0.04, 0.04, 0.04), m).rotation_degrees.z = 90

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
    hud.text = "TanzanTruck  XP %d  TZS %d\n%s" % [save.xp, save.cash, msg]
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
    env.background_color = Color(0.5, 0.7, 0.9)
    cam.position = Vector3(truck.position.x, 14 if far else 6, 28 if far else 14)
    cam.rotation_degrees = Vector3(-20 if far else -10, 0, 0)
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
    truck.position.x = T.x
    truck.rotation.y = -steer * 0.08
    trailer.rotation.y = lerp(trailer.rotation.y, steer * 0.12, 2.0 * dt)
    var dz = T.v * dt
    T.km += dz * R.scale / 1000.0
    if gas: T.fuel -= dz * R.scale / 100000.0 * (40.0 + max(0.0, grade) * 1500.0)
    if T.fuel <= 0 and T.v < 0.5:
        T.fuel = 20.0
        save.cash -= 150000
    for t in things:
        t.position.z += dz
        if t.position.z > 30: t.position.z -= 400
    for m in marks:
        m.node.position = Vector3(0, 0, -(m.km - T.km) * 25.0)
    for h in town:
        var at = T.km - h.position.z / 25.0
        h.visible = R.towns.any(func(w): return at >= w[1] and at <= w[2])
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
        var n = box(self, Vector3(2, 2, 4), Vector3(2.0 if coming else -2.0, 1, -180), Color.ORANGE if coming else Color.PURPLE)
        cars.append({"node": n, "v": -18.0 if coming else 8.0})
    for c in cars.duplicate():
        c.node.position.z += (T.v - c.v) * dt
        var hit = abs(c.node.position.z) < 3.0 and abs(c.node.position.x - T.x) < 2.2
        if hit:
            T.dmg += 25
            T.v *= 0.3
            T.msg = "AJALI!"
        if hit or c.node.position.z > 20 or c.node.position.z < -250:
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
