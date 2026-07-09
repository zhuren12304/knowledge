/**
 * Category and Tag data models.
 */
@Observed
export class CategoryModel {
  id: string = '';
  name: string = '';
  color: string = '';
  icon: string = '';
  noteCount: number = 0;
  createTime: number = 0;

  constructor(
    id: string,
    name: string,
    color: string = '#1E88E5',
    icon: string = '📚',
    noteCount: number = 0
  ) {
    this.id = id;
    this.name = name;
    this.color = color;
    this.icon = icon;
    this.noteCount = noteCount;
    this.createTime = Date.now();
  }
}

@Observed
export class TagModel {
  id: string = '';
  name: string = '';
  color: string = '';
  noteCount: number = 0;

  constructor(
    id: string,
    name: string,
    color: string = '#757575',
    noteCount: number = 0
  ) {
    this.id = id;
    this.name = name;
    this.color = color;
    this.noteCount = noteCount;
  }
}
