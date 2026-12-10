class_name BigNumber
extends RefCounted

const SUFFIXES := ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc"]

static func format(value: float, decimals: int = 2) -> String:
	var v := value
	var idx := 0
	while absf(v) >= 1000.0 and idx < SUFFIXES.size() - 1:
		v /= 1000.0
		idx += 1
	return str(snapped(v, pow(0.1, decimals))) + SUFFIXES[idx]

static func to_float(text: String) -> float:
	var t := text.strip_edges().to_upper()
	var mult := 1.0
	for i in range(SUFFIXES.size()):
		if t.ends_with(SUFFIXES[i]) and SUFFIXES[i] != "":
			t = t.substr(0, t.length() - SUFFIXES[i].length())
			mult = pow(1000.0, i)
			break
	return float(t) * mult