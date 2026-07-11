extends Resource
class_name Orbit



@export var semi_major_axis: float          # 1000km
@export var eccentricity: float             # 0..1
@export var longitude_of_ascending_node: float
@export var mean_anomaly_at_epoch: float
@export var orbital_period: float           # Earth days

func periapsis() -> float:
	return semi_major_axis * (1.0 - eccentricity)

func apoapsis() -> float:
	return semi_major_axis * (1.0 + eccentricity)

## Aktuelle Distanz zum Zentralkörper in 1000km für gegebene Ingame-Zeit (Tage).
func distance_at_time(time_days: float) -> float:
	var E := _eccentric_anomaly_at_time(time_days)
	return semi_major_axis * (1.0 - eccentricity * cos(E))

func get_position_in_time(time_days:float, accuracy:int = 5)->Vector2:
	
	var E = _eccentric_anomaly_at_time(time_days, accuracy)
	var x = semi_major_axis * (cos(E) - eccentricity)
	var y = semi_major_axis * sqrt(1.0 - eccentricity * eccentricity) * sin(E)
	var result := Vector2(x, y)
	
	return result.rotated(longitude_of_ascending_node)

func _eccentric_anomaly_at_time(time_days: float, iterations:int = 10) -> float:
	var M := fmod(
		mean_anomaly_at_epoch + (360.0 / orbital_period) * time_days,
		360.0
	)
	return _solve_kepler(deg_to_rad(M), eccentricity, iterations)

static func _solve_kepler(M: float, e: float, iterations: int = 10) -> float:
	var E := M
	for _i in range(iterations):
		E -= (E - e * sin(E) - M) / (1.0 - e * cos(E))
	return E

func _init(rng:RandomNumberGenerator, semi_m_ax:float, ecc:float, orb_period:float) -> void:
	mean_anomaly_at_epoch = rng.randf() * 360
	semi_major_axis = semi_m_ax
	eccentricity = ecc
	orbital_period = orb_period
