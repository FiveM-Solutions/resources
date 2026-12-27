Config.Logs = {
    enabled = true,
    console = true,       -- mirror every log line into the server console

    -- Discord webhook URL ('' = disabled). One webhook for everything, or
    -- override per category below to split channels.
    webhook = '',
    webhooks = {
        -- money = 'https://discord.com/api/webhooks/...',
        -- tuning = 'https://discord.com/api/webhooks/...',
    },

    username = 'p_mechanic logs',
    color = 3447003
}
