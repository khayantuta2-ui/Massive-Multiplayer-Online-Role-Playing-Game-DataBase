CREATE OR ALTER TRIGGER expired_accounts --Creating a trigger
ON Account  --Trigger tied to the Accounts table
AFTER INSERT, UPDATE --The trigger fires automatically after any new account is inserted or an existing account is updated
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE a
    SET IsBlocked = 1
    FROM Account a
    INNER JOIN inserted i ON a.accountid = i.AccountID
    WHERE a.SubscriptionDate < CAST(GETDATE() AS DATE); --If the account’s subscription has expired, it automatically sets IsBlocked = 1
END
GO

CREATE OR ALTER TRIGGER character_deletion --Creates a trigger
ON character --this trigger is tied to the Characters table
AFTER DELETE --The trigger activates automatically after a character is deleted
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Errors (Errortype, ErrorMessage, AccountID) --It temporarily stores all rows that were deleted during the operation
    SELECT 
        'CharacterDeletion',
        'Character ' + d.CharacterName + ' was deleted.',
        d.AccountID
    FROM deleted d;
END
GO
