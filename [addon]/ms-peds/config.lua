Config = {}

Config.Invincible = true -- Is the ped going to be invincible?
Config.Frozen = true -- Is the ped frozen in place?
Config.Stoic = true -- Will the ped react to events around them?
Config.FadeIn = true -- Will the ped fade in and out based on the distance. (Looks a lot better.)
Config.DistanceSpawn = 20.0 -- Distance before spawning/despawning the ped. (GTA Units.)

Config.MinusOne = true -- Leave this enabled if your coordinates grabber does not -1 from the player coords.

Config.GenderNumbers = { -- No reason to touch these.
	['male'] = 4,
	['female'] = 5
}

Config.PedList = {
	{
		model = `s_f_m_shop_high`, -- Model name as a hash.
		coords = vector4(-553.5682, -189.3602, 38.2197, 206.2634), -- Hawick Ave (X, Y, Z, Heading)
		gender = 'female' -- The gender of the ped, used for the CreatePed native.
	},
	{
		model = `ig_andreas`, -- Model name as a hash.
		coords = vector4(241.12, -1378.83, 33.74, 140.02), -- Hawick Ave (X, Y, Z, Heading)
		gender = 'male' -- The gender of the ped, used for the CreatePed native.
	},
	{
		model = `s_f_m_shop_high`, -- Model name as a hash.
		coords = vector4(268.3659, -644.7319, 42.0203, 74.8572), -- Hawick Ave (X, Y, Z, Heading)
		gender = 'female' -- The gender of the ped, used for the CreatePed native.
	},
	{
		model = `s_f_m_shop_high`, -- Model name as a hash.
		coords = vector4(-613.2037, 46.6945, 43.5914, 184.2163), -- Hawick Ave (X, Y, Z, Heading)
		gender = 'female' -- The gender of the ped, used for the CreatePed native.
	},
	
}
