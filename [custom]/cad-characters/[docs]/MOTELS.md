# QB Apartments
> uncomment the qb-apartments part in fxmanifest and comment the rest
```lua
shared_scripts {
	'@ox_lib/init.lua',
	'@qb-apartments/config.lua', -- (only for qbcore starting apartments)
	-- '@ps-housing/shared/config.lua', -- (only for qbcore starting apartments)
}
```

# PS Housing
> uncomment the ps-housing part in fxmanifest and comment the rest
```lua
shared_scripts {
	'@ox_lib/init.lua',
	-- '@qb-apartments/config.lua', -- (only for qbcore starting apartments)
	'@ps-housing/shared/config.lua', -- (only for qbcore starting apartments)
}
```

# Snipe Motels
> replace below code in `config/shared.lua` with existing ['motels'] under Config.Spawns and change the label and coords
```lua
['motels'] = {
	label = 'Motels',
	spawns = {
		["snipe_opium_nights"] = { label = "Opium Nights Motel", coords = vector4(-702.27, -2267.87, 13.46, 0) },
		-- All the other motels (if you own them)
	}
},
```