# SQL Server Multiple Cascade Paths - Explanation & Fix

## ❌ The Problem

You encountered this error:
```
Msg 1785, Level 16, State 0, Line 53
Introducing FOREIGN KEY constraint 'FK_photos_guest' on table 'photos' 
may cause cycles or multiple cascade paths. Specify ON DELETE NO ACTION 
or ON UPDATE NO ACTION, or modify other FOREIGN KEY constraints.
```

## 🔍 Why This Happens

SQL Server doesn't allow multiple cascade paths to the same table. Here's what was happening:

```
parties (CASCADE DELETE)
   ↓
   ├─→ guests (CASCADE DELETE)
   │      ↓
   │   photos ← (SET NULL on guest delete)
   │
   └─→ photos ← (CASCADE DELETE on party delete)
```

When a **party** is deleted:
- Path 1: `parties` → CASCADE → `photos` (delete photos)
- Path 2: `parties` → CASCADE → `guests` → SET NULL → `photos` (set guest_id to NULL)

**SQL Server sees two different actions on the same table and rejects it!**

## ✅ The Fix

Changed the `guest_id` foreign key from `ON DELETE SET NULL` to `ON DELETE NO ACTION`:

```sql
-- BEFORE (caused error)
CONSTRAINT FK_photos_guest FOREIGN KEY (guest_id) 
    REFERENCES guests(id) ON DELETE SET NULL

-- AFTER (fixed)
CONSTRAINT FK_photos_guest FOREIGN KEY (guest_id) 
    REFERENCES guests(id) ON DELETE NO ACTION
```

## 📊 What This Means

### Cascade Behavior Now:

1. **When a PARTY is deleted:**
   - ✅ All related `guests` are CASCADE deleted
   - ✅ All related `photos` are CASCADE deleted
   - Result: Everything related to the party is removed

2. **When a GUEST is deleted:**
   - ⚠️ If the guest has photos, deletion will **FAIL** (NO ACTION)
   - You must delete the guest's photos first, OR
   - Set `guest_id` to NULL manually before deleting the guest

### Why This is Actually Better:

- **Data Integrity**: You won't accidentally orphan photos
- **Explicit Control**: You decide what to do with photos when removing a guest
- **Party Deletion Still Works**: The main use case (deleting entire party) works perfectly

## 🔧 Alternative Solutions

If you want different behavior, here are options:

### Option 1: Manual NULL Update (Current - Safest)
```sql
-- To delete a guest, first update their photos
UPDATE photos SET guest_id = NULL WHERE guest_id = @guestId;
DELETE FROM guests WHERE id = @guestId;
```

### Option 2: Use Triggers (More Complex)
```sql
CREATE TRIGGER trg_guest_delete
ON guests
INSTEAD OF DELETE
AS
BEGIN
    -- Set guest_id to NULL for photos
    UPDATE photos 
    SET guest_id = NULL 
    WHERE guest_id IN (SELECT id FROM deleted);
    
    -- Delete the guest
    DELETE FROM guests WHERE id IN (SELECT id FROM deleted);
END;
GO
```

### Option 3: Remove guest_id Cascade Entirely
```sql
-- Just keep the reference without any cascade
CONSTRAINT FK_photos_guest FOREIGN KEY (guest_id) 
    REFERENCES guests(id)
```

## 🎯 Recommended Approach (Current Implementation)

The current fix (`ON DELETE NO ACTION`) is the **best approach** because:

1. ✅ **Party deletion works perfectly** - Main use case
2. ✅ **Prevents accidental data loss** - Can't delete guest with photos
3. ✅ **Simple and predictable** - No hidden trigger logic
4. ✅ **Explicit control** - You decide what to do with orphaned photos

## 📝 Updated Schema File

I've updated `schema-sqlserver.sql` with:
- ✅ Fixed cascade path issue
- ✅ Added helpful PRINT statements
- ✅ Added table structure verification
- ✅ Ready to run without errors

## 🚀 Run the Fixed Schema

```bash
# Method 1: Using sqlcmd
sqlcmd -S localhost -d partysnap -U sa -P YourPassword -i src\main\resources\sql\schema-sqlserver.sql

# Method 2: Using SSMS
# 1. Open SSMS
# 2. Connect to your server
# 3. Open schema-sqlserver.sql
# 4. Press F5 to execute
```

You should see:
```
Dropped existing tables (if any)
Created table: parties
Created table: guests
Created table: photos
Created table: party_stories
Created trigger: trg_parties_updated_at
Created trigger: trg_party_stories_updated_at
Database Schema Created Successfully!
```

## ✅ Verification

After running the schema, verify:

```sql
-- Check tables exist
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- Check foreign keys
SELECT 
    fk.name AS ForeignKey,
    tp.name AS ParentTable,
    cp.name AS ParentColumn,
    tr.name AS ReferencedTable,
    cr.name AS ReferencedColumn,
    fk.delete_referential_action_desc AS DeleteAction
FROM sys.foreign_keys AS fk
INNER JOIN sys.tables AS tp ON fk.parent_object_id = tp.object_id
INNER JOIN sys.tables AS tr ON fk.referenced_object_id = tr.object_id
INNER JOIN sys.foreign_key_columns AS fkc ON fk.object_id = fkc.constraint_object_id
INNER JOIN sys.columns AS cp ON fkc.parent_column_id = cp.column_id AND fkc.parent_object_id = cp.object_id
INNER JOIN sys.columns AS cr ON fkc.referenced_column_id = cr.column_id AND fkc.referenced_object_id = cr.object_id
ORDER BY tp.name, fk.name;
```

Expected output:
```
FK_guests_party         guests          party_id    parties     id      CASCADE
FK_photos_party         photos          party_id    parties     id      CASCADE
FK_photos_guest         photos          guest_id    guests      id      NO_ACTION
FK_party_stories_party  party_stories   party_id    parties     id      CASCADE
```

---

**The schema is now fixed and ready to use! 🎉**
