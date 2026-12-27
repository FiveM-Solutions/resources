-- Developer test tools. In game: /mdev opens a menu with every test action, grouped by feature;
-- /mdev <action> [args] runs one directly; /mdev help prints the full list to the F8 console.
-- Everything is checked on the server: only the groups / ace below can use it.
-- TURN THIS OFF ON A LIVE SERVER.
Config.DevMode = {
    enabled = false,
    command = 'mdev',

    -- who may use the tools: framework groups (ESX: xPlayer.getGroup())...
    groups = { admin = true, superadmin = true },
    -- ...or anyone with this ace (server.cfg: add_ace group.admin p_mechanic.dev allow)
    ace = 'p_mechanic.dev',

    -- a minigame skipped by auto-pass "takes" this long (ms). The server paces job steps and
    -- refuses results faster than 2.5 s, so keep it above 2500
    autoPassDelay = 2700,

    -- auto-pass starts switched on for dev players after they join
    autoPassDefault = false
}
