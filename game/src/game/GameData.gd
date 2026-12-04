class_name GameData
extends RefCounted

static func data() -> Dictionary:
	return {
		"game_version": "0.1",
		
		"initial_values": {
			"starting_credits": 50,
			"starting_capacity": 10
		},
		
		"salvage_items": [
			{
				"display_name": "Test Crate",
				"credit_value": 25,
				"inventory_size": 1
			},
			{
				"display_name": "Test Orb",
				"credit_value": 40,
				"inventory_size": 2
			},
			{
				"display_name": "Copper Wire",
				"credit_value": 10,
				"inventory_size": 1
			},
			{
				"display_name": "Crate",
				"credit_value": 20,
				"inventory_size": 2
			},
			{
				"display_name": "Pressure Canister",
				"credit_value": 30,
				"inventory_size": 2
			},
			{
				"display_name": "Coolant Filter",
				"credit_value": 20,
				"inventory_size": 1
			},
			{
				"display_name": "Power Cartridge",
				"credit_value": 50,
				"inventory_size": 3
			},
			{
				"display_name": "Relay Module",
				"credit_value": 15,
				"inventory_size": 1
			},
			{
				"display_name": "Hydraulic Pump",
				"credit_value": 60,
				"inventory_size": 4
			},
			{
				"display_name": "Pipe Bundle",
				"credit_value": 80,
				"inventory_size": 4
			},
			
		],
		"upgrades": [
			{
				"display_name": "Cargo Expansion",
				"costs": [100, 250, 500],
				"capacity_per_level": 5
			}
		]
	}
	
