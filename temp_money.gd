extends Label

func _process(_delta):
	text = "$" + str(floor(GLOBAL.money*100)/100)
