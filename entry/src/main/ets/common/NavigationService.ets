/**
 * Global NavigationService — singleton NavPathStack for app-wide navigation.
 * Replace the deprecated router.pushUrl / router.back.
 */
export class NavigationService {
  static navStack: NavPathStack = new NavPathStack();

  static pushEditor(noteId?: string): void {
    const params: Record<string, string> = {};
    if (noteId) {
      params['noteId'] = noteId;
    }
    NavigationService.navStack.pushPathByName('NoteEditor', params);
  }

  static pushSearch(keyword?: string): void {
    const params: Record<string, string> = {};
    if (keyword) {
      params['keyword'] = keyword;
    }
    NavigationService.navStack.pushPathByName('Search', params);
  }

  static pushNoteList(todayOnly?: boolean): void {
    const params: Record<string, string> = {};
    if (todayOnly) { params['todayOnly'] = '1'; }
    NavigationService.navStack.pushPathByName('NoteList', params);
  }

  static back(): void {
    NavigationService.navStack.pop();
  }
}
