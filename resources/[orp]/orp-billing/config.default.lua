-- orp-billing settings
Config = {
    -- Jobs that may send invoices, with the highest amount per invoice. The job needs a society
    -- account in orp-core (society = true); paid invoices go there. Police write fines in orp-police.
    BillingJobs = {
        ambulance = { max = 5000 },
        mechanic  = { max = 10000 },
        taxi      = { max = 1000 },
        electrician = { max = 15000 },
    },
    -- Part of each paid invoice that goes to the employee who sent it, in percent (0 = all to the job)
    CommissionPercent = 10,
    -- Metres between sender and customer
    BillDistance = 10,
    -- Most unpaid invoices one player can have (stops invoice spam)
    MaxOpenBills = 10,
}
