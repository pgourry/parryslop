extends Node

const ORC = preload("uid://0domdxcgac4h")
const SKELETON_ARCHER = preload("uid://coj6xl1jw2vxb")

enum ENEMY {
	ORC,
	SKELETON_ARCHER
}


func get_enemy_scene(enemy: ENEMY) -> PackedScene:
	match enemy:
		ENEMY.ORC:
			return ORC
		ENEMY.SKELETON_ARCHER:
			return SKELETON_ARCHER
	
	return null
