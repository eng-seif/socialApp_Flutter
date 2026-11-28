/* =====================================================
   SocialVibe - Sample data (SQL Server)
   1) Run the backend once so the database and tables exist.
   2) Select your database in SSMS (not "master").
   3) Press Execute.
   Nothing is deleted. Safe to run more than once.
   ===================================================== */
SET NOCOUNT ON;

IF OBJECT_ID('Users') IS NULL OR OBJECT_ID('Posts') IS NULL OR OBJECT_ID('Stories') IS NULL
BEGIN
    PRINT N'Tables not found. Select the correct database and run the backend first.';
    RETURN;
END;

IF NOT EXISTS (SELECT 1 FROM Users)
BEGIN
    PRINT N'No users found. Register users from the app or Swagger, then run this file again.';
    RETURN;
END;

/* ---------- 1. User avatars (only empty ones) ---------- */
BEGIN TRY
    EXEC(N'
    UPDATE Users
    SET AvatarUrl = CONCAT(''https://i.pravatar.cc/300?u='', Id)
    WHERE AvatarUrl IS NULL OR AvatarUrl = '''';');
    PRINT N'Users: OK';
END TRY
BEGIN CATCH
    PRINT N'Users error: ' + ERROR_MESSAGE();
END CATCH;

/* ---------- 2. Posts (one per user) ---------- */
BEGIN TRY
    EXEC(N'
    INSERT INTO Posts (UserId, Caption, ImageUrl, Location, Category, CreatedAt)
    SELECT u.Id, c.Caption,
           CONCAT(''https://picsum.photos/seed/post'', u.Id, ''/600/400''),
           c.Location, ''General'', GETUTCDATE()
    FROM (SELECT Id, ROW_NUMBER() OVER (ORDER BY Id) AS RowNum FROM Users) AS u
    JOIN (VALUES
        (0, N''Started my morning with a long walk and a fresh cup of coffee. Simple moments make the day better. ☕'', N''Alexandria, Egypt''),
        (1, N''Spent the afternoon exploring new streets and taking photos. There is always something beautiful to discover. 📸'', N''Giza, Egypt''),
        (2, N''Finally finished the project I have been working on all week. Seeing it work made every hour worth it. 💻'', N''Luxor, Egypt''),
        (3, N''Had a wonderful dinner with close friends tonight. Good food and honest conversations are what I needed. 🍽️'', N''Aswan, Egypt''),
        (4, N''Watching the sunset after a busy day helps me clear my mind. I am grateful for these quiet moments. 🌅'', N''Cairo, Egypt'')
    ) AS c(Num, Caption, Location) ON c.Num = (u.RowNum - 1) % 5
    WHERE NOT EXISTS (SELECT 1 FROM Posts p WHERE p.UserId = u.Id AND p.Caption = c.Caption);');
    PRINT N'Posts: OK';
END TRY
BEGIN CATCH
    PRINT N'Posts error: ' + ERROR_MESSAGE();
END CATCH;

/* ---------- 3. Stories (one per user) ---------- */
BEGIN TRY
    EXEC(N'
    INSERT INTO Stories (UserId, ImageUrl, Caption, CreatedAt)
    SELECT u.Id,
           CONCAT(''https://picsum.photos/seed/story'', u.Id, ''/600/900''),
           N''Enjoying a beautiful day. ✨'', GETUTCDATE()
    FROM Users u
    WHERE NOT EXISTS (SELECT 1 FROM Stories s WHERE s.UserId = u.Id);');
    PRINT N'Stories: OK';
END TRY
BEGIN CATCH
    PRINT N'Stories error: ' + ERROR_MESSAGE();
END CATCH;

/* ---------- 4. Bookmarks (two users) ---------- */
IF OBJECT_ID('Bookmarks') IS NOT NULL
BEGIN
    BEGIN TRY
        DECLARE @cols NVARCHAR(100) = N'UserId, PostId';
        DECLARE @vals NVARCHAR(100) = N'u.Id, p.Id';

        IF COL_LENGTH('Bookmarks', 'CreatedAt') IS NOT NULL
        BEGIN
            SET @cols += N', CreatedAt';
            SET @vals += N', GETUTCDATE()';
        END;

        DECLARE @sql NVARCHAR(MAX) = N'
        INSERT INTO Bookmarks (' + @cols + N')
        SELECT ' + @vals + N'
        FROM (SELECT TOP 2 Id FROM Users ORDER BY Id) AS u
        CROSS APPLY (SELECT TOP 1 Id FROM Posts WHERE UserId = u.Id ORDER BY Id DESC) AS p
        WHERE NOT EXISTS (SELECT 1 FROM Bookmarks b WHERE b.UserId = u.Id AND b.PostId = p.Id);';

        EXEC sp_executesql @sql;
        PRINT N'Bookmarks: OK';
    END TRY
    BEGIN CATCH
        PRINT N'Bookmarks error: ' + ERROR_MESSAGE();
    END CATCH;
END
ELSE
    PRINT N'Bookmarks table not found, skipped.';

/* ---------- Check ---------- */
SELECT * FROM Users;
SELECT * FROM Posts;
SELECT * FROM Stories;
