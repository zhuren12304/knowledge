/**
 * Core note data model for the knowledge management system.
 */
@Observed
export class NoteModel {
  id: string = '';
  title: string = '';
  content: string = '';
  summary: string = '';
  categoryId: string = '';
  tags: string[] = [];
  isPinned: boolean = false;
  createTime: number = 0;   // timestamp in ms
  updateTime: number = 0;   // timestamp in ms
  wordCount: number = 0;

  constructor(
    id: string,
    title: string,
    content: string,
    categoryId: string = '',
    tags: string[] = [],
    isPinned: boolean = false
  ) {
    this.id = id;
    this.title = title;
    this.content = content;
    this.summary = content.length > 80 ? content.substring(0, 80) + '...' : content;
    this.categoryId = categoryId;
    this.tags = tags;
    this.isPinned = isPinned;
    this.createTime = Date.now();
    this.updateTime = Date.now();
    this.wordCount = content.length;
  }
}

/**
 * Data source for LazyForEach in note lists.
 */
export class NoteDataSource implements IDataSource {
  private notes: NoteModel[] = [];
  private listeners: DataChangeListener[] = [];

  constructor(notes: NoteModel[]) {
    this.notes = notes;
  }

  totalCount(): number {
    return this.notes.length;
  }

  getData(index: number): NoteModel {
    return this.notes[index];
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener);
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos = this.listeners.indexOf(listener);
    if (pos >= 0) {
      this.listeners.splice(pos, 1);
    }
  }

  notifyDataReload(): void {
    this.listeners.forEach(listener => {
      listener.onDataReloaded();
    });
  }

  notifyDataAdd(index: number): void {
    this.listeners.forEach(listener => {
      listener.onDataAdd(index);
    });
  }

  notifyDataChange(index: number): void {
    this.listeners.forEach(listener => {
      listener.onDataChange(index);
    });
  }

  notifyDataDelete(index: number): void {
    this.listeners.forEach(listener => {
      listener.onDataDelete(index);
    });
  }

  updateData(notes: NoteModel[]): void {
    this.notes = notes;
    this.notifyDataReload();
  }

  getNotes(): NoteModel[] {
    return this.notes;
  }
}
