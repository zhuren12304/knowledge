import { relationalStore } from '@kit.ArkData';
import { DatabaseConstants } from './DatabaseConstants';
import { DatabaseHelper } from './DatabaseHelper';
import { NoteModel } from '../model/NoteModel';

/**
 * NoteStore — CRUD operations for the notes table.
 * Tags are stored as comma-separated names in the 'tags' column.
 */
export class NoteStore {
  private getStore(): relationalStore.RdbStore {
    return DatabaseHelper.getInstance().getStore();
  }

  /**
   * Insert a new note.
   */
  async insert(note: NoteModel): Promise<void> {
    const store = this.getStore();
    const vb: relationalStore.ValuesBucket = {
      'id': note.id,
      'title': note.title,
      'content': note.content,
      'summary': note.summary,
      'category_id': note.categoryId,
      'is_pinned': note.isPinned ? 1 : 0,
      'create_time': note.createTime,
      'update_time': note.updateTime,
      'word_count': note.wordCount,
      'tags': note.tags.join(',')
    };
    await store.insert(DatabaseConstants.TABLE_NOTES, vb);
  }

  /**
   * Update an existing note.
   */
  async update(note: NoteModel): Promise<void> {
    const store = this.getStore();
    const vb: relationalStore.ValuesBucket = {
      'title': note.title,
      'content': note.content,
      'summary': note.summary,
      'category_id': note.categoryId,
      'is_pinned': note.isPinned ? 1 : 0,
      'update_time': note.updateTime,
      'word_count': note.wordCount,
      'tags': note.tags.join(',')
    };

    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.equalTo(DatabaseConstants.COL_NOTE_ID, note.id);
    await store.update(vb, predicates);
  }

  /**
   * Delete a note by ID.
   */
  async delete(noteId: string): Promise<void> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.equalTo(DatabaseConstants.COL_NOTE_ID, noteId);
    await store.delete(predicates);
  }

  /**
   * Get a single note by ID.
   */
  async getById(noteId: string): Promise<NoteModel | null> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.equalTo(DatabaseConstants.COL_NOTE_ID, noteId);

    const resultSet = await store.query(predicates);
    let note: NoteModel | null = null;
    if (resultSet.goToFirstRow()) {
      note = this.rowToNote(resultSet);
    }
    resultSet.close();
    return note;
  }

  /**
   * Get all notes, ordered by update time descending.
   */
  async getAll(): Promise<NoteModel[]> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.orderByDesc(DatabaseConstants.COL_NOTE_UPDATE_TIME);

    const resultSet = await store.query(predicates);
    const notes = this.resultSetToNotes(resultSet);
    resultSet.close();
    return notes;
  }

  /**
   * Get notes filtered by category.
   */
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
   * Full-text search across title, content, and tags.
   */
  async search(keyword: string): Promise<NoteModel[]> {
    const store = this.getStore();
    const likePattern = `%${keyword}%`;
    const sql = `
      SELECT * FROM ${DatabaseConstants.TABLE_NOTES}
      WHERE ${DatabaseConstants.COL_NOTE_TITLE} LIKE ? ESCAPE '\'
         OR ${DatabaseConstants.COL_NOTE_CONTENT} LIKE ? ESCAPE '\'
         OR ${DatabaseConstants.COL_NOTE_TAGS} LIKE ? ESCAPE '\'
      ORDER BY ${DatabaseConstants.COL_NOTE_UPDATE_TIME} DESC
    `;
    const bindArgs: Array<relationalStore.ValueType> = [likePattern, likePattern, likePattern];

    const resultSet = await store.querySql(sql, bindArgs);
    const notes = this.resultSetToNotes(resultSet);
    resultSet.close();
    return notes;
  }

  /**
   * Get recent notes for the home page (top N).
   */
  async getRecent(limit: number): Promise<NoteModel[]> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
    predicates.orderByDesc(DatabaseConstants.COL_NOTE_UPDATE_TIME);
    if (limit > 0) {
      predicates.limitAs(limit);
    }

    const resultSet = await store.query(predicates);
    const notes = this.resultSetToNotes(resultSet);
    resultSet.close();
    return notes;
  }

  /**
   * Count total notes.
   */
  async getTotalCount(): Promise<number> {
    const store = this.getStore();
    const sql = `SELECT COUNT(*) AS cnt FROM ${DatabaseConstants.TABLE_NOTES}`;
    const resultSet = await store.querySql(sql);
    let count = 0;
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(0) as number;
    }
    resultSet.close();
    return count;
  }

  // ── Private helpers ──

  private resultSetToNotes(resultSet: relationalStore.ResultSet): NoteModel[] {
    const notes: NoteModel[] = [];
    while (resultSet.goToNextRow()) {
      notes.push(this.rowToNote(resultSet));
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
