-- Phone messages (server side only, never sent to clients). EDIT FREELY.
--
-- p_mechanic sends some messages to a player's phone (for now: the service reminder, see
-- Config.ServiceReminders in config/workshopops.lua). They are also shown as a normal on-screen
-- notification, so players without a supported phone still see them.
--
-- How it works: the first phone from Config.PhoneMail.order that is started on the server gets the
-- message - as an email where the phone has a mail app, else as an SMS. Your phone is not on the
-- list? Fill in `custom` below, or add your own entry to Config.PhoneMail.phones and put its
-- resource name in `order`.
--
-- Other resources can send through this too: exports.p_mechanic:SendPhoneMail(source, subject, message)

Config.PhoneMail = {
    enabled = true,
    -- 'auto' = the first started phone from `order`; a resource name = always that one;
    -- false = never send phone messages (on-screen notifications only)
    phone = 'auto',
    -- the order phones are looked for in ('custom' is always tried first)
    order = {
        'lb-phone', '17mov_Phone', 'qs-smartphone-pro', 'qs-smartphone', 'high-phone', 'gksphone',
        'yseries', 'roadphone', 'okokPhone', 'sd-phone', 'npwd', 'qb-phone', 'piotreq_phone', 'oxlyn_phone'
    },
    sender = 'service@lsmechanic.com', -- the address emails come from (phones that show one)
    senderName = 'Mechanic',           -- the name shown as the sender
}

-- `mail` handed to every function below:
--   { subject, message, sender, senderName, text (subject + message in one, for SMS), identifier }
-- `identifier` = the player's framework identifier (ESX identifier / QBCore citizenid) or nil.
-- Return true when it was delivered. A function that errors (e.g. a phone version without that
-- export) is caught: the player then only gets the on-screen notification.

--- Your own phone. Return true when it was delivered, nil to use the built-in phones below.
---@param source number the player's server id
Config.PhoneMail.custom = function(source, mail)
    -- exports['my_phone']:SendMail(source, mail.senderName, mail.subject, mail.message)
    -- return true
    return nil
end

Config.PhoneMail.phones = {
    -- LB Phone (docs.lbscripts.com): the Mail app, to the player's equipped phone
    ['lb-phone'] = function(source, mail)
        local number = exports['lb-phone']:GetEquippedPhoneNumber(source)
        local address = number and exports['lb-phone']:GetEmailAddress(number)
        if address then
            exports['lb-phone']:SendMail({ to = address, sender = mail.senderName, subject = mail.subject, message = mail.message })
            return true
        end
        -- no mail account set up on that phone: a notification on it instead
        if not number then return false end
        exports['lb-phone']:SendNotification(source, { app = 'Mail', title = mail.subject, content = mail.message })
        return true
    end,

    -- 17mov Phone (docs.17movement.net): the Email app
    ['17mov_Phone'] = function(source, mail)
        if not exports['17mov_Phone']:GetNumberFromPlayer(source) then return false end
        exports['17mov_Phone']:Email_SendEmailBySrc(source, mail.senderName, mail.subject, mail.message, nil)
        return true
    end,

    -- Quasar Smartphone Pro (also often installed in a folder named qs-smartphone)
    ['qs-smartphone-pro'] = function(source, mail)
        if not exports['qs-smartphone-pro']:hasEmailAccount(source) then return false end
        exports['qs-smartphone-pro']:sendNewMail(source, { sender = mail.senderName, subject = mail.subject, message = mail.message, button = {} })
        return true
    end,

    -- Quasar Smartphone (V3, quasar-store.com docs); a Pro install under this name falls back below
    ['qs-smartphone'] = function(source, mail)
        local ok = pcall(function()
            exports['qs-smartphone']:SendMail({ targetSource = source, subject = mail.subject, body = mail.message,
                fromName = mail.senderName, fromEmail = mail.sender, push = true })
        end)
        if ok then return true end
        if not exports['qs-smartphone']:hasEmailAccount(source) then return false end
        exports['qs-smartphone']:sendNewMail(source, { sender = mail.senderName, subject = mail.subject, message = mail.message, button = {} })
        return true
    end,

    -- High Phone (docs.high-scripts.com)
    ['high-phone'] = function(source, mail)
        local account = exports['high-phone']:getPlayerMailAccount(source)
        if not account or not account.address then return false end
        exports['high-phone']:sendMail({ sender = mail.sender, recipients = { account.address }, subject = mail.subject, content = mail.message })
        return true
    end,

    -- GKS Phone v1 / v2 (docs.gkshop.org)
    ['gksphone'] = function(source, mail)
        exports['gksphone']:SendNewMail(source, { sender = mail.senderName, image = '/html/img/icons/mail.png', subject = mail.subject, message = mail.message })
        return true
    end,

    -- Y Series: yPhone / yFlip (teamsgg.dev docs)
    ['yseries'] = function(source, mail)
        exports.yseries:SendMail({ title = mail.subject, sender = mail.sender, senderDisplayName = mail.senderName, content = mail.message }, 'source', source)
        return true
    end,

    -- RoadPhone / RoadPhone Pro (docs.roadshop.org): by framework identifier
    ['roadphone'] = function(source, mail)
        if not mail.identifier then return false end
        exports['roadphone']:sendMailOffline(mail.identifier, { senderMail = mail.sender, subject = mail.subject, message = mail.message })
        return true
    end,

    -- okokPhone (fivemphone.com docs)
    ['okokPhone'] = function(source, mail)
        local address = exports.okokPhone:getEmailAddressFromSource(source)
        if not address then return false end
        return exports.okokPhone:sendEmail({ sender = mail.sender, recipients = { address }, subject = mail.subject, body = mail.message }) ~= false
    end,

    -- sd-phone (github.com/Samuels-Development/sd-phone)
    ['sd-phone'] = function(source, mail)
        local accounts = exports['sd-phone']:getMailAccounts(source)
        local account = accounts and accounts[1]
        if not account then return false end
        exports['sd-phone']:sendMail({ to = account.email, subject = mail.subject, body = mail.message, from = { name = mail.senderName, email = mail.sender } })
        return true
    end,

    -- NPWD (no mail app): an SMS
    ['npwd'] = function(source, mail)
        local number = exports.npwd:getPhoneNumber(source)
        if not number then return false end
        exports.npwd:emitMessage({ senderNumber = mail.senderName, targetNumber = number, message = mail.text })
        return true
    end,

    -- qb-phone / Renewed's qb-phone (QBCore, by citizenid; works for online players too)
    ['qb-phone'] = function(source, mail)
        if not mail.identifier then return false end
        exports['qb-phone']:sendNewMailToOffline(mail.identifier, { sender = mail.senderName, subject = mail.subject, message = mail.message })
        return true
    end,

    -- OXLYN Advanced Phone System (docs.oxlynsoftware.com): the Courier (mail) app
    ['oxlyn_phone'] = function(source, mail)
        if not exports['oxlyn_phone']:GetNumber(source) then return false end
        exports['oxlyn_phone']:sendMail(source, mail.senderName, mail.subject, mail.message, mail.sender)
        return true
    end,

    -- piotreq_phone (pScripts, no mail app): an SMS
    ['piotreq_phone'] = function(source, mail)
        local number = mail.identifier and exports['piotreq_phone']:GetNumberFromIdentifier(mail.identifier)
        if not number then return false end
        exports['piotreq_phone']:SendMessage({ sender = mail.senderName, receiver = number, content = mail.text,
            notify = { title = mail.senderName, time = os.date('%H:%M'), text = mail.subject } })
        return true
    end,
}
