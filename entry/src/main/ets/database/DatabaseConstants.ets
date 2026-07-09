/**
 * Database constants: table names, column names, and SQL statements.
 */
export class DatabaseConstants {
  // ── Database ──
  static readonly DB_NAME: string = 'KnowledgeBase.db';
  static readonly DB_VERSION: number = 1;

  // ── Table Names ──
  static readonly TABLE_NOTES: string = 'notes';
  static readonly TABLE_CATEGORIES: string = 'categories';
  static readonly TABLE_TAGS: string = 'tags';
  static readonly TABLE_NOTE_TAG_REL: string = 'note_tag_rel';

  // ── Notes Columns ──
  static readonly COL_NOTE_ID: string = 'id';
  static readonly COL_NOTE_TITLE: string = 'title';
  static readonly COL_NOTE_CONTENT: string = 'content';
  static readonly COL_NOTE_SUMMARY: string = 'summary';
  static readonly COL_NOTE_CATEGORY_ID: string = 'category_id';
  static readonly COL_NOTE_IS_PINNED: string = 'is_pinned';
  static readonly COL_NOTE_CREATE_TIME: string = 'create_time';
  static readonly COL_NOTE_UPDATE_TIME: string = 'update_time';
  static readonly COL_NOTE_WORD_COUNT: string = 'word_count';
  static readonly COL_NOTE_TAGS: string = 'tags';

  // ── Categories Columns ──
  static readonly COL_CAT_ID: string = 'id';
  static readonly COL_CAT_NAME: string = 'name';
  static readonly COL_CAT_COLOR: string = 'color';
  static readonly COL_CAT_ICON: string = 'icon';
  static readonly COL_CAT_NOTE_COUNT: string = 'note_count';
  static readonly COL_CAT_CREATE_TIME: string = 'create_time';

  // ── Tags Columns ──
  static readonly COL_TAG_ID: string = 'id';
  static readonly COL_TAG_NAME: string = 'name';
  static readonly COL_TAG_COLOR: string = 'color';
  static readonly COL_TAG_NOTE_COUNT: string = 'note_count';

  // ── Note-Tag Relation Columns ──
  static readonly COL_REL_ID: string = 'id';
  static readonly COL_REL_NOTE_ID: string = 'note_id';
  static readonly COL_REL_TAG_ID: string = 'tag_id';

  // ── CREATE TABLE SQL ──
  static readonly CREATE_TABLE_NOTES: string = `
    CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_NOTES} (
      ${DatabaseConstants.COL_NOTE_ID} TEXT PRIMARY KEY,
      ${DatabaseConstants.COL_NOTE_TITLE} TEXT NOT NULL DEFAULT '',
      ${DatabaseConstants.COL_NOTE_CONTENT} TEXT NOT NULL DEFAULT '',
      ${DatabaseConstants.COL_NOTE_SUMMARY} TEXT DEFAULT '',
      ${DatabaseConstants.COL_NOTE_CATEGORY_ID} TEXT DEFAULT '',
      ${DatabaseConstants.COL_NOTE_IS_PINNED} INTEGER DEFAULT 0,
      ${DatabaseConstants.COL_NOTE_CREATE_TIME} INTEGER DEFAULT 0,
      ${DatabaseConstants.COL_NOTE_UPDATE_TIME} INTEGER DEFAULT 0,
      ${DatabaseConstants.COL_NOTE_WORD_COUNT} INTEGER DEFAULT 0,
      ${DatabaseConstants.COL_NOTE_TAGS} TEXT DEFAULT ''
    )
  `;

  static readonly CREATE_TABLE_CATEGORIES: string = `
    CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_CATEGORIES} (
      ${DatabaseConstants.COL_CAT_ID} TEXT PRIMARY KEY,
      ${DatabaseConstants.COL_CAT_NAME} TEXT NOT NULL DEFAULT '',
      ${DatabaseConstants.COL_CAT_COLOR} TEXT DEFAULT '#1E88E5',
      ${DatabaseConstants.COL_CAT_ICON} TEXT DEFAULT '',
      ${DatabaseConstants.COL_CAT_NOTE_COUNT} INTEGER DEFAULT 0,
      ${DatabaseConstants.COL_CAT_CREATE_TIME} INTEGER DEFAULT 0
    )
  `;

  static readonly CREATE_TABLE_TAGS: string = `
    CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_TAGS} (
      ${DatabaseConstants.COL_TAG_ID} TEXT PRIMARY KEY,
      ${DatabaseConstants.COL_TAG_NAME} TEXT NOT NULL DEFAULT '',
      ${DatabaseConstants.COL_TAG_COLOR} TEXT DEFAULT '#757575',
      ${DatabaseConstants.COL_TAG_NOTE_COUNT} INTEGER DEFAULT 0
    )
  `;

  static readonly CREATE_TABLE_NOTE_TAG_REL: string = `
    CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_NOTE_TAG_REL} (
      ${DatabaseConstants.COL_REL_ID} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${DatabaseConstants.COL_REL_NOTE_ID} TEXT NOT NULL,
      ${DatabaseConstants.COL_REL_TAG_ID} TEXT NOT NULL
    )
  `;

  // ── Indexes ──
  static readonly CREATE_INDEX_NOTE_CATEGORY: string = `
    CREATE INDEX IF NOT EXISTS idx_note_category
    ON ${DatabaseConstants.TABLE_NOTES}(${DatabaseConstants.COL_NOTE_CATEGORY_ID})
  `;

  static readonly CREATE_INDEX_NOTE_UPDATE_TIME: string = `
    CREATE INDEX IF NOT EXISTS idx_note_update_time
    ON ${DatabaseConstants.TABLE_NOTES}(${DatabaseConstants.COL_NOTE_UPDATE_TIME})
  `;

  static readonly CREATE_INDEX_REL_NOTE_ID: string = `
    CREATE INDEX IF NOT EXISTS idx_rel_note_id
    ON ${DatabaseConstants.TABLE_NOTE_TAG_REL}(${DatabaseConstants.COL_REL_NOTE_ID})
  `;

  static readonly CREATE_INDEX_REL_TAG_ID: string = `
    CREATE INDEX IF NOT EXISTS idx_rel_tag_id
    ON ${DatabaseConstants.TABLE_NOTE_TAG_REL}(${DatabaseConstants.COL_REL_TAG_ID})
  `;

  // ── FTS5 Full-Text Search Table ──
  static readonly TABLE_NOTES_FTS: string = 'notes_fts';
  static readonly COL_FTS_NOTE_ID: string = 'note_id';
  static readonly COL_FTS_TITLE: string = 'title';
  static readonly COL_FTS_CONTENT: string = 'content';
  static readonly COL_FTS_TAGS: string = 'tags';

  static readonly CREATE_TABLE_NOTES_FTS: string = `
    CREATE VIRTUAL TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_NOTES_FTS} USING fts5(
      ${DatabaseConstants.COL_FTS_NOTE_ID} UNINDEXED,
      ${DatabaseConstants.COL_FTS_TITLE},
      ${DatabaseConstants.COL_FTS_CONTENT},
      ${DatabaseConstants.COL_FTS_TAGS}
    )
  `;
}
