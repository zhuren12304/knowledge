import { NoteListPage } from './NoteListPage';

/**
 * Wrapper for NoteListPage so it can be opened via router.pushUrl.
 * NoteListPage is also used as a tab in MainPage.
 */
@Entry
@Component
struct NoteListWrapperPage {
  build() {
    Column() {
      NoteListPage()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
