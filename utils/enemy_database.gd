extends Node

enum ENEMY {
	ORC,
	SKELETON_ARCHER
}

var enemies: Dictionary[ENEMY, PackedScene] = {
	ENEMY.ORC: preload("uid://0domdxcgac4h"),
	ENEMY.SKELETON_ARCHER: preload("uid://coj6xl1jw2vxb")
}
