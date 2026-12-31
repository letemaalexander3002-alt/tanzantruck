extends SceneTree
func _init():
    var P = load("res://physics.gd")
    var v = [22.0, 22.0]
    var d = [0.0, 0.0]
    for i in 2:
        while v[i] > 0.0:
            v[i] = P.step(v[i], false, true, [16000.0, 50000.0][i], 0.0, 0.02)
            d[i] += v[i] * 0.02
    print("breki m ", d)
    quit(0 if d[1] > d[0] else 1)
