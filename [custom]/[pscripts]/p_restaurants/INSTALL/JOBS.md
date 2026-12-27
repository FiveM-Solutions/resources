# Jobs

Every restaurant is run by a job (`job` in its map file) with a society account. The maps that come with the script use
the jobs below. The **highest grade** of a job is the boss in the manager panel (`Config.Manager.permissions`), so keep
the owner grade the highest one. Skip the jobs your server already has, or change `job` in the map file to one you use.

## ESX (`jobs` / `job_grades` tables)
Run once, then restart the server (or refresh the jobs).

```sql
INSERT IGNORE INTO `jobs` (`name`, `label`, `whitelisted`) VALUES ('burgershot', 'Burger Shot', 0);
INSERT IGNORE INTO `jobs` (`name`, `label`, `whitelisted`) VALUES ('beanmachine', 'Bean Machine', 0);
INSERT IGNORE INTO `jobs` (`name`, `label`, `whitelisted`) VALUES ('aldente', 'Al Dente', 0);
INSERT IGNORE INTO `jobs` (`name`, `label`, `whitelisted`) VALUES ('luckyplucker', 'Lucky Plucker', 0);
INSERT IGNORE INTO `jobs` (`name`, `label`, `whitelisted`) VALUES ('hornys', 'Horny''s', 0);

INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`) VALUES
    ('burgershot', 0, 'trainee', 'Trainee', 20, '{}', '{}'),
    ('burgershot', 1, 'cashier', 'Cashier', 30, '{}', '{}'),
    ('burgershot', 2, 'cook', 'Cook', 40, '{}', '{}'),
    ('burgershot', 3, 'manager', 'Manager', 55, '{}', '{}'),
    ('burgershot', 4, 'boss', 'Owner', 70, '{}', '{}'),
    ('beanmachine', 0, 'trainee', 'Trainee', 20, '{}', '{}'),
    ('beanmachine', 1, 'cashier', 'Cashier', 30, '{}', '{}'),
    ('beanmachine', 2, 'cook', 'Cook', 40, '{}', '{}'),
    ('beanmachine', 3, 'manager', 'Manager', 55, '{}', '{}'),
    ('beanmachine', 4, 'boss', 'Owner', 70, '{}', '{}'),
    ('aldente', 0, 'trainee', 'Trainee', 20, '{}', '{}'),
    ('aldente', 1, 'cashier', 'Cashier', 30, '{}', '{}'),
    ('aldente', 2, 'cook', 'Cook', 40, '{}', '{}'),
    ('aldente', 3, 'manager', 'Manager', 55, '{}', '{}'),
    ('aldente', 4, 'boss', 'Owner', 70, '{}', '{}'),
    ('luckyplucker', 0, 'trainee', 'Trainee', 20, '{}', '{}'),
    ('luckyplucker', 1, 'cashier', 'Cashier', 30, '{}', '{}'),
    ('luckyplucker', 2, 'cook', 'Cook', 40, '{}', '{}'),
    ('luckyplucker', 3, 'manager', 'Manager', 55, '{}', '{}'),
    ('luckyplucker', 4, 'boss', 'Owner', 70, '{}', '{}'),
    ('hornys', 0, 'trainee', 'Trainee', 20, '{}', '{}'),
    ('hornys', 1, 'cashier', 'Cashier', 30, '{}', '{}'),
    ('hornys', 2, 'cook', 'Cook', 40, '{}', '{}'),
    ('hornys', 3, 'manager', 'Manager', 55, '{}', '{}'),
    ('hornys', 4, 'boss', 'Owner', 70, '{}', '{}');
```

The society account: `esx_society` / `esx_addonaccount` need an account `society_<job>` for each job (see your society
script), or whatever p_bridge's `Config.Society` points to.

## QBCore (`qb-core/shared/jobs.lua`) and Qbox (`qbx_core/shared/jobs.lua`)

```lua
    ['burgershot'] = {
        label = "Burger Shot", defaultDuty = true, offDutyPay = false,
        grades = {
            ['0'] = { name = 'Trainee', payment = 20 },
            ['1'] = { name = 'Cashier', payment = 30 },
            ['2'] = { name = 'Cook', payment = 40 },
            ['3'] = { name = 'Manager', payment = 55 },
            ['4'] = { name = 'Owner', isboss = true, payment = 70 },
        },
    },
    ['beanmachine'] = {
        label = "Bean Machine", defaultDuty = true, offDutyPay = false,
        grades = {
            ['0'] = { name = 'Trainee', payment = 20 },
            ['1'] = { name = 'Cashier', payment = 30 },
            ['2'] = { name = 'Cook', payment = 40 },
            ['3'] = { name = 'Manager', payment = 55 },
            ['4'] = { name = 'Owner', isboss = true, payment = 70 },
        },
    },
    ['aldente'] = {
        label = "Al Dente", defaultDuty = true, offDutyPay = false,
        grades = {
            ['0'] = { name = 'Trainee', payment = 20 },
            ['1'] = { name = 'Cashier', payment = 30 },
            ['2'] = { name = 'Cook', payment = 40 },
            ['3'] = { name = 'Manager', payment = 55 },
            ['4'] = { name = 'Owner', isboss = true, payment = 70 },
        },
    },
    ['luckyplucker'] = {
        label = "Lucky Plucker", defaultDuty = true, offDutyPay = false,
        grades = {
            ['0'] = { name = 'Trainee', payment = 20 },
            ['1'] = { name = 'Cashier', payment = 30 },
            ['2'] = { name = 'Cook', payment = 40 },
            ['3'] = { name = 'Manager', payment = 55 },
            ['4'] = { name = 'Owner', isboss = true, payment = 70 },
        },
    },
    ['hornys'] = {
        label = "Horny's", defaultDuty = true, offDutyPay = false,
        grades = {
            ['0'] = { name = 'Trainee', payment = 20 },
            ['1'] = { name = 'Cashier', payment = 30 },
            ['2'] = { name = 'Cook', payment = 40 },
            ['3'] = { name = 'Manager', payment = 55 },
            ['4'] = { name = 'Owner', isboss = true, payment = 70 },
        },
    },
```

The boss menu money is the job's society account in the society / banking script p_bridge uses.
