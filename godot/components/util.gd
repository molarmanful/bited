extends UtilR


func between(x: int, n0: int, n1: int) -> bool:
	var a := mini(n0, n1)
	var b := maxi(n0, n1)
	return a <= x and x <= b
