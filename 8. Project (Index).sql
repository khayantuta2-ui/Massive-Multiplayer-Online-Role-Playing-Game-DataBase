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
