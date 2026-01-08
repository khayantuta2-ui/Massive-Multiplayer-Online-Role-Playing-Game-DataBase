USE Tropizum0

INSERT INTO Accounts (AccountName, Email, IsBlocked, SubscriptionEndDate, DateCreated) --Adds accounts with user names, blocked status, subscription end dates and the dates they where created
VALUES	('Django','Django@gmail.com',1,'2025-08-25','2025-06-19'),
		('Ingelo','Ingelo@gmail.com',0,'2025-06-16','2025-04-28'),
		('Mickey','Mickey@gmail.com',1,'2025-03-17','2025-04-14'),
		('Raji','Raji@gmail.com',1,'2025-05-16','2025-07-13'),
		('Amal', 'Amal@gmail.com',0, '2025-04-13','2025-06-25');

GO

INSERT INTO Characters (CharacterName, Team, SkillLevel, DateCreated) -- Creates 5 characters
VALUES	('will','JaJeo',8,'2025-06-14'),
		('Sasha', 'Imual',9,'2025-04-21'),
		('Eren','Scouts',5,'2025-06-10'),
		('Ervin','Scouts',6,'2025-06-05'),
		('Tate','JaJeo',9,'2025-04-12');

GO

INSERT INTO Items (ItemName, ItemType, Rarity) --Defines 5 different items with how rare they are
VALUES	('Reversal Fluid', 'consumable', 'Common'),
		('Dagger of Balfast', 'Weapon',  'Epic'),
		('Death Potion', 'consumable', 'Rare'),
		('Sword', 'Weapon', 'Uncommon'),
		('Gloves of Mystics', 'Weapon', 'Common')
GO

INSERT INTO Inventory (CharacterID, SlotNumber, ItemID) --Places items into inventories in specific slots
VALUES	(05, 01, 08),
		(06, 02, 09),
		(07, 03, 10),
		(08, 04, 11),
		(09, 05, 12);
GO

INSERT INTO Errors (ErrorType, ErrorMessage) --Tries to log errors
VALUES	('LoginError', 'Invalid password'),
		('PaymentError', 'Failed Subscription Payment');
GO