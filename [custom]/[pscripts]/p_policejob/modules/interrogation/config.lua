while not Config do Citizen.Wait(1) end

-- Interrogation rooms are defined in maps/departments/*.lua under `interrogations`.
Config.Interrogation = {
    ---@field Enabled: boolean [master toggle: an officer starts a recorded interview at the room's point, watches it through the one-way mirror camera, types the Q/A transcript and on stop files the statement into a case of the evidence case board (needs Config.Evidences.enabled; the board shows in the job tablet or in p_mdt)]
    Enabled = true,

    ---@field RequireRights: boolean [the statement can only be saved once "rights read" is ticked]
    RequireRights = true,

    ---@field MaxLines: number [most Q/A lines one statement keeps]
    MaxLines = 100,

    -- Stress (lie) meter on the statement sheet: the suspect has to keep calm through a skill check, every miss
    -- raises the reading (0-100) that is saved with the last question. Only a roleplay hint, not proof.
    StressMeter = { enabled = true, skill = { 'easy', 'medium', 'medium' }, base = { 10, 30 }, perMiss = 25, cooldown = 10 },

    ---@field Keys: table [control ids in the mirror view: sheet = open the statement sheet (37 = TAB), leave = leave the mirror, the recording keeps running (194 = BACKSPACE)]
    Keys = { sheet = 37, leave = 194 },
}
