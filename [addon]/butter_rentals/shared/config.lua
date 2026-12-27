Config = {}
Config.Debug = false

Config.VehicleReturn = {
    ReturnVehicle = true, -- Enable vehicle return
    ReturnPercentage = 50.0, -- Percentage of money to return on return
    OwnerOnlyReturn = true, -- Only the original renter can return the vehicle
}

Config.SetPedInsideVehicle = true -- Set player inside the vehicle automatically upon renting


Config.ServiceFee = 100
Config.DefaultHourlyRatePercentage = 15 -- Percentage of daily cost to charge per hour (e.g. 15% of $300 = $45/hour)

Config.item = {
    receipt = 'rental_receipt',
    agreement = 'rental_agreement'
}

Config.DefaultGarage = "pillboxgarage"

Config.PlateFormat = "NLLNNNLL"   -- 1 number, 2 letters, 3 numbers, 2 letters
-- Config.PlateFormat = "ABCNNN"     -- Always starts with "ABC", then 3 random numbers
-- Config.PlateFormat = "NNNNLL"     -- 4 numbers followed by 2 letters

Config.Notify = 'ox' -- qb/ox/custom(bridge/utils)

Config.Location = {
    ['Legionss Rentals'] = {
            label = 'Legions Rentals',-- Display name
            categories = {'Sport', 'Suv', 'Sedan'}, -- Categories to be displayed
            blip = {
                use = true,
                sprite = 198,
                color = 22,
                scale = 0.6,
                label = 'Downtown Rentals',
            },
            ped = {
                model = `s_m_m_highsec_01`,
                coords = vector4(233.0616, -753.6949, 34.6389, 340.5281),
                scenario = 'WORLD_HUMAN_CLIPBOARD'
            },
            vehicles = {
               {
                    hash = `felon`,      -- Spawn code                                                                  
                    rentalCost = 1000,                                                                        
                    minRentalDays = 1,                                                                         
                    maxRentalDays = 7,                                                                        
                    fuelLevel = 100.0,                                                                       
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/felon.png',      
                    category = 'Super'
                },
                {
                    hash = `baller2`,                                                                         
                    rentalCost = 400,                                                                          
                    minRentalDays = 1,                                                                           
                    maxRentalDays = 10,                                                                        
                    fuelLevel = 100.0,                                                                      
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/baller2.png',       
                    category = 'Suv'
                },
                {
                    hash = `bison`,                                                                     
                    rentalCost = 800,                                                                           
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 10,                                                                           
                    fuelLevel = 100.0,                                                                          
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/bison.png',         
                    category = 'Sport'
                },
                {
                    hash = `dubsta3`,
                    rentalCost = 1500,                                                                            
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 7,                                                                         
                    fuelLevel = 100.0,                                                                         
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dubsta3.png', 
                    category = 'Sedan'
                },
                {
                    hash = `faggio`,
                    rentalCost = 300,
                    minRentalDays = 1,
                    maxRentalDays = 10,
                    fuelLevel = 100.0,
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/faggio.png',
                    category = 'Sport'
                },
                

                
            },
            spawncoords = {
                vector4(244.9216, -757.9512, 34.6376, 342.5254),
                vector4(251.5314, -760.5759, 34.6411, 340.1469)
            }
    },
    ['Tinsel Rentals'] = {
            label = 'Tinsel Rentals',-- Display name
            categories = {'Sport', 'Suv', 'Sedan'}, -- Categories to be displayed
            blip = {
                use = true,
                sprite = 198,
                color = 22,
                scale = 0.6,
                label = 'Downtown Rentals',
            },
            ped = {
                model = `s_m_m_highsec_01`,
                coords = vector4(-595.5591, 34.8224, 43.6072, 178.1000),
                scenario = 'WORLD_HUMAN_CLIPBOARD'
            },
            vehicles = {
                {
                    hash = `felon`,      -- Spawn code                                                                  
                    rentalCost = 1000,                                                                        
                    minRentalDays = 1,                                                                         
                    maxRentalDays = 7,                                                                        
                    fuelLevel = 100.0,                                                                       
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/felon.png',      
                    category = 'Super'
                },
                {
                    hash = `baller2`,                                                                         
                    rentalCost = 400,                                                                          
                    minRentalDays = 1,                                                                           
                    maxRentalDays = 10,                                                                        
                    fuelLevel = 100.0,                                                                      
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/baller2.png',       
                    category = 'Suv'
                },
                {
                    hash = `bison`,                                                                     
                    rentalCost = 800,                                                                           
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 10,                                                                           
                    fuelLevel = 100.0,                                                                          
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/bison.png',         
                    category = 'Sport'
                },
                {
                    hash = `dubsta3`,
                    rentalCost = 1500,                                                                            
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 7,                                                                         
                    fuelLevel = 100.0,                                                                         
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dubsta3.png', 
                    category = 'Sedan'
                },
                {
                    hash = `faggio`,
                    rentalCost = 300,
                    minRentalDays = 1,
                    maxRentalDays = 10,
                    fuelLevel = 100.0,
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/faggio.png',
                    category = 'Sport'
                },
                

                
            },
            spawncoords = {
                vector4(-586.3782, 7.0871, 43.8200, 283.1628),
                vector4(-596.2794, 6.0822, 43.2673, 96.5253)
            }
    },
    ['Hospital Rentals'] = {
            label = 'Hospital Rentals',-- Display name
            categories = {'Sport', 'Suv', 'Sedan'}, -- Categories to be displayed
            blip = {
                use = true,
                sprite = 198,
                color = 22,
                scale = 0.6,
                label = 'Downtown Rentals',
            },
            ped = {
                model = `s_m_m_highsec_01`,
                coords = vector4(90.1413, -222.4798, 54.6367, 344.9578),
                scenario = 'WORLD_HUMAN_CLIPBOARD'
            },
            vehicles = {
                {
                    hash = `felon`,      -- Spawn code                                                                  
                    rentalCost = 1000,                                                                        
                    minRentalDays = 1,                                                                         
                    maxRentalDays = 7,                                                                        
                    fuelLevel = 100.0,                                                                       
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/felon.png',      
                    category = 'Super'
                },
                {
                    hash = `baller2`,                                                                         
                    rentalCost = 400,                                                                          
                    minRentalDays = 1,                                                                           
                    maxRentalDays = 10,                                                                        
                    fuelLevel = 100.0,                                                                      
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/baller2.png',       
                    category = 'Suv'
                },
                {
                    hash = `bison`,                                                                     
                    rentalCost = 800,                                                                           
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 10,                                                                           
                    fuelLevel = 100.0,                                                                          
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/bison.png',         
                    category = 'Sport'
                },
                {
                    hash = `dubsta3`,
                    rentalCost = 1500,                                                                            
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 7,                                                                         
                    fuelLevel = 100.0,                                                                         
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dubsta3.png', 
                    category = 'Sedan'
                },
                {
                    hash = `faggio`,
                    rentalCost = 300,
                    minRentalDays = 1,
                    maxRentalDays = 10,
                    fuelLevel = 100.0,
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/faggio.png',
                    category = 'Sport'
                },
                

                
            },
            spawncoords = {
                vector4(95.4386, -219.2386, 53.8859, 69.6823),
                vector4(85.8159, -212.9254, 53.8876, 340.1875)
            }
    },
    ['Downtown Rentals'] = {
            label = 'Tinsel Rentals',-- Display name
            categories = {'Sport', 'Suv', 'Sedan'}, -- Categories to be displayed
            blip = {
                use = true,
                sprite = 198,
                color = 22,
                scale = 0.6,
                label = 'Downtown Rentals',
            },
            ped = {
                model = `s_m_m_highsec_01`,
                coords = vector4(-575.5334, -1098.5399, 22.1781, 269.6813),
                scenario = 'WORLD_HUMAN_CLIPBOARD'
            },
            vehicles = {
                {
                    hash = `felon`,      -- Spawn code                                                                  
                    rentalCost = 1000,                                                                        
                    minRentalDays = 1,                                                                         
                    maxRentalDays = 7,                                                                        
                    fuelLevel = 100.0,                                                                       
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/felon.png',      
                    category = 'Super'
                },
                {
                    hash = `baller2`,                                                                         
                    rentalCost = 400,                                                                          
                    minRentalDays = 1,                                                                           
                    maxRentalDays = 10,                                                                        
                    fuelLevel = 100.0,                                                                      
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/baller2.png',       
                    category = 'Suv'
                },
                {
                    hash = `bison`,                                                                     
                    rentalCost = 800,                                                                           
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 10,                                                                           
                    fuelLevel = 100.0,                                                                          
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/bison.png',         
                    category = 'Sport'
                },
                {
                    hash = `dubsta3`,
                    rentalCost = 1500,                                                                            
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 7,                                                                         
                    fuelLevel = 100.0,                                                                         
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dubsta3.png', 
                    category = 'Sedan'
                },
                {
                    hash = `faggio`,
                    rentalCost = 300,
                    minRentalDays = 1,
                    maxRentalDays = 10,
                    fuelLevel = 100.0,
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/faggio.png',
                    category = 'Sport'
                },
                

                
            },
            spawncoords = {
                vector4(-573.7245, -1104.4963, 22.1781, 270.3662),
                vector4(-573.4308, -1111.8474, 22.1782, 273.5898)
            }
    },
    ['Prison Rentals'] = {
            label = 'Prison Rentals',-- Display name
            categories = {'Sport', 'Suv', 'Sedan'}, -- Categories to be displayed
            blip = {
                use = true,
                sprite = 198,
                color = 22,
                scale = 0.6,
                label = 'Downtown Rentals',
            },
            ped = {
                model = `s_m_m_highsec_01`,
                coords = vector4(1887.1178, 2590.7007, 45.6726, 87.9399),
                scenario = 'WORLD_HUMAN_CLIPBOARD'
            },
            vehicles = {
                {
                    hash = `felon`,      -- Spawn code                                                                  
                    rentalCost = 1000,                                                                        
                    minRentalDays = 1,                                                                         
                    maxRentalDays = 7,                                                                        
                    fuelLevel = 100.0,                                                                       
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/felon.png',      
                    category = 'Super'
                },
                {
                    hash = `baller2`,                                                                         
                    rentalCost = 400,                                                                          
                    minRentalDays = 1,                                                                           
                    maxRentalDays = 10,                                                                        
                    fuelLevel = 100.0,                                                                      
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/baller2.png',       
                    category = 'Suv'
                },
                {
                    hash = `bison`,                                                                     
                    rentalCost = 800,                                                                           
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 10,                                                                           
                    fuelLevel = 100.0,                                                                          
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/bison.png',         
                    category = 'Sport'
                },
                {
                    hash = `dubsta3`,
                    rentalCost = 1500,                                                                            
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 7,                                                                         
                    fuelLevel = 100.0,                                                                         
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dubsta3.png', 
                    category = 'Sedan'
                },
                {
                    hash = `faggio`,
                    rentalCost = 300,
                    minRentalDays = 1,
                    maxRentalDays = 10,
                    fuelLevel = 100.0,
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/faggio.png',
                    category = 'Sport'
                },
                

                
            },
            spawncoords = {
                vector4(1877.3828, 2588.1370, 45.6726, 271.5561),
                vector4(1870.4335, 2595.2219, 45.6728, 90.6739)
            }
    },
    ['Sandy Rentals'] = {
            label = 'Sandy Rentals',-- Display name
            categories = {'Sport', 'Suv', 'Sedan'}, -- Categories to be displayed
            blip = {
                use = true,
                sprite = 198,
                color = 22,
                scale = 0.6,
                label = 'Downtown Rentals',
            },
            ped = {
                model = `s_m_m_highsec_01`,
                coords = vector4(1966.4019, 3781.2104, 32.1937, 127.6161),
                scenario = 'WORLD_HUMAN_CLIPBOARD'
            },
            vehicles = {
                {
                    hash = `felon`,      -- Spawn code                                                                  
                    rentalCost = 1000,                                                                        
                    minRentalDays = 1,                                                                         
                    maxRentalDays = 7,                                                                        
                    fuelLevel = 100.0,                                                                       
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/felon.png',      
                    category = 'Super'
                },
                {
                    hash = `baller2`,                                                                         
                    rentalCost = 400,                                                                          
                    minRentalDays = 1,                                                                           
                    maxRentalDays = 10,                                                                        
                    fuelLevel = 100.0,                                                                      
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/baller2.png',       
                    category = 'Suv'
                },
                {
                    hash = `bison`,                                                                     
                    rentalCost = 800,                                                                           
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 10,                                                                           
                    fuelLevel = 100.0,                                                                          
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/bison.png',         
                    category = 'Sport'
                },
                {
                    hash = `dubsta3`,
                    rentalCost = 1500,                                                                            
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 7,                                                                         
                    fuelLevel = 100.0,                                                                         
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dubsta3.png', 
                    category = 'Sedan'
                },
                {
                    hash = `faggio`,
                    rentalCost = 300,
                    minRentalDays = 1,
                    maxRentalDays = 10,
                    fuelLevel = 100.0,
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/faggio.png',
                    category = 'Sport'
                },
                

                
            },
            spawncoords = {
                vector4(1966.7965, 3769.6565, 32.1947, 28.7376),
                vector4(1963.0204, 3767.4827, 32.1972, 36.0042)
            }
    },
    ['Paleto Rentals'] = {
            label = 'Paleto Rentals',-- Display name
            categories = {'Sport', 'Suv', 'Sedan'}, -- Categories to be displayed
            blip = {
                use = true,
                sprite = 198,
                color = 22,
                scale = 0.6,
                label = 'Downtown Rentals',
            },
            ped = {
                model = `s_m_m_highsec_01`,
                coords = vector4(147.3709, 6565.2339, 31.8671, 314.7374),
                scenario = 'WORLD_HUMAN_CLIPBOARD'
            },
            vehicles = {
               {
                    hash = `felon`,      -- Spawn code                                                                  
                    rentalCost = 1000,                                                                        
                    minRentalDays = 1,                                                                         
                    maxRentalDays = 7,                                                                        
                    fuelLevel = 100.0,                                                                       
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/felon.png',      
                    category = 'Super'
                },
                {
                    hash = `baller2`,                                                                         
                    rentalCost = 400,                                                                          
                    minRentalDays = 1,                                                                           
                    maxRentalDays = 10,                                                                        
                    fuelLevel = 100.0,                                                                      
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/baller2.png',       
                    category = 'Suv'
                },
                {
                    hash = `bison`,                                                                     
                    rentalCost = 800,                                                                           
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 10,                                                                           
                    fuelLevel = 100.0,                                                                          
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/bison.png',         
                    category = 'Sport'
                },
                {
                    hash = `dubsta3`,
                    rentalCost = 1500,                                                                            
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 7,                                                                         
                    fuelLevel = 100.0,                                                                         
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dubsta3.png', 
                    category = 'Sedan'
                },
                {
                    hash = `faggio`,
                    rentalCost = 300,
                    minRentalDays = 1,
                    maxRentalDays = 10,
                    fuelLevel = 100.0,
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/faggio.png',
                    category = 'Sport'
                },
                

                
            },
            spawncoords = {
                vector4(153.2541, 6561.2393, 31.8309, 317.0691)
            }
    },
    ['LSIA Rentals'] = {
            label = 'LSIA Rentals',-- Display name
            categories = {'Sport', 'Suv', 'Sedan'}, -- Categories to be displayed
            blip = {
                use = true,
                sprite = 198,
                color = 22,
                scale = 0.6,
                label = 'Downtown Rentals',
            },
            ped = {
                model = `s_m_m_highsec_01`,
                coords = vector4(-950.4255, -2705.3376, 13.8310, 99.9332),
                scenario = 'WORLD_HUMAN_CLIPBOARD'
            },
            vehicles = {
                {
                    hash = `felon`,      -- Spawn code                                                                  
                    rentalCost = 1000,                                                                        
                    minRentalDays = 1,                                                                         
                    maxRentalDays = 7,                                                                        
                    fuelLevel = 100.0,                                                                       
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/felon.png',      
                    category = 'Super'
                },
                {
                    hash = `baller2`,                                                                         
                    rentalCost = 400,                                                                          
                    minRentalDays = 1,                                                                           
                    maxRentalDays = 10,                                                                        
                    fuelLevel = 100.0,                                                                      
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/baller2.png',       
                    category = 'Suv'
                },
                {
                    hash = `bison`,                                                                     
                    rentalCost = 800,                                                                           
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 10,                                                                           
                    fuelLevel = 100.0,                                                                          
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/bison.png',         
                    category = 'Sport'
                },
                {
                    hash = `dubsta3`,
                    rentalCost = 1500,                                                                            
                    minRentalDays = 1,                                                                          
                    maxRentalDays = 7,                                                                         
                    fuelLevel = 100.0,                                                                         
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dubsta3.png', 
                    category = 'Sedan'
                },
                {
                    hash = `faggio`,
                    rentalCost = 300,
                    minRentalDays = 1,
                    maxRentalDays = 10,
                    fuelLevel = 100.0,
                    image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/faggio.png',
                    category = 'Sport'
                },
                

                
            },
            spawncoords = {
                vector4(-964.5256, -2697.7371, 13.8307, 146.0267),
                vector4(-970.3677, -2694.4404, 13.8307, 148.7746)
            }
    },
    -- ['Boat Rental'] = {
    --     label = 'Del Perro Marina',
    --     categories = {'Boat'},
    --     blip = {
    --         use = true,
    --         sprite = 410,
    --         color = 3,
    --         scale = 0.6,
    --         label = 'Boat Rentals',
    --     },
    --     ped = {
    --         model = `s_m_m_dockwork_01`,
    --         coords = vector4(-805.21, -1496.92, 1.6, 111.24),
    --         scenario = 'WORLD_HUMAN_CLIPBOARD',
    --     },
    --     vehicles = {
    --         {
    --             hash = `dinghy`,
    --             rentalCost = 300,
    --             minRentalDays = 1,
    --             maxRentalDays = 5,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dinghy.png',
    --             category = 'Boat'
    --         },
    --         {
    --             hash = `jetmax`,
    --             rentalCost = 600,
    --             minRentalDays = 1,
    --             maxRentalDays = 5,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/jetmax.png',
    --             category = 'Boat'
    --         },
    --         {
    --             hash = `toro`,
    --             rentalCost = 750,
    --             minRentalDays = 1,
    --             maxRentalDays = 7,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/toro.png',
    --             category = 'Boat'
    --         },
    --         {
    --             hash = `suntrap`,
    --             rentalCost = 250,
    --             minRentalDays = 1,
    --             maxRentalDays = 3,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/suntrap.png',
    --             category = 'Boat'
    --         },
    --         {
    --             hash = `seashark`,
    --             rentalCost = 200,
    --             minRentalDays = 1,
    --             maxRentalDays = 2,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/seashark.png',
    --             category = 'Boat'
    --         },
    --     },
    --     spawncoords = {
    --         vector4(-798.45, -1505.22, 0.0, 110.0),
    --         vector4(-792.88, -1510.71, 0.0, 108.4),
    --         vector4(-786.32, -1516.29, 0.0, 106.7),
    --     }
    -- },
    -- ['Aircraft Rental'] = {
    --     label = 'LSIA Hangar Rentals',
    --     categories = {'Plane', 'Helicopter'},
    --     blip = {
    --         use = true,
    --         sprite = 251,
    --         color = 38,
    --         scale = 0.6,
    --         label = 'Aircraft Rentals',
    --     },
    --     ped = {
    --         model = `s_m_m_pilot_01`,
    --         coords = vector4(-941.16, -2955.42, 13.95, 60.12),
    --         scenario = 'WORLD_HUMAN_STAND_IMPATIENT',
    --     },
    --     vehicles = {
    --         {
    --             hash = `dodo`,
    --             rentalCost = 1200,
    --             minRentalDays = 1,
    --             maxRentalDays = 7,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/dodo.png',
    --             category = 'Plane'
    --         },
    --         {
    --             hash = `mammatus`,
    --             rentalCost = 900,
    --             minRentalDays = 1,
    --             maxRentalDays = 7,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/mammatus.png',
    --             category = 'Plane'
    --         },
    --         {
    --             hash = `velum`,
    --             rentalCost = 1100,
    --             minRentalDays = 1,
    --             maxRentalDays = 10,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/velum.png',
    --             category = 'Plane'
    --         },
    --         {
    --             hash = `frogger`,
    --             rentalCost = 1500,
    --             minRentalDays = 1,
    --             maxRentalDays = 5,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/frogger.png',
    --             category = 'Helicopter'
    --         },
    --         {
    --             hash = `swift`,
    --             rentalCost = 2000,
    --             minRentalDays = 1,
    --             maxRentalDays = 5,
    --             fuelLevel = 100.0,
    --             image = 'https://raw.githubusercontent.com/MericcaN41/gta5carimages/main/images/swift.png',
    --             category = 'Helicopter'
    --         },
    --     },
    --     spawncoords = {
    --         vector4(-970.45, -2994.52, 13.95, 60.0),
    --         vector4(-980.12, -3004.33, 13.95, 60.0),
    --         vector4(-990.88, -3013.94, 13.95, 60.0),
    --     }
    -- },


}