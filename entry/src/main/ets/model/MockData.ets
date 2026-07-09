import { NoteModel } from './NoteModel';
import { CategoryModel, TagModel } from './CategoryModel';

/**
 * Mock data for layout development and preview.
 * Replaced by cloud data in production.
 */

export function getMockNotes(): NoteModel[] {
  return [
    new NoteModel('1', '设计模式 — 观察者模式',
      '观察者模式定义了对象之间的一对多依赖关系，当一个对象的状态发生改变时，所有依赖于它的对象都会得到通知并自动更新。这种模式在事件处理系统中非常常见。',
      'cat_tech', ['设计模式', 'Java'], true),
    new NoteModel('2', 'React Hooks 使用总结',
      'useState 用于在函数组件中添加状态，useEffect 用于处理副作用操作如数据获取、订阅和手动DOM操作。useCallback 和 useMemo 用于性能优化，避免不必要的重新渲染。',
      'cat_tech', ['React', '前端', 'JavaScript']),
    new NoteModel('3', '英语单词背诵 — Day 12',
      'abundant (adj.) 丰富的、充裕的\nsophisticated (adj.) 复杂精密的、老练的\nphenomenon (n.) 现象\nperspective (n.) 视角、观点',
      'cat_language', ['英语', '单词']),
    new NoteModel('4', '数据结构 — 红黑树',
      '红黑树是一种自平衡二叉查找树，每个节点都带有颜色属性（红色或黑色）。它满足以下性质：1) 根节点是黑色 2) 所有叶子节点(NIL)是黑色 3) 红色节点的两个子节点都是黑色 4) 从任一节点到其每个叶子的所有路径都包含相同数目的黑色节点。',
      'cat_tech', ['数据结构', '算法']),
    new NoteModel('5', '《人类简史》读书笔记',
      '尤瓦尔·赫拉利从认知革命、农业革命、人类的融合统一和科学革命四个方面讲述了人类的历史。认知革命使智人拥有了虚构故事的能力，这是人类大规模合作的基础。',
      'cat_reading', ['读书笔记', '历史']),
    new NoteModel('6', '日语五十音图学习',
      'あいうえお アイウエオ\nかきくけこ カキクケコ\nさしすせそ サシスセソ\nたちつてと タチツテト\nなにぬねの ナニヌネノ',
      'cat_language', ['日语', '基础']),
    new NoteModel('7', '计算机网络 — TCP三次握手',
      '第一次握手：客户端发送SYN=1, seq=x到服务器\n第二次握手：服务器回复SYN=1, ACK=1, seq=y, ack=x+1\n第三次握手：客户端发送ACK=1, seq=x+1, ack=y+1\n至此连接建立完成。',
      'cat_tech', ['计算机网络', '面试']),
    new NoteModel('8', '高等数学 — 极限定义',
      'ε-δ语言定义：对于任意给定的正数ε，总存在正数δ，使得当0 < |x - x₀| < δ时，恒有|f(x) - A| < ε，则称A为f(x)当x→x₀时的极限。',
      'cat_study', ['数学', '高数']),
  ];
}

export function getMockCategories(): CategoryModel[] {
  return [
    new CategoryModel('cat_all', '全部笔记', '#1E88E5', '📚', 12),
    new CategoryModel('cat_tech', '技术开发', '#43A047', '💻', 5),
    new CategoryModel('cat_language', '语言学习', '#E53935', '🌍', 3),
    new CategoryModel('cat_reading', '读书笔记', '#8E24AA', '📖', 4),
    new CategoryModel('cat_study', '课程学习', '#FB8C00', '🎓', 3),
    new CategoryModel('cat_life', '生活记录', '#00ACC1', '✨', 2),
  ];
}

export function getMockTags(): TagModel[] {
  return [
    new TagModel('tag_1', '设计模式', '#1E88E5', 3),
    new TagModel('tag_2', 'React', '#43A047', 2),
    new TagModel('tag_3', '前端', '#E53935', 4),
    new TagModel('tag_4', '算法', '#8E24AA', 3),
    new TagModel('tag_5', '英语', '#FB8C00', 5),
    new TagModel('tag_6', '日语', '#00ACC1', 2),
    new TagModel('tag_7', '读书笔记', '#3949AB', 4),
    new TagModel('tag_8', '面试', '#7CB342', 3),
    new TagModel('tag_9', '数学', '#C62828', 2),
    new TagModel('tag_10', 'Java', '#1565C0', 3),
    new TagModel('tag_11', 'JavaScript', '#F9A825', 4),
    new TagModel('tag_12', '计算机网络', '#00838F', 2),
  ];
}

export function getRecentNoteSummary(): string {
  return '设计模式 — 观察者模式';
}

export class DailyReviewInfo {
  totalToday: number = 0;
  streak: number = 0;

  constructor(totalToday: number, streak: number) {
    this.totalToday = totalToday;
    this.streak = streak;
  }
}

export function getDailyReviewInfo(): DailyReviewInfo {
  return new DailyReviewInfo(3, 7);
}
