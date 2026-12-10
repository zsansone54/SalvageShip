class_name GameData
extends RefCounted


static func data() -> Dictionary:
	return {
		"game_version": "0.4",
		"initial_values": {
			"starting_credits": 400,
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
				"inventory_size": 4,
				"required_tool": "plasma_cutter"
			},
			{
				"display_name": "Pipe Run",
				"credit_value": 45,
				"inventory_size": 3,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Engine Service Cartridge",
				"credit_value": 0,
				"inventory_size": 2,
				"required_tool": "plasma_cutter"
			},
			{
				"display_name": "Bolted Locker",
				"credit_value": 35,
				"inventory_size": 3,
				"required_tool": "power_drill"
			},

		],
		"upgrades": [
			{
				"id": "cargo_expansion",
				"display_name": "Cargo Expansion",
				"description": "Increases your salvage capacity by 5 per level.",
				"costs": [75, 550, 900],
				"effect": "inventory_capacity",
				"amount_per_level": 5
			},
			{
				"id": "flashlight",
				"display_name": "Helmet Flashlight",
				"description": "Press F to toggle your flashlight.",
				"costs": [45],
				"effect": "flashlight"
			},
			{
				"id": "power_drill",
				"display_name": "Power Drill",
				"description": "Hold E to unbolt lockers and other bolted equipment.",
				"costs": [55],
				"effect": "power_drill"
			},
			{
				"id": "angle_grinder",
				"display_name": "Angle Grinder",
				"description": "Hold E to cut pipe runs and pipe bundles free.",
				"costs": [70],
				"effect": "angle_grinder"
			},
			{
				"id": "plasma_cutter",
				"display_name": "Plasma Cutter",
				"description": "Hold E on the engine service cartridge to cut it free.",
				"costs": [85],
				"effect": "plasma_cutter"
			}
		]
	}
