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