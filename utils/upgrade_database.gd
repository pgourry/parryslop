extends Node

enum WEAPON_UPGRADE {
	
}

enum ITEM_UPGRADE {
	
}

enum STAT_UPGRADE {
	ATTACKUP,
	SPEEDUP
}

enum LEFTOVER_UPGRADE {
	MONEY,
	HEALTH
}

var weapon_upgrades: Dictionary[WEAPON_UPGRADE, Upgrade] = {}

var item_upgrades: Dictionary[ITEM_UPGRADE, Upgrade] = {}

var stat_upgrades: Dictionary[STAT_UPGRADE, Upgrade] = {}

var leftover_upgrades: Dictionary[LEFTOVER_UPGRADE, Upgrade] = {}
