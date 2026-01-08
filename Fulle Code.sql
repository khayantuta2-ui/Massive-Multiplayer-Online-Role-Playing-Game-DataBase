--Account Table

CREATE TABLE Accounts (
AccountID INT PRIMARY KEY IDENTITY (999,1),
AccountName NVARCHAR(50) UNIQUE NOT NULL,
Email NVARCHAR(100),
IsBlocked BIT DEFAULT 0,
SubscriptionEndDate DATE NOT NULL,
DateCreated DATETIME DEFAULT GETDATE(),
CHECK (SubscriptionEndDate >= GETDATE() OR IsBlocked = 1)
);

--Character Table

CREATE TABLE Characters (
CharacterID INT PRIMARY KEY IDENTITY(1,1),
AccountID INT NOT NULL,
CharacterName NVARCHAR(50) NOT NULL,
Team NVARCHAR(30),
SkillLevel INT DEFAULT 1,
DateCreated DATETIME DEFAULT GETDATE (),
Foreign KEY (AccountID) REFERENCES Accounts(AccountID),
CHECK (SkillLevel >= 1),
UNIQUE (AccountID, CharacterName)
);

--Item Table

CREATE TABLE Items (
ItemID INT PRIMARY KEY IDENTITY(1,1),
ItemName NVARCHAR(50) NOT NULL,
ItemType NVARCHAR(30),
Rarity NVARCHAR(20),
CHECK (Rarity IN ('Common','Uncommon','Rare','Epic'))
);

--Inventory Table

CREATE TABLE Inventory (
InventoryID INT PRIMARY KEY IDENTITY(1,1),
CharacterID INT NOT NULL,
SlotNumber INT NOT NULL,
ItemID INT NOT NULL,
Quantity INT DEFAULT 1,
FOREIGN KEY(CharacterID) REFERENCES Characters(CharacterID),
FOREIGN KEY(ItemID) REFERENCES Items(ItemID),
CHECK(SlotNumber BETWEEN 1 AND 8),
CHECK(Quantity >= 1),
UNIQUE(CharacterID,SlotNumber)
);

--ErrorLog Table

CREATE TABLE Errors (
ErrorID INT PRIMARY KEY IDENTITY(1,1),
ErrorType NVARCHAR(50) NOT NULL,
ErrorMessage NVARCHAR(255) NOT NULL,
Timestamp DATETIME DEFAULT GETDATE(),
AccountID INT,
FOREIGN KEY (AccountID) REFERENCES Accounts(AccountID)
);

USE Tropizum0

INSERT INTO Accounts (AccountName, Email, IsBlocked, SubscriptionDate, DateCreated)
VALUES	('Django','Django@gmail.com',1,'2025-08-25','2025-06-19'),
		('Ingelo','Ingelo@gmail.com,',0,'2025-06-16','2025-04-28'),
		('Mickey','Mickey@gmail.com',1,'2025-03-17','2025-04-14'),
		('Raji','Raji@gmail.com',1,'2025-05-16','2025-07-13'),
		('Amal', 'Amal@gmail.com',0, '2025-04-13','2025-06-25');

GO

INSERT INTO Characters (CharacterName, Team, SkillLevel, DateCreated)
VALUES	('will','JaJeo',8,'2025-06-14'),
		('Sasha', 'Imual',9,'2025-04-21'),
		('Eren','Scouts',5,'2025-06-10'),
		('Ervin','Scouts',6,'2025-06-05'),
		('Tate','Jajeo',9,'205-04-12');

GO

INSERT INTO Items (ItemName, ItemType, Rarity)
VALUES	('Reversal Fluid', 'consumable', 'common'),
		('Dagger of Balfast', 'Weapon',  'Epic'),
		('Death Potion', 'consumable', 'Rare'),
		('Sword', 'Weapon', 'Common'),
		('Gloves of Mystics', 'Weapon', 'Common')
GO

INSERT INTO Inventory (InventoryID, CharacterID, Slot, ItemID)
VALUES	(01, 05, 01, 08),
		(02, 06, 02, 09),
		(03, 07, 03, 10),
		(04, 08, 04, 11),
		(05, 09, 05, 12);
GO

INSERT INTO Errors (ErrorType, ErrorMessage, Timestamp)
VALUES	('LoginError', 'Invalid password', 1),
		('PaymentError', 'Failed Subscription Payment', 2);
GO

Select * FROM Accounts
Select * FROM Characters
Select * FROM Items
Select * FROM Inventory
Select * FROM Errors

--Register new account
CREATE OR ALTER PROCEDURE CreateAccount
		@AccountName NVARCHAR(50),
		@Email NVARCHAR(100),
		@Subscription Date
		
AS
BEGIN

--Validation: AccountName must be unique
	IF EXISTS (SELECT 1 FROM Account WHERE AccountName = @AccountName)
	BEGIN
		RAISERROR('Account name already exists. Please choose another.', 16, 1);
		RETURN;
END

--Validation: email must be unique
IF EXISTS (SELECT 1 FROM Account WHERE Email = @EMAIL)
BEGIN
	RAISERROR('Email already exists. Please use another.', 16, 1);
	RETURN;
END

--Insert new account
INSERT INTO Account (AccountName, Email, SubscriptionDate)
VALUES (@AccountName, @Email, @SubscriptionDate);

--Return the new AccountID
DECLARE @NewAccountID INT = SCOPE_IDENTITY();

PRINT 'New account created successfully with AccountID = ' + CAST(@NewAccountID AS NVARCHAR(10));
END
GO

CREATE OR ALTER PROCEDURE DeleteAccount
    @AccountID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if account exists
    IF NOT EXISTS (SELECT 1 FROM account WHERE AccountID = @AccountID)
    BEGIN
        RAISERROR('Account with the specified ID does not exist.', 16, 1);
        RETURN;
    END

    -- Delete account (Will remove characters, inventory, and errors)
    DELETE FROM Account
    WHERE AccountID = @AccountID;

    PRINT 'Account and all related records deleted successfully.';
END
GO

CREATE OR ALTER TRIGGER expired_accounts
ON Account
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE a
    SET IsBlocked = 1
    FROM Account a
    INNER JOIN inserted i ON a.accountid = i.AccountID
    WHERE a.SubscriptionDate < CAST(GETDATE() AS DATE);
END
GO

CREATE OR ALTER TRIGGER character_deletion
ON character
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Errors (Errortype, ErrorMessage, AccountID)
    SELECT 
        'CharacterDeletion',
        'Character ' + d.CharacterName + ' was deleted.',
        d.AccountID
    FROM deleted d;
END
GO

CREATE OR ALTER VIEW accounts_report
AS
SELECT 
    a.AccountID,
    a.AccountName,
    a.Email,
    a.SubscriptionDate,
    c.CharacterID,
    c.CharacterName,
    c.Team,
    c.SkillLevel,
    i.Slot,
    itm.ItemName,
    itm.ItemYype,
    itm.Rarity,
    i.Quantity
FROM Account a
INNER JOIN Characters c
    ON a.AccountID = c.AccountID
LEFT JOIN Inventory i
    ON c.CharacterID = i.CharacterID
LEFT JOIN item itm
    ON i.ItemID = itm.ItemID
WHERE a.IsBlocked = 0;
GO

SELECT * FROM accounts_report;

CREATE OR ALTER VIEW vw_top_accounts_by_characters
AS
SELECT 
    a.AccountID,
    a.AccountName,
    COUNT(c.CharacterID) AS character_count
FROM account a
LEFT JOIN Character c
    ON a.AccountID = c.accountid
GROUP BY a.AccountID, a.accountname;
GO

SELECT * FROM vw_top_accounts_by_characters ORDER BY character_count DESC;

CREATE OR ALTER VIEW vw_most_common_items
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
CREATE OR ALTER VIEW vw_blocked_accounts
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
    i.Slot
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
-- Index to speed up lookups by account name
CREATE INDEX idx_account_accountname
    ON Accounts(AccountName);

-- Index on email to quickly check for duplicates during registration
CREATE INDEX idx_account_email
    ON Accounts(Email);

-- Index to quickly get all characters for a given account
CREATE INDEX idx_character_accountid
    ON characters(AccountID);

-- Index to speed up leaderboard queries by skilllevel
CREATE INDEX idx_character_skilllevel
    ON characters(SkillLevel);

-- Index to speed up queries fetching inventory by character
CREATE INDEX idx_inventory_characterid
    ON Inventorys(CharacterID);

-- Composite index to enforce quick lookups of items in specific slots
CREATE INDEX idx_inventory_character_slot
    ON Inventorys(CharacterID, slot);

-- Index to help reports involving item popularity
CREATE INDEX idx_inventory_itemid
    ON Inventorys(ItemID);

-- Index to speed up searches by item name
CREATE INDEX idx_item_itemname
    ON Item(ItemName);

-- Index to optimize queries grouped by type and rarity
CREATE INDEX idx_item_type_rarity
    ON item(ItemType, Rarity);

-- Index to speed up searches by item name
CREATE INDEX idx_item_itemname
    ON Item(ItemName);

-- Index to optimize queries grouped by type and rarity
CREATE INDEX idx_item_type_rarity
    ON Item(ItemType, Rarity);
