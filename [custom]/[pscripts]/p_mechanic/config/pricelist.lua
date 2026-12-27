-- "Taryfikator": the workshop price list used when composing invoices.
-- type = 'fixed'  -> price is locked to `price`
--        'range'  -> mechanic picks anything between `min` and `max`
--        'custom' -> mechanic types the price freely
Config.PriceList = {
    { id = 'diagnostics', label = locale('pricelist_diagnostics'), type = 'fixed', price = 500 },
    { id = 'oil_change', label = locale('pricelist_oil_change'), type = 'range', min = 800, max = 2000 },
    { id = 'brake_service', label = locale('pricelist_brake_service'), type = 'range', min = 1000, max = 2500 },
    { id = 'tire_change', label = locale('pricelist_tire_change'), type = 'fixed', price = 600 },
    { id = 'engine_repair', label = locale('pricelist_engine_repair'), type = 'range', min = 1500, max = 6000 },
    { id = 'bodywork', label = locale('pricelist_bodywork'), type = 'range', min = 1000, max = 5000 },
    { id = 'towing', label = locale('pricelist_towing'), type = 'range', min = 500, max = 3000 },
    { id = 'custom_labor', label = locale('pricelist_custom_labor'), type = 'custom' }
}

-- invoices billed to a company/faction account (e.g. police orders tuning for
-- the fleet): the invoice is sent to an online member of that job with at
-- least this grade, and their SOCIETY account pays on acceptance
Config.SocietyInvoices = {
    enabled = true,
    minGrade = 2
}
