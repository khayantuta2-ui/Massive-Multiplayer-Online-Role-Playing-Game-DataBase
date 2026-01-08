CREATE OR ALTER VIEW vw_top_accounts_by_characters -- Shows each account with how many characters it owns, it's sorted with the most characters
AS
SELECT 
    a.AccountID,
    a.AccountName,
    COUNT(c.CharacterID) AS character_count
FROM Account a
LEFT JOIN Character c
    ON a.AccountID = c.AccountID
GROUP BY a.AccountID, a.AccountName;
GO

SELECT * FROM vw_top_accounts_by_characters ORDER BY character_count DESC;

CREATE OR ALTER VIEW vw_most_common_items -- Aggregates all the items across inventories, Showing which items are more in the game
AS
SELECT 
    itm.ItemID,
    itm.ItemName,
    itm.ItemType,
    itm.Rarity,
    SUM(i.Quantity) AS total_quantity
FROM Items itm
INNER JOIN Inventory i
    ON itm.ItemID = i.ItemID
GROUP BY itm.ItemID, itm.ItemName, itm.ItemType, itm.Rarity;
GO

SELECT * FROM vw_most_common_items ORDER BY total_quantity DESC; 

--Show all accounts that are blocked
CREATE OR ALTER VIEW vw_blocked_accounts -- lists all the accounts that are blocked
AS 
SELECT 
    AccountID,
    AccountName,
    Email,
    SubscriptionDate,
    DateCreated
FROM Account
WHERE IsBlocked = 1;
GO

SELECT * FROM vw_blocked_accounts;

-- Show the top 20 characters based on highest skill level
CREATE OR ALTER VIEW vw_top20_characters_by_skill
AS
SELECT TOP 20
    c.CharacterID,
    c.CharacterName,
    c.Team,
    c.Skilllevel,
    a.AccountName
FROM character c
INNER JOIN Account a
    ON c.AccountID = a.AccountID
ORDER BY c.SkillLevel DESC, c.DateCreated ASC;
GO
SELECT * FROM vw_top20_characters_by_skill;


-- Show the top 20 biggest stacks of items across all inventories
CREATE OR ALTER VIEW vw_top_stacked_items
AS
SELECT TOP 20
    i.InventoryID,
    c.CharacterName,
    itm.ItemName,
    i.Quantity,
    i.SlotNumber
FROM Inventory i
INNER JOIN character c
    ON i.CharacterID = c.CharacterID
INNER JOIN Item itm
    ON i.ItemID = itm.ItemID
ORDER BY i.Quantity DESC;
GO

SELECT * FROM vw_top_stacked_items;

-- Show items ranked by total quantity across all characters' inventories
CREATE OR ALTER VIEW vw_most_popular_items
AS
SELECT 
    itm.ItemID,
    itm.ItemName,
    itm.ItemType,
    itm.Rarity,
    SUM(i.Quantity) AS total_quantity
FROM Item itm
INNER JOIN Inventory i
    ON itm.Itemid = Itemid
GROUP BY itm.ItemID, itm.ItemName, itm.ItemType, itm.Rarity
ORDER BY total_quantity DESC;
GO

SELECT * FROM vw_most_popular_items;
