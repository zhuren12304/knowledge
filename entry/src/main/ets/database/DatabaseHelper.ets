import { relationalStore } from '@kit.ArkData';
import { DatabaseConstants } from './DatabaseConstants';
import { NoteModel } from '../model/NoteModel';
import { CategoryModel, TagModel } from '../model/CategoryModel';

/**
 * DatabaseHelper — singleton that manages the RdbStore lifecycle.
 * Initialized once from EntryAbility with the app Context.
 */
export class DatabaseHelper {
  private static instance: DatabaseHelper | null = null;
  private rdbStore: relationalStore.RdbStore | null = null;

  private constructor() {}

  static getInstance(): DatabaseHelper {
    if (DatabaseHelper.instance === null) {
      DatabaseHelper.instance = new DatabaseHelper();
    }
    return DatabaseHelper.instance;
  }

  /**
   * Initialize the database connection. Must be called once during app startup.
   */
  async init(context: Context): Promise<void> {
    if (this.rdbStore !== null) {
      return; // already initialized
    }

    const storeConfig: relationalStore.StoreConfig = {
      name: DatabaseConstants.DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };

    this.rdbStore = await relationalStore.getRdbStore(context, storeConfig);

    await this.createTables();
    await this.seedData();
  }

  /**
   * Initialize the database synchronously (for FormAbility/Widget).
   */
  initSync(context: Context): void {
    if (this.rdbStore !== null) { return; }
    const storeConfig: relationalStore.StoreConfig = {
      name: DatabaseConstants.DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };
    this.rdbStore = relationalStore.getRdbStoreSync(context, storeConfig);
    this.rdbStore.executeSql(DatabaseConstants.CREATE_TABLE_NOTES);
    this.rdbStore.executeSql(DatabaseConstants.CREATE_TABLE_CATEGORIES);
    this.rdbStore.executeSql(DatabaseConstants.CREATE_TABLE_TAGS);
    this.rdbStore.executeSql(DatabaseConstants.CREATE_TABLE_NOTE_TAG_REL);
  }

  /**
   * Get the raw RdbStore instance for queries.
   */
  getStore(): relationalStore.RdbStore {
    if (this.rdbStore === null) {
      throw new Error('Database not initialized. Call DatabaseHelper.init(context) first.');
    }
    return this.rdbStore;
  }

  /**
   * Create all tables and indexes.
   */
  private async createTables(): Promise<void> {
    const store = this.getStore();

    await store.executeSql(DatabaseConstants.CREATE_TABLE_NOTES);
    await store.executeSql(DatabaseConstants.CREATE_TABLE_CATEGORIES);
    await store.executeSql(DatabaseConstants.CREATE_TABLE_TAGS);
    await store.executeSql(DatabaseConstants.CREATE_TABLE_NOTE_TAG_REL);

    await store.executeSql(DatabaseConstants.CREATE_INDEX_NOTE_CATEGORY);
    await store.executeSql(DatabaseConstants.CREATE_INDEX_NOTE_UPDATE_TIME);
    await store.executeSql(DatabaseConstants.CREATE_INDEX_REL_NOTE_ID);
    await store.executeSql(DatabaseConstants.CREATE_INDEX_REL_TAG_ID);
    await store.executeSql(DatabaseConstants.CREATE_TABLE_NOTES_FTS);
  }

  /**
   * Insert default categories and sample notes on first run.
   */
  private async seedData(): Promise<void> {
    const store = this.getStore();
    const count = await this.countNotes();

    if (count > 0) {
      return; // already has data
    }

    // ── Default Categories ──
    const categories: CategoryModel[] = [
      new CategoryModel('cat_all', '全部笔记', '#1E88E5', '📚', 0),
      new CategoryModel('cat_tech', '技术开发', '#43A047', '💻', 0),
      new CategoryModel('cat_language', '语言学习', '#E53935', '🌍', 0),
      new CategoryModel('cat_reading', '读书笔记', '#8E24AA', '📖', 0),
      new CategoryModel('cat_study', '课程学习', '#FB8C00', '🎓', 0),
      new CategoryModel('cat_life', '生活记录', '#00ACC1', '✨', 0),
    ];

    for (let i = 0; i < categories.length; i++) {
      const cat = categories[i];
      const vb: relationalStore.ValuesBucket = {
        'id': cat.id,
        'name': cat.name,
        'color': cat.color,
        'icon': cat.icon,
        'note_count': cat.noteCount,
        'create_time': Date.now()
      };
      await store.insert(DatabaseConstants.TABLE_CATEGORIES, vb);
    }

    // ── Default Tags ──
    const tags: TagModel[] = [
      new TagModel('tag_1', '设计模式', '#1E88E5', 0),
      new TagModel('tag_2', 'React', '#43A047', 0),
      new TagModel('tag_3', '前端', '#E53935', 0),
      new TagModel('tag_4', '算法', '#8E24AA', 0),
      new TagModel('tag_5', '英语', '#FB8C00', 0),
      new TagModel('tag_6', '日语', '#00ACC1', 0),
      new TagModel('tag_7', '读书笔记', '#3949AB', 0),
      new TagModel('tag_8', '面试', '#7CB342', 0),
      new TagModel('tag_9', '数学', '#C62828', 0),
      new TagModel('tag_10', 'Java', '#1565C0', 0),
      new TagModel('tag_11', 'JavaScript', '#F9A825', 0),
      new TagModel('tag_12', '计算机网络', '#00838F', 0),
    ];

    for (let i = 0; i < tags.length; i++) {
      const tag = tags[i];
      const vb: relationalStore.ValuesBucket = {
        'id': tag.id,
        'name': tag.name,
        'color': tag.color,
        'note_count': tag.noteCount
      };
      await store.insert(DatabaseConstants.TABLE_TAGS, vb);
    }

    // ── Sample Notes (tags are display names, comma-separated in DB) ──
    const sampleNotes: NoteModel[] = [
      new NoteModel('n1', '设计模式 — 观察者模式',
        '观察者模式定义了对象之间的一对多依赖关系，当一个对象的状态发生改变时，所有依赖于它的对象都会得到通知并自动更新。这种模式在事件处理系统中非常常见。',
        'cat_tech', ['设计模式', 'Java'], true),
      new NoteModel('n2', 'React Hooks 使用总结',
        'useState 用于在函数组件中添加状态，useEffect 用于处理副作用操作如数据获取、订阅和手动DOM操作。useCallback 和 useMemo 用于性能优化，避免不必要的重新渲染。',
        'cat_tech', ['React', '前端', 'JavaScript']),
      new NoteModel('n3', '英语单词背诵 — Day 12',
        'abundant (adj.) 丰富的、充裕的\nsophisticated (adj.) 复杂精密的、老练的\nphenomenon (n.) 现象\nperspective (n.) 视角、观点',
        'cat_language', ['英语']),
      new NoteModel('n4', '数据结构 — 红黑树',
        '红黑树是一种自平衡二叉查找树，每个节点都带有颜色属性（红色或黑色）。它满足以下性质：1) 根节点是黑色 2) 所有叶子节点(NIL)是黑色 3) 红色节点的两个子节点都是黑色 4) 从任一节点到其每个叶子的所有路径都包含相同数目的黑色节点。',
        'cat_tech', ['算法']),
      new NoteModel('n5', '《人类简史》读书笔记',
        '尤瓦尔·赫拉利从认知革命、农业革命、人类的融合统一和科学革命四个方面讲述了人类的历史。认知革命使智人拥有了虚构故事的能力，这是人类大规模合作的基础。',
        'cat_reading', ['读书笔记']),
      new NoteModel('n6', '日语五十音图学习',
        'あいうえお アイウエオ\nかきくけこ カキクケコ\nさしすせそ サシスセソ\nたちつてと タチツテト\nなにぬねの ナニヌネノ',
        'cat_language', ['日语']),
      new NoteModel('n7', '计算机网络 — TCP三次握手',
        '第一次握手：客户端发送SYN=1, seq=x到服务器\n第二次握手：服务器回复SYN=1, ACK=1, seq=y, ack=x+1\n第三次握手：客户端发送ACK=1, seq=x+1, ack=y+1\n至此连接建立完成。',
        'cat_tech', ['面试', '计算机网络']),
      new NoteModel('n8', '高等数学 — 极限定义',
        'ε-δ语言定义：对于任意给定的正数ε，总存在正数δ，使得当0 < |x - x₀| < δ时，恒有|f(x) - A| < ε，则称A为f(x)当x→x₀时的极限。',
        'cat_study', ['数学']),
    ];

    const now = Date.now();
    for (let i = 0; i < sampleNotes.length; i++) {
      const note = sampleNotes[i];
      // Set varied timestamps so sorting is meaningful
      const ts = now - (sampleNotes.length - i) * 3600000;
      note.createTime = ts;
      note.updateTime = ts;
      note.wordCount = note.content.length;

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
  }

  /**
   * Check if there are any notes in the database.
   */
  private async countNotes(): Promise<number> {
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
}
