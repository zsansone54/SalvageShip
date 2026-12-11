class_name GameData
extends RefCounted


static func data() -> Dictionary:
	return {
		"game_version": "0.4",
		"initial_values": {
			"starting_credits": 40000,
			"starting_capacity": 10
		},
		# The array index is the salvage_id on each StaticBody3D.
		"salvage_items": [
			{"display_name": "Test Crate", "credit_value": 25, "inventory_size": 1}, # 0
			{"display_name": "Test Orb", "credit_value": 40, "inventory_size": 2}, # 1
			{"display_name": "Copper Wire", "credit_value": 10, "inventory_size": 1}, # 2
			{"display_name": "Crate", "credit_value": 20, "inventory_size": 2}, # 3
			{"display_name": "Pressure Canister", "credit_value": 30, "inventory_size": 2}, # 4
			{"display_name": "Coolant Filter", "credit_value": 20, "inventory_size": 1}, # 5
			{"display_name": "Power Cartridge", "credit_value": 50, "inventory_size": 3}, # 6
			{"display_name": "Relay Module", "credit_value": 15, "inventory_size": 1}, # 7
			{
				"display_name": "Hydraulic Pump", # 8
				"credit_value": 60,
				"inventory_size": 4,
				"required_tool": "plasma_cutter"
			},
			{
				"display_name": "Pipes", # 9
				"credit_value": 45,
				"inventory_size": 3,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Engine Service Cartridge", # 10
				"credit_value": 0,
				"inventory_size": 2,
				"required_tool": "plasma_cutter"
			},
			{
				"display_name": "Locker", # 11
				"credit_value": 35,
				"inventory_size": 3,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Bed", # 12
				"credit_value": 30,
				"inventory_size": 3,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Desk", # 13
				"credit_value": 25,
				"inventory_size": 2,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Galley", # 14
				"credit_value": 55,
				"inventory_size": 5,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Table", # 15
				"credit_value": 35,
				"inventory_size": 4,
				"required_tool": "power_drill"
			},
			{"display_name": "Chair", "credit_value": 8, "inventory_size": 1}, # 16
			{
				"display_name": "Couch", # 17
				"credit_value": 30,
				"inventory_size": 4,
				"required_tool": "power_drill"
			},
			{"display_name": "Avionics Tray", "credit_value": 22, "inventory_size": 2}, # 18
			{
				"display_name": "Breaker Panel", # 19
				"credit_value": 30,
				"inventory_size": 2,
				"required_tool": "power_drill"
			},
			{"display_name": "Transceiver", "credit_value": 18, "inventory_size": 1}, # 20
			{"display_name": "Tensioner", "credit_value": 12, "inventory_size": 1}, # 21
			{
				"display_name": "Duct Elbow", # 22
				"credit_value": 40,
				"inventory_size": 3,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Duct Straight", # 23
				"credit_value": 30,
				"inventory_size": 2,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Generator", # 24
				"credit_value": 75,
				"inventory_size": 5,
				"required_tool": "plasma_cutter"
			},
			{
				"display_name": "Heat Exchanger", # 25
				"credit_value": 55,
				"inventory_size": 4,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Navigation Terminal", # 26
				"credit_value": 45,
				"inventory_size": 3,
				"required_tool": "power_drill"
			}
		],
		"upgrades": [
			{
				"id": "cargo_expansion",
				"display_name": "Cargo Expansion",
				"description": "Increases your salvage capacity by 5 per level.",
				"costs": [75, 550, 700, 900, 1150],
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
				"description": "Unlocks bolted salvage. Levels 2 and 3 reduce dismantle time by 20% and 35%.",
				"costs": [55, 145, 230],
				"effect": "power_drill"
			},
			{
				"id": "angle_grinder",
				"display_name": "Angle Grinder",
				"description": "Unlocks cuttable ducts and pipes. Levels 2 and 3 reduce dismantle time by 20% and 35%.",
				"costs": [70, 165, 260],
				"effect": "angle_grinder"
			},
			{
				"id": "movement_speed",
				"display_name": "Mobility Upgrade",
				"description": "Adds 8% of base movement speed per level.",
				"costs": [95, 160, 240],
				"effect": "movement_speed"
			},
			{
				"id": "price_visor",
				"display_name": "Price Visor",
				"description": "Shows the credit value and backpack space of targeted salvage.",
				"costs": [35],
				"effect": "price_visor"
			},
			{
				"id": "plasma_cutter",
				"display_name": "Plasma Cutter",
				"description": "Hold E to cut heavy machinery or recover the Engine Service Cartridge.",
				"costs": [85],
				"effect": "plasma_cutter"
			},
		]
	}
