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
