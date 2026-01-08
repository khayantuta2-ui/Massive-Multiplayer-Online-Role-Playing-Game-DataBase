CREATE OR ALTER VIEW accounts_report
AS
SELECT 
    a.AccountID,
    a.AccountName,
    a.Email,
    a.SubscriptionEndDate,
    c.CharacterID,
    c.CharacterName,
    c.Team,
    c.SkillLevel,
    i.SlotNumber,
    itm.ItemName,
    itm.Itemype,
    itm.Rarity,
    i.Quantity

FROM Accounts a --Base for account info
INNER JOIN Characters c --Only include accounts that have characters
    ON a.AccountID = c.AccountID
LEFT JOIN Inventory i --Show characters with or without inventory items
    ON c.CharacterID = i.CharacterID
LEFT JOIN items itm --ttach item details
    ON i.ItemID = itm.ItemID
WHERE a.IsBlocked = 0; --Only active accounts are shown
GO

SELECT * FROM accounts_report;