class_name GameData
extends RefCounted


static func data() -> Dictionary:
	return {
		"game_version": "0.4",
		"initial_values": {
			"starting_credits": 0,
			"starting_capacity": 10
		},
		# The array index is the salvage_id on each StaticBody3D.
		# Dismantle times are in seconds before tool-level bonuses.
		"salvage_items": [
			{
				"display_name": "Test Crate", # 0
				"credit_value": 25,
				"inventory_size": 1,
				"dismantle_time": 0.8
			},
			{
				"display_name": "Test Orb", # 1
				"credit_value": 40,
				"inventory_size": 2,
				"dismantle_time": 0.8
			},
			{
				"display_name": "Copper Wire", # 2
				"credit_value": 5,
				"inventory_size": 1,
				"dismantle_time": 0.35
			},
			{
				"display_name": "Crate", # 3
				"credit_value": 9,
				"inventory_size": 2,
				"dismantle_time": 0.8
			},
			{
				"display_name": "Pressure Canister", # 4
				"credit_value": 14,
				"inventory_size": 2,
				"dismantle_time": 1.0
			},
			{
				"display_name": "Coolant Filter", # 5
				"credit_value": 9,
				"inventory_size": 1,
				"dismantle_time": 1.0
			},
			{
				"display_name": "Power Cartridge", # 6
				"credit_value": 24,
				"inventory_size": 3,
				"dismantle_time": 0.8
			},
			{
				"display_name": "Relay Module", # 7
				"credit_value": 7,
				"inventory_size": 1,
				"dismantle_time": 0.5
			},
			{
				"display_name": "Hydraulic Pump", # 8
				"credit_value": 360,
				"inventory_size": 4,
				"dismantle_time": 3.0,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Pipes", # 9
				"credit_value": 360,
				"inventory_size": 3,
				"dismantle_time": 2.4,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Engine Service Cartridge", # 10
				"credit_value": 0,
				"inventory_size": 2,
				"dismantle_time": 2.0,
				"required_tool": "plasma_cutter"
			},
			{
				"display_name": "Locker", # 11
				"credit_value": 75,
				"inventory_size": 3,
				"dismantle_time": 1.2,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Bed", # 12
				"credit_value": 75,
				"inventory_size": 3,
				"dismantle_time": 2.0,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Desk", # 13
				"credit_value": 65,
				"inventory_size": 2,
				"dismantle_time": 1.6,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Galley", # 14
				"credit_value": 170,
				"inventory_size": 5,
				"dismantle_time": 2.8,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Table", # 15
				"credit_value": 110,
				"inventory_size": 4,
				"dismantle_time": 1.8,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Chair", # 16
				"credit_value": 15,
				"inventory_size": 1,
				"dismantle_time": 0.45
			},
			{
				"display_name": "Couch", # 17
				"credit_value": 110,
				"inventory_size": 4,
				"dismantle_time": 2.1,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Avionics Tray", # 18
				"credit_value": 14,
				"inventory_size": 2,
				"dismantle_time": 0.55
			},
			{
				"display_name": "Breaker Panel", # 19
				"credit_value": 340,
				"inventory_size": 2,
				"dismantle_time": 1.4,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Transceiver", # 20
				"credit_value": 25,
				"inventory_size": 1,
				"dismantle_time": 0.45
			},
			{
				"display_name": "Tensioner", # 21
				"credit_value": 7,
				"inventory_size": 1,
				"dismantle_time": 0.5
			},
			{
				"display_name": "Duct Elbow", # 22
				"credit_value": 360,
				"inventory_size": 3,
				"dismantle_time": 2.2,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Duct Straight", # 23
				"credit_value": 350,
				"inventory_size": 2,
				"dismantle_time": 1.8,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Generator", # 24
				"credit_value": 410,
				"inventory_size": 5,
				"dismantle_time": 3.3,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Heat Exchanger", # 25
				"credit_value": 355,
				"inventory_size": 4,
				"dismantle_time": 2.7,
				"required_tool": "angle_grinder"
			},
			{
				"display_name": "Navigation Terminal", # 26
				"credit_value": 65,
				"inventory_size": 3,
				"dismantle_time": 1.8,
				"required_tool": "power_drill"
			}
		],
		"upgrades": [
			{
				"id": "cargo_expansion",
				"display_name": "Cargo Expansion",
				"description": "Increases your salvage capacity by 5 per level.",
				"costs": [40, 50, 65, 220, 235],
				"effect": "inventory_capacity",
				"amount_per_level": 5
			},
			{
				"id": "flashlight",
				"display_name": "Helmet Flashlight",
				"description": "Press F to toggle your flashlight.",
				"costs": [18],
				"effect": "flashlight"
			},
			{
				"id": "power_drill",
				"display_name": "Power Drill",
				"description": "Unbolts crew bulkheads and bolted salvage. Levels 2 and 3 reduce dismantle time by 20% and 35%.",
				"costs": [100, 120, 150],
				"effect": "power_drill"
			},
			{
				"id": "angle_grinder",
				"display_name": "Angle Grinder",
				"description": "Cuts maintenance grilles, ducts, and machinery free. Levels 2 and 3 reduce dismantle time by 20% and 35%.",
				"costs": [370, 400, 455],
				"effect": "angle_grinder"
			},
			{
				"id": "movement_speed",
				"display_name": "Mobility Upgrade",
				"description": "Adds 8% of base movement speed per level.",
				"costs": [10, 20, 360],
				"effect": "movement_speed"
			},
			{
				"id": "price_visor",
				"display_name": "Price Visor",
				"description": "Shows the credit value and backpack space of targeted salvage.",
				"costs": [380],
				"effect": "price_visor"
			},
			{
				"id": "plasma_cutter",
				"display_name": "Plasma Cutter",
				"description": "Hold E to recover the Engine Service Cartridge.",
				"costs": [6350],
				"effect": "plasma_cutter"
			}
		]
	}
