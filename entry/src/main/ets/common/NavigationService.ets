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

  static pushNoteList(): void {
    const empty: Record<string, string> = {};
    NavigationService.navStack.pushPathByName('NoteList', empty);
  }

  static back(): void {
    NavigationService.navStack.pop();
  }
}
