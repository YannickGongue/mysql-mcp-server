/* ============================================================
   Reference pattern for one table. Copy the shape for every
   table; replace Customer / its columns with the real ones.
   ============================================================ */

-- ---------- Table (goes in 02_tables.sql) ----------
IF OBJECT_ID(N'dbo.Customer', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Customer
    (
        CustomerId  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customer PRIMARY KEY,
        FullName    NVARCHAR(150)     NOT NULL,
        Email       NVARCHAR(255)     NOT NULL CONSTRAINT UQ_Customer_Email UNIQUE,
        Phone       NVARCHAR(30)      NULL,
        IsActive    BIT               NOT NULL CONSTRAINT DF_Customer_IsActive DEFAULT (1),
        CreatedAt   DATETIME2(0)      NOT NULL CONSTRAINT DF_Customer_CreatedAt DEFAULT (SYSUTCDATETIME()),
        UpdatedAt   DATETIME2(0)      NULL,
        RowVer      ROWVERSION        NOT NULL
    );
END
GO

-- ---------- CRUD procedures (go in 03_crud_procedures.sql) ----------

-- CREATE
CREATE OR ALTER PROCEDURE dbo.usp_Customer_Create
    @FullName NVARCHAR(150),
    @Email    NVARCHAR(255),
    @Phone    NVARCHAR(30) = NULL,
    @IsActive BIT          = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        INSERT INTO dbo.Customer (FullName, Email, Phone, IsActive)
        OUTPUT INSERTED.CustomerId, INSERTED.FullName, INSERTED.Email, INSERTED.Phone,
               INSERTED.IsActive, INSERTED.CreatedAt, INSERTED.UpdatedAt, INSERTED.RowVer
        VALUES (@FullName, @Email, @Phone, @IsActive);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

-- READ one
CREATE OR ALTER PROCEDURE dbo.usp_Customer_GetById
    @CustomerId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CustomerId, FullName, Email, Phone, IsActive, CreatedAt, UpdatedAt, RowVer
    FROM dbo.Customer
    WHERE CustomerId = @CustomerId;
END
GO

-- READ many (paged, optional search)
CREATE OR ALTER PROCEDURE dbo.usp_Customer_List
    @Search     NVARCHAR(150) = NULL,
    @PageNumber INT           = 1,
    @PageSize   INT           = 50
AS
BEGIN
    SET NOCOUNT ON;
    IF @PageNumber < 1 SET @PageNumber = 1;
    IF @PageSize   < 1 OR @PageSize > 500 SET @PageSize = 50;

    SELECT CustomerId, FullName, Email, Phone, IsActive, CreatedAt, UpdatedAt, RowVer,
           COUNT(*) OVER () AS TotalCount
    FROM dbo.Customer
    WHERE @Search IS NULL
       OR FullName LIKE N'%' + @Search + N'%'
       OR Email    LIKE N'%' + @Search + N'%'
    ORDER BY FullName, CustomerId
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

-- UPDATE (optimistic concurrency via RowVer)
CREATE OR ALTER PROCEDURE dbo.usp_Customer_Update
    @CustomerId INT,
    @FullName   NVARCHAR(150),
    @Email      NVARCHAR(255),
    @Phone      NVARCHAR(30) = NULL,
    @IsActive   BIT,
    @RowVer     BINARY(8)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Customer WITH (UPDLOCK, HOLDLOCK) WHERE CustomerId = @CustomerId)
            THROW 50001, N'Customer not found.', 1;

        UPDATE dbo.Customer
        SET FullName  = @FullName,
            Email     = @Email,
            Phone     = @Phone,
            IsActive  = @IsActive,
            UpdatedAt = SYSUTCDATETIME()
        OUTPUT INSERTED.CustomerId, INSERTED.FullName, INSERTED.Email, INSERTED.Phone,
               INSERTED.IsActive, INSERTED.CreatedAt, INSERTED.UpdatedAt, INSERTED.RowVer
        WHERE CustomerId = @CustomerId
          AND RowVer     = @RowVer;

        IF @@ROWCOUNT = 0
            THROW 50002, N'Customer was changed by someone else. Reload it and try again.', 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- DELETE
CREATE OR ALTER PROCEDURE dbo.usp_Customer_Delete
    @CustomerId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        DELETE FROM dbo.Customer
        OUTPUT DELETED.CustomerId
        WHERE CustomerId = @CustomerId;

        IF @@ROWCOUNT = 0
            THROW 50001, N'Customer not found.', 1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() = 547  -- foreign key violation
            THROW 50003, N'Customer cannot be deleted: other records still reference it.', 1;
        THROW;
    END CATCH
END
GO

-- ---------- Test calls (go in 05_tests.sql) ----------
/*
DECLARE @id INT, @rv BINARY(8);
DECLARE @t TABLE (CustomerId INT, FullName NVARCHAR(150), Email NVARCHAR(255), Phone NVARCHAR(30),
                  IsActive BIT, CreatedAt DATETIME2(0), UpdatedAt DATETIME2(0), RowVer BINARY(8));
INSERT INTO @t EXEC dbo.usp_Customer_Create @FullName = N'Test User', @Email = N'test.user@example.com';
SELECT @id = CustomerId, @rv = RowVer FROM @t;
EXEC dbo.usp_Customer_GetById @CustomerId = @id;
EXEC dbo.usp_Customer_List @Search = N'Test';
EXEC dbo.usp_Customer_Update @CustomerId = @id, @FullName = N'Test User 2', @Email = N'test.user@example.com',
                             @IsActive = 1, @RowVer = @rv;
EXEC dbo.usp_Customer_Delete @CustomerId = @id;
*/
