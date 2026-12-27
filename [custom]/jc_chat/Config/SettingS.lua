Config = Config or {}

Config.Groups = { -- Groups that count as admin (staff chat, /chatadmin, /clearall). The ace 'jc_chat.admin' only gives access to /chatadmin
  esx = { 'superadmin', 'admin', 'owner' }, -- ESX groups
  qb  = { 'god', 'admin' } -- QBCore permissions
}

Config.AntiSpam = { -- Blocks messages with HTML or malicious code
  webhook = 'WEBHOOK_HERE', -- Discord webhook where blocked messages are reported
  enabled = true, -- Enable the anti-spam filter
  logToConsole = true, -- Also print blocked messages in the server console
  exemptAdmins = false -- true: admins are not checked by the filter
}

Config.Profanity = { -- Blocks messages with insults (each command can turn it on or off in /chatadmin)
  webhook = 'WEBHOOK_HERE', -- Discord webhook where blocked messages are reported
  enabled = true, -- Enable the word filter
  blockedWords = { -- Blocked words and phrases (not case sensitive)
    'puta','mierda','pendejo','cabrón','gilipollas','imbecil','idiota',
    'negro','marica','perra','concha','hdp','maricon','puto','zorra',
    'cagon','culero','pelotudo','pendeja','tarado','estupido','mongolo',
    'hijo de puta','hijoputa','hijo de perra','hijo de la gran puta',
    'concha de tu madre','conchetumadre','pajero','boludo','forro','chupapija',
    'malparido','carapolla','polla','coño','puta madre','putamadre',
    'hijueputa','hijo e puta','la concha de tu madre','conchetumare',
    'culiao','culiado','qliao','qlo','weon','huevon','mamon','pinga','pene','pito','nabo',
    'choto','carechimba','caremonda','malnacido','desgraciado','cabronazo',
    'putita','putazo','puton','zorrita','gil','baboso','estupida','patan',
    'ptm','lpm','ctm','vrg',

    'fuck','fucking','motherfucker','mf','wtf','shit','bitch','cunt','dick',
    'pussy','asshole','bastard','jerk','retard','retarded','whore','slut',
    'son of a bitch','sonofabitch','s.o.b.','sob','idiot','moron','dumbass',
    'jackass','dickhead','imbecile','stupid', 'faggot','fag','homo','nigger','nigga',
    'cocksucker','prick','cock','penis','twat','wanker','jerkoff','jerk-off',
    'shithead','dickface','fuckface','scumbag'
  },
  exemptAdmins = false -- true: admins are not checked by the filter
}

Config.Logs = { -- Discord logs. Every chat command is always logged to the main webhook
  webhook = 'WEBHOOK_HERE', -- Main Discord webhook for the logs
  chat = true, -- Normal chat messages.
  admin = true, -- Staff chat
  private = true, -- Private messages, with the recipient
  clear = true,
  panel = true -- Commands created, edited or deleted in /chatadmin
}
