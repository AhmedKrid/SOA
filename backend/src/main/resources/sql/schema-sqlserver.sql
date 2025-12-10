-- ============================================
-- PartySnap Database Schema - SQL Server Version
-- FIXED: Removed multiple cascade paths issue
-- ============================================

-- Drop tables if they exist (for clean recreation)
IF OBJECT_ID('party_stories', 'U') IS NOT NULL DROP TABLE party_stories;
IF OBJECT_ID('photos', 'U') IS NOT NULL DROP TABLE photos;
IF OBJECT_ID('guests', 'U') IS NOT NULL DROP TABLE guests;
IF OBJECT_ID('parties', 'U') IS NOT NULL DROP TABLE parties;
GO

PRINT 'Dropped existing tables (if any)';
GO

-- ============================================
-- Table: parties
-- Stores party/event information
-- ============================================
CREATE TABLE parties (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(255) NOT NULL,
    host_name NVARCHAR(255),
    event_date DATETIME2,
    qr_code NVARCHAR(MAX),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);

-- Create indexes for parties
CREATE INDEX idx_event_date ON parties(event_date);
CREATE INDEX idx_host_name ON parties(host_name);
GO

PRINT 'Created table: parties';
GO

-- ============================================
-- Table: guests
-- Stores guest information for each party
-- ============================================
CREATE TABLE guests (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(255) NOT NULL,
    party_id BIGINT,
    created_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT FK_guests_party FOREIGN KEY (party_id) 
        REFERENCES parties(id) ON DELETE CASCADE
);

-- Create indexes for guests
CREATE INDEX idx_party_id ON guests(party_id);
CREATE INDEX idx_guest_name ON guests(name);
GO

PRINT 'Created table: guests';
GO

-- ============================================
-- Table: photos
-- Stores photos uploaded by guests
-- NOTE: guest_id uses NO ACTION to avoid multiple cascade paths
-- ============================================
CREATE TABLE photos (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    image_url NVARCHAR(500) NOT NULL,
    base64_content NVARCHAR(MAX),
    captured_at DATETIME2,
    party_id BIGINT,
    guest_id BIGINT,
    created_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT FK_photos_party FOREIGN KEY (party_id) 
        REFERENCES parties(id) ON DELETE CASCADE,
    CONSTRAINT FK_photos_guest FOREIGN KEY (guest_id) 
        REFERENCES guests(id) ON DELETE NO ACTION
);

-- Create indexes for photos
CREATE INDEX idx_photos_party_id ON photos(party_id);
CREATE INDEX idx_photos_guest_id ON photos(guest_id);
CREATE INDEX idx_captured_at ON photos(captured_at);
GO

PRINT 'Created table: photos';
GO

-- ============================================
-- Table: party_stories
-- Stores aggregated story/album for each party
-- ============================================
CREATE TABLE party_stories (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    party_id BIGINT UNIQUE,
    title NVARCHAR(255),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT FK_party_stories_party FOREIGN KEY (party_id) 
        REFERENCES parties(id) ON DELETE CASCADE
);

-- Create index for party_stories
CREATE INDEX idx_party_stories_party_id ON party_stories(party_id);
GO

PRINT 'Created table: party_stories';
GO

-- ============================================
-- Create trigger for updated_at on parties
-- ============================================
CREATE TRIGGER trg_parties_updated_at
ON parties
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE parties
    SET updated_at = GETDATE()
    FROM parties p
    INNER JOIN inserted i ON p.id = i.id;
END;
GO

PRINT 'Created trigger: trg_parties_updated_at';
GO

-- ============================================
-- Create trigger for updated_at on party_stories
-- ============================================
CREATE TRIGGER trg_party_stories_updated_at
ON party_stories
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE party_stories
    SET updated_at = GETDATE()
    FROM party_stories ps
    INNER JOIN inserted i ON ps.id = i.id;
END;
GO

PRINT 'Created trigger: trg_party_stories_updated_at';
GO

-- ============================================
-- Verify tables were created
-- ============================================
PRINT '';
PRINT '===========================================';
PRINT 'Database Schema Created Successfully!';
PRINT '===========================================';
PRINT '';
PRINT 'Tables created:';
SELECT 
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

-- ============================================
-- Show table structure
-- ============================================
PRINT '';
PRINT 'Table: parties';
EXEC sp_columns parties;
GO

PRINT '';
PRINT 'Table: guests';
EXEC sp_columns guests;
GO

PRINT '';
PRINT 'Table: photos';
EXEC sp_columns photos;
GO

PRINT '';
PRINT 'Table: party_stories';
EXEC sp_columns party_stories;
GO

PRINT '';
PRINT '===========================================';
PRINT 'PartySnap database is ready to use!';
PRINT '===========================================';
GO
