import { relationalStore } from '@kit.ArkData';
import { DatabaseConstants } from './DatabaseConstants';
import { DatabaseHelper } from './DatabaseHelper';
import { NoteModel } from '../model/NoteModel';

export class NoteStore {
  private getStore(): relationalStore.RdbStore {
    return DatabaseHelper.getInstance().getStore();
  }

  async insert(note: NoteModel): Promise<void> {
    const store = this.getStore();
    const vb: relationalStore.ValuesBucket = {
      'id': note.id, 'title': note.title, 'content': note.content,
      'summary': note.summary, 'category_id': note.categoryId,
      'is_pinned': note.isPinned ? 1 : 0, 'create_time': note.createTime,
      'update_time': note.updateTime, 'word_count': note.wordCount,
      'tags': note.tags.join(',')
    };
    await store.insert(DatabaseConstants.TABLE_NOTES, vb);
    await this.indexFts(store, note);
  }

  async update(note: NoteModel): Promise<void> {
    const store = this.getStore();
    const vb: relationalStore.ValuesBucket = {
      'title': note.title, 'content': note.content,
      'summary': note.summary, 'category_id': note.categoryId,
      'is_pinned': note.isPinned ? 1 : 0, 'update_time': note.updateTime,
      'word_count': note.wordCount, 'tags': note.tags.join(',')
    };
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.equalTo(DatabaseConstants.COL_NOTE_ID, note.id);
    await store.update(vb, predicates);
    // Re-index: delete old FTS entry, insert new
    await this.deleteFts(store, note.id);
    await this.indexFts(store, note);
  }

  async delete(noteId: string): Promise<void> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.equalTo(DatabaseConstants.COL_NOTE_ID, noteId);
    await store.delete(predicates);
    await this.deleteFts(store, noteId);
  }

  async getById(noteId: string): Promise<NoteModel | null> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.equalTo(DatabaseConstants.COL_NOTE_ID, noteId);
    const resultSet = await store.query(predicates);
    let note: NoteModel | null = null;
    if (resultSet.goToFirstRow()) { note = this.rowToNote(resultSet); }
    resultSet.close();
    return note;
  }

  async getAll(): Promise<NoteModel[]> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.orderByDesc(DatabaseConstants.COL_NOTE_UPDATE_TIME);
    const resultSet = await store.query(predicates);
    const notes = this.resultSetToNotes(resultSet);
    resultSet.close();
    return notes;
  }

  async getByCategory(categoryId: string): Promise<NoteModel[]> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    if (categoryId !== '' && categoryId !== 'cat_all') {
      predicates.equalTo(DatabaseConstants.COL_NOTE_CATEGORY_ID, categoryId);
    }
    predicates.orderByDesc(DatabaseConstants.COL_NOTE_UPDATE_TIME);
    const resultSet = await store.query(predicates);
    const notes = this.resultSetToNotes(resultSet);
    resultSet.close();
    return notes;
  }

  /**
   * Full-text search using LIKE with dual-direction matching.
   * Handles Chinese text correctly (no tokenizer needed).
   */
  async search(keyword: string): Promise<NoteModel[]> {
    const store = this.getStore();
    const pattern = `%${keyword}%`;
    // Search title, content, and tags; rank title matches higher
    const sql = `
      SELECT *,
        CASE
          WHEN ${DatabaseConstants.COL_NOTE_TITLE} LIKE ? ESCAPE '\\' THEN 1
          WHEN ${DatabaseConstants.COL_NOTE_CONTENT} LIKE ? ESCAPE '\\' THEN 2
          ELSE 3
        END AS match_rank
      FROM ${DatabaseConstants.TABLE_NOTES}
      WHERE ${DatabaseConstants.COL_NOTE_TITLE} LIKE ? ESCAPE '\\'
         OR ${DatabaseConstants.COL_NOTE_CONTENT} LIKE ? ESCAPE '\\'
         OR ${DatabaseConstants.COL_NOTE_TAGS} LIKE ? ESCAPE '\\'
      ORDER BY match_rank ASC, ${DatabaseConstants.COL_NOTE_UPDATE_TIME} DESC
      LIMIT 50
    `;
    const bindArgs: Array<relationalStore.ValueType> = [
      pattern, pattern, pattern, pattern, pattern
    ];

    const resultSet = await store.querySql(sql, bindArgs);
    const notes = this.resultSetToNotesWithRank(resultSet);
    resultSet.close();
    return notes;
  }

  /**
   * Get search suggestions (titles from LIKE search).
   */
  async suggest(keyword: string, limit: number): Promise<string[]> {
    const store = this.getStore();
    const pattern = `%${keyword}%`;
    const sql = `
      SELECT title FROM ${DatabaseConstants.TABLE_NOTES}
      WHERE title LIKE ? ESCAPE '\\' OR content LIKE ? ESCAPE '\\'
      ORDER BY update_time DESC
      LIMIT ${limit}
    `;
    const resultSet = await store.querySql(sql, [pattern, pattern]);
    const titles: string[] = [];
    while (resultSet.goToNextRow()) {
      titles.push(resultSet.getString(resultSet.getColumnIndex('title')));
    }
    resultSet.close();
    return titles;
  }

  async getRecent(limit: number): Promise<NoteModel[]> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.orderByDesc(DatabaseConstants.COL_NOTE_UPDATE_TIME);
    if (limit > 0) { predicates.limitAs(limit); }
    const resultSet = await store.query(predicates);
    const notes = this.resultSetToNotes(resultSet);
    resultSet.close();
    return notes;
  }

  /**
   * Count notes created or updated today.
   */
  async getTodayCount(): Promise<number> {
    const store = this.getStore();
    const todayStart = new Date();
    todayStart.setHours(0, 0, 0, 0);
    const ts = todayStart.getTime();
    const sql = `
      SELECT COUNT(*) AS cnt FROM ${DatabaseConstants.TABLE_NOTES}
      WHERE ${DatabaseConstants.COL_NOTE_CREATE_TIME} >= ?
         OR ${DatabaseConstants.COL_NOTE_UPDATE_TIME} >= ?
    `;
    const resultSet = await store.querySql(sql, [ts, ts]);
    let count = 0;
    if (resultSet.goToFirstRow()) { count = resultSet.getLong(0) as number; }
    resultSet.close();
    return count;
  }

  /**
   * Synchronous count for FormAbility (must return immediately).
   */
  getTotalCountSync(): number {
    const store = this.getStore();
    const sql = `SELECT COUNT(*) AS cnt FROM ${DatabaseConstants.TABLE_NOTES}`;
    const rs = store.querySqlSync(sql);
    let count = 0;
    if (rs.goToFirstRow()) { count = rs.getLong(0) as number; }
    rs.close();
    return count;
  }

  getTodayCountSync(): number {
    const store = this.getStore();
    const todayStart = new Date();
    todayStart.setHours(0, 0, 0, 0);
    const ts = todayStart.getTime();
    const sql = `
      SELECT COUNT(*) AS cnt FROM ${DatabaseConstants.TABLE_NOTES}
      WHERE ${DatabaseConstants.COL_NOTE_CREATE_TIME} >= ?
         OR ${DatabaseConstants.COL_NOTE_UPDATE_TIME} >= ?
    `;
    const rs = store.querySqlSync(sql, [ts, ts]);
    let count = 0;
    if (rs.goToFirstRow()) { count = rs.getLong(0) as number; }
    rs.close();
    return count;
  }

  getRecentSync(): string {
    const store = this.getStore();
    const sql = `
      SELECT ${DatabaseConstants.COL_NOTE_TITLE} FROM ${DatabaseConstants.TABLE_NOTES}
      ORDER BY ${DatabaseConstants.COL_NOTE_UPDATE_TIME} DESC LIMIT 1
    `;
    const rs = store.querySqlSync(sql);
    let title = '';
    if (rs.goToFirstRow()) { title = rs.getString(0); }
    rs.close();
    return title;
  }

  async getTotalCount(): Promise<number> {
    const store = this.getStore();
    const sql = `SELECT COUNT(*) AS cnt FROM ${DatabaseConstants.TABLE_NOTES}`;
    const resultSet = await store.querySql(sql);
    let count = 0;
    if (resultSet.goToFirstRow()) { count = resultSet.getLong(0) as number; }
    resultSet.close();
    return count;
  }

  // ── FTS index helpers ──

  private async indexFts(store: relationalStore.RdbStore, note: NoteModel): Promise<void> {
    const sql = `INSERT INTO ${DatabaseConstants.TABLE_NOTES_FTS}(${DatabaseConstants.COL_FTS_NOTE_ID}, ${DatabaseConstants.COL_FTS_TITLE}, ${DatabaseConstants.COL_FTS_CONTENT}, ${DatabaseConstants.COL_FTS_TAGS}) VALUES (?, ?, ?, ?)`;
    await store.executeSql(sql, [note.id, note.title, note.content, note.tags.join(' ')]);
  }

  private async deleteFts(store: relationalStore.RdbStore, noteId: string): Promise<void> {
    const sql = `DELETE FROM ${DatabaseConstants.TABLE_NOTES_FTS} WHERE ${DatabaseConstants.COL_FTS_NOTE_ID} = ?`;
    await store.executeSql(sql, [noteId]);
  }

  // ── Private helpers ──

  private resultSetToNotes(resultSet: relationalStore.ResultSet): NoteModel[] {
    const notes: NoteModel[] = [];
    while (resultSet.goToNextRow()) { notes.push(this.rowToNote(resultSet)); }
    return notes;
  }

  private resultSetToNotesWithRank(resultSet: relationalStore.ResultSet): NoteModel[] {
    const notes: NoteModel[] = [];
    while (resultSet.goToNextRow()) {
      const note = new NoteModel('', '', '');
      note.id = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_ID));
      note.title = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_TITLE));
      note.content = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_CONTENT));
      note.summary = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_SUMMARY));
      note.categoryId = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_CATEGORY_ID));
      note.isPinned = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_IS_PINNED)) === 1;
      note.createTime = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_CREATE_TIME)) as number;
      note.updateTime = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_UPDATE_TIME)) as number;
      note.wordCount = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_WORD_COUNT)) as number;
      const tagsStr = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_TAGS));
      note.tags = tagsStr ? tagsStr.split(',').filter(t => t.length > 0) : [];
      notes.push(note);
    }
    return notes;
  }

  private rowToNote(resultSet: relationalStore.ResultSet): NoteModel {
    const note = new NoteModel('', '', '');
    note.id = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_ID));
    note.title = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_TITLE));
    note.content = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_CONTENT));
    note.summary = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_SUMMARY));
    note.categoryId = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_CATEGORY_ID));
    note.isPinned = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_IS_PINNED)) === 1;
    note.createTime = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_CREATE_TIME)) as number;
    note.updateTime = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_UPDATE_TIME)) as number;
    note.wordCount = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_WORD_COUNT)) as number;
    const tagsStr = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NOTE_TAGS));
    note.tags = tagsStr ? tagsStr.split(',').filter(t => t.length > 0) : [];
    return note;
  }
}
