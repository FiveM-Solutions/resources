-- Lockers at the workshop (stashes of any inventory supported by p_bridge). Where they stand is set per location with
-- `stashes = { ... }` in its map file (maps/*.lua).
--   personal -> every mechanic opens their own locker, nobody else can see into it
--   shared   -> one stash the whole crew of that workshop uses
-- Who may open them is set per grade in the tablet (Management > Permissions > Storage).
Config.Stashes = {
    enabled = true,
    personal = { slots = 30, weight = 100000 },
    shared = { slots = 80, weight = 1000000 }
}
