class_name GameData
extends RefCounted


static func data() -> Dictionary:
	return {
		"game_version": "0.4",
		"initial_values": {
			"starting_credits": 0,
			"starting_capacity": 10
		},
		# The array index is the salvage_id set on each StaticBody3D.
		"salvage_items": [
			{
				"display_name": "Test Crate", #0
				"credit_value": 25, 
				"inventory_size": 1
			}, 
			{
				"display_name": "Test Orb", # 1
				"credit_value": 40, 
				"inventory_size": 2
			}, 
			{
				"display_name": "Copper Wire", # 2
				"credit_value": 10,
				 "inventory_size": 1
			},
			{
				"display_name": "Crate", # 3
				"credit_value": 20,
				 "inventory_size": 2
			},
			{
				"display_name": "Pressure Canister", # 4
				"credit_value": 30,
				 "inventory_size": 2
			}, 
			{
				"display_name": "Coolant Filter", # 5
				"credit_value": 20, 
				"inventory_size": 1
			},
			{
				"display_name": "Power Cartridge", # 6
				"credit_value": 50, 
				"inventory_size": 3
			},
			{
				"display_name": "Relay Module", # 7
				 "credit_value": 15, 
				"inventory_size": 1
			}, 
			{
				"display_name": "Hydraulic Pump", # 8
				"credit_value": 60,
				"inventory_size": 4,
				"required_tool": "angle_grinder"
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
			{
				"display_name": "Chair", #16
				"credit_value": 8, 
				"inventory_size": 1
			}, 
			{
				"display_name": "Couch", # 17
				"credit_value": 30,
				"inventory_size": 4,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Avionics Tray", #18
				"credit_value": 22, 
				"inventory_size": 2
			}, 
			{
				"display_name": "Breaker Panel", # 19
				"credit_value": 30,
				"inventory_size": 2,
				"required_tool": "power_drill"
			},
			{
				"display_name": "Transceiver", #20
				"credit_value": 18, 
				"inventory_size": 1
			},
			{
				"display_name": "Tensioner",  #21
				"credit_value": 12, 
				"inventory_size": 1
			}, 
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
				"required_tool": "angle_grinder"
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
				"description": "Hold E to unbolt lockers, furniture, and electrical panels.",
				"costs": [55],
				"effect": "power_drill"
			},
			{
				"id": "angle_grinder",
				"display_name": "Angle Grinder",
				"description": "Hold E to cut pipe runs, ductwork, and heat exchangers free.",
				"costs": [70],
				"effect": "angle_grinder"
			},
			{
				"id": "plasma_cutter",
				"display_name": "Plasma Cutter",
				"description": "Hold E to cut heavy machinery or recover the Engine Service Cartridge.",
				"costs": [85],
				"effect": "plasma_cutter"
			}
		]
	}
