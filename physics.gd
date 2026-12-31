extends RefCounted
static func axles(c, p):
    var f = [0.45, 0.33, 0.2][p]
    var k = 2.5 + c * f
    return [5.5 + k * 0.15, 3.0 + k * 0.85, 5.0 + c * (1.0 - f)]
static func step(v, gas, brake, mass, grade, dt, power = 330000.0):
    var drive = min(120000.0, power / max(v, 3.0)) if gas and v < 25.0 else 0.0
    var br = min(260000.0, 0.65 * mass * 9.81) if brake else 0.0
    var res = br + (0.008 * mass * 9.81 + 3.78 * v * v if v > 0.0 else 0.0)
    return max(0.0, v + (drive - res - mass * 9.81 * grade) / mass * dt)
