--Account Table

CREATE TABLE Accounts (
AccountID INT PRIMARY KEY IDENTITY (999,1), --Unique identifier for each account. Starts at 999 and increases by 1
AccountName NVARCHAR(50) UNIQUE NOT NULL, --Username and must be unique and cannot be null
Email NVARCHAR(100), -- email address for contact
IsBlocked BIT DEFAULT 0, --0 = active, 1 = blocked
SubscriptionEndDate DATE NOT NULL, --Date the account’s subscription expires
DateCreated DATETIME DEFAULT GETDATE(), -- records when the account was created
CHECK (SubscriptionEndDate >= GETDATE() OR IsBlocked = 1) --checks if subscription is still valid or the account is blocked
);

--Character Table

CREATE TABLE Characters (
CharacterID INT PRIMARY KEY IDENTITY(1,1), 
AccountID INT NOT NULL, --links each character to its owner 
CharacterName NVARCHAR(50) NOT NULL, -- Name of the character 
Team NVARCHAR(30), --Grouping the characters as a team
SkillLevel INT DEFAULT 1,
DateCreated DATETIME DEFAULT GETDATE (),
Foreign KEY (AccountID) REFERENCES Accounts(AccountID),
CHECK (SkillLevel >= 1),
UNIQUE (AccountID, CharacterName) --Prevents duplicate character names under the same account
);

--Item Table

CREATE TABLE Items (
ItemID INT PRIMARY KEY IDENTITY(1,1),
ItemName NVARCHAR(50) NOT NULL, --name of the item
ItemType NVARCHAR(30), --type of item
Rarity NVARCHAR(20),
CHECK (Rarity IN ('Common','Uncommon','Rare','Epic'))
);

--Inventory Table

CREATE TABLE Inventory (
InventoryID INT PRIMARY KEY IDENTITY(1,1),
CharacterID INT NOT NULL, --it links item ownership to a specific character
SlotNumber INT NOT NULL, --
ItemID INT NOT NULL,
Quantity INT DEFAULT 1,
FOREIGN KEY(CharacterID) REFERENCES Characters(CharacterID),
FOREIGN KEY(ItemID) REFERENCES Items(ItemID),
CHECK(SlotNumber BETWEEN 1 AND 8),
CHECK(Quantity >= 1),
UNIQUE(CharacterID,SlotNumber) --prevents a character from having two items in the same slot
);

--ErrorLog Table

CREATE TABLE Errors (
ErrorID INT PRIMARY KEY IDENTITY(1,1),
ErrorType NVARCHAR(50) NOT NULL, --The type of error
ErrorMessage NVARCHAR(255) NOT NULL, --the description of the error
Timestamp DATETIME DEFAULT GETDATE(),
AccountID INT, --links to the account where the error happened
FOREIGN KEY (AccountID) REFERENCES Accounts(AccountID)
);

