import { relationalStore } from '@kit.ArkData';
import { DatabaseConstants } from './DatabaseConstants';
import { DatabaseHelper } from './DatabaseHelper';
import { TagModel } from '../model/CategoryModel';
import { NoteModel } from '../model/NoteModel';

/**
 * TagStore — CRUD operations for the tags table and note-tag relations.
 */
export class TagStore {
  private getStore(): relationalStore.RdbStore {
    return DatabaseHelper.getInstance().getStore();
  }

  async insert(tag: TagModel): Promise<void> {
    const store = this.getStore();
    const vb: relationalStore.ValuesBucket = {
      'id': tag.id,
      'name': tag.name,
      'color': tag.color,
      'note_count': tag.noteCount
    };
    await store.insert(DatabaseConstants.TABLE_TAGS, vb);
  }

  async update(tag: TagModel): Promise<void> {
    const store = this.getStore();
    const vb: relationalStore.ValuesBucket = {
      'name': tag.name,
      'color': tag.color,
      'note_count': tag.noteCount
    };

    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TAGS);
    predicates.equalTo(DatabaseConstants.COL_TAG_ID, tag.id);
    await store.update(vb, predicates);
  }

  async delete(tagId: string): Promise<void> {
    const store = this.getStore();

    // Get the tag name before deleting
    const tag = await this.getById(tagId);
    const tagName = tag ? tag.name : '';

    // Delete tag from catalog
    let tagPred = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TAGS);
    tagPred.equalTo(DatabaseConstants.COL_TAG_ID, tagId);
    await store.delete(tagPred);

    // Delete related note-tag relations
    let relPred = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTE_TAG_REL);
    relPred.equalTo(DatabaseConstants.COL_REL_TAG_ID, tagId);
    await store.delete(relPred);

    // Clean up tag name from all notes' tags column
    if (tagName) {
      const notes = await this.getAllNotesWithTag(tagName);
      for (let i = 0; i < notes.length; i++) {
        const note = notes[i];
        const currentTags = note.tags.filter(t => t !== tagName);
        const vb: relationalStore.ValuesBucket = {
          'tags': currentTags.join(',')
        };
        let pred = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTES);
        pred.equalTo(DatabaseConstants.COL_NOTE_ID, note.id);
        await store.update(vb, pred);
      }
    }
  }

  private async getAllNotesWithTag(tagName: string): Promise<NoteModel[]> {
    const store = this.getStore();
    const likePattern = `%${tagName}%`;
    const sql = `SELECT * FROM ${DatabaseConstants.TABLE_NOTES} WHERE ${DatabaseConstants.COL_NOTE_TAGS} LIKE ? ESCAPE '\\'`;
    const resultSet = await store.querySql(sql, [likePattern]);
    const notes: NoteModel[] = [];
    while (resultSet.goToNextRow()) {
      const note = new NoteModel('', '', '');
      note.id = resultSet.getString(resultSet.getColumnIndex('id'));
      note.title = resultSet.getString(resultSet.getColumnIndex('title'));
      const tagsStr = resultSet.getString(resultSet.getColumnIndex('tags'));
      note.tags = tagsStr ? tagsStr.split(',').filter(t => t.length > 0) : [];
      notes.push(note);
    }
    resultSet.close();
    return notes;
  }

  async getAll(): Promise<TagModel[]> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TAGS);
    predicates.orderByAsc(DatabaseConstants.COL_TAG_NAME);

    const resultSet = await store.query(predicates);
    const tags: TagModel[] = [];
    while (resultSet.goToNextRow()) {
      tags.push(this.rowToTag(resultSet));
    }
    resultSet.close();
    return tags;
  }

  async getById(tagId: string): Promise<TagModel | null> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TAGS);
    predicates.equalTo(DatabaseConstants.COL_TAG_ID, tagId);

    const resultSet = await store.query(predicates);
    let tag: TagModel | null = null;
    if (resultSet.goToFirstRow()) {
      tag = this.rowToTag(resultSet);
    }
    resultSet.close();
    return tag;
  }

  /**
   * Get all tag IDs for a given note.
   */
  async getTagIdsForNote(noteId: string): Promise<string[]> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTE_TAG_REL);
    predicates.equalTo(DatabaseConstants.COL_REL_NOTE_ID, noteId);

    const resultSet = await store.query(predicates);
    const tagIds: string[] = [];
    while (resultSet.goToNextRow()) {
      tagIds.push(resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_REL_TAG_ID)));
    }
    resultSet.close();
    return tagIds;
  }

  /**
   * Get full TagModel objects for a given note.
   */
  async getTagsForNote(noteId: string): Promise<TagModel[]> {
    const store = this.getStore();
    const sql = `
      SELECT t.* FROM ${DatabaseConstants.TABLE_TAGS} t
      INNER JOIN ${DatabaseConstants.TABLE_NOTE_TAG_REL} r
        ON t.${DatabaseConstants.COL_TAG_ID} = r.${DatabaseConstants.COL_REL_TAG_ID}
      WHERE r.${DatabaseConstants.COL_REL_NOTE_ID} = ?
    `;
    const bindArgs: Array<relationalStore.ValueType> = [noteId];

    const resultSet = await store.querySql(sql, bindArgs);
    const tags: TagModel[] = [];
    while (resultSet.goToNextRow()) {
      tags.push(this.rowToTag(resultSet));
    }
    resultSet.close();
    return tags;
  }

  /**
   * Add a tag to a note.
   */
  async addTagToNote(noteId: string, tagId: string): Promise<void> {
    const store = this.getStore();
    const vb: relationalStore.ValuesBucket = {
      'note_id': noteId,
      'tag_id': tagId
    };
    await store.insert(DatabaseConstants.TABLE_NOTE_TAG_REL, vb);
  }

  /**
   * Remove a tag from a note.
   */
  async removeTagFromNote(noteId: string, tagId: string): Promise<void> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_NOTE_TAG_REL);
    predicates.equalTo(DatabaseConstants.COL_REL_NOTE_ID, noteId)
      .and()
      .equalTo(DatabaseConstants.COL_REL_TAG_ID, tagId);
    await store.delete(predicates);
  }

  private rowToTag(resultSet: relationalStore.ResultSet): TagModel {
    return new TagModel(
      resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_TAG_ID)),
      resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_TAG_NAME)),
      resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_TAG_COLOR)),
      resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_TAG_NOTE_COUNT)) as number
    );
  }
}
