import { router } from '@kit.ArkUI';
import { Constants } from '../common/Constants';
import { NoteModel } from '../model/NoteModel';
import { NoteCard } from '../components/NoteCard';
import { SearchBar } from '../components/SearchBar';
import { NoteStore } from '../database/NoteStore';

/**
 * Full-text search page — search input and results list.
 * Opened via router.pushUrl from HomePage or NoteListPage.
 */
@Entry
@Component
struct SearchPage {
  @State searchKeyword: string = '';
  @State resultCount: number = 0;
  @State hasSearched: boolean = false;
  @State results: NoteModel[] = [];
  private noteStore: NoteStore = new NoteStore();

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params && params['keyword']) {
      const kw = params['keyword'] as string;
      this.searchKeyword = kw;
      this.performSearch(kw);
    }
  }

  build() {
    Column() {
      // ── Search Bar (with back button) ──
      Row() {
        SearchBar({
          placeholder: '输入关键词搜索...',
          showVoiceButton: false,
          showBackButton: true,
          searchText: this.searchKeyword,
          onBackClick: () => {
            router.back();
          },
          onSubmit: (text: string) => {
            this.performSearch(text);
          },
          onChange: (text: string) => {
            this.searchKeyword = text;
            if (text.trim()) {
              this.performSearch(text);
            }
          }
        })
      }
      .width('100%')
      .padding({
        left: Constants.SPACE_LG,
        right: Constants.SPACE_LG,
        top: Constants.SPACE_LG,
        bottom: Constants.SPACE_MD
      })
      .backgroundColor(Constants.COLOR_SURFACE)

      // ── Search Results ──
      if (this.hasSearched) {
        // Results Header
        Row() {
          if (this.resultCount > 0) {
            Text(`搜索"${this.searchKeyword}" 找到 ${this.resultCount} 条笔记`)
              .fontSize(Constants.FONT_SM)
              .fontColor(Constants.COLOR_TEXT_SECONDARY)
          } else {
            Text(`未找到包含"${this.searchKeyword}"的笔记`)
              .fontSize(Constants.FONT_SM)
              .fontColor(Constants.COLOR_TEXT_SECONDARY)
          }
        }
        .width('100%')
        .padding({
          left: Constants.SPACE_LG,
          right: Constants.SPACE_LG,
          top: Constants.SPACE_MD,
          bottom: Constants.SPACE_MD
        })

        if (this.resultCount > 0) {
          // Results List
          List() {
            ForEach(this.results, (note: NoteModel, index: number) => {
              ListItem() {
                NoteCard({
                  note: note,
                  onCardClick: () => {
                    router.pushUrl({
                      url: 'pages/NoteEditorPage',
                      params: { noteId: note.id }
                    });
                  }
                })
                  .margin({
                    left: Constants.SPACE_LG,
                    right: Constants.SPACE_LG,
                    top: Constants.SPACE_SM,
                    bottom: Constants.SPACE_SM
                  })
              }
            }, (note: NoteModel, index: number) => note.id + '_' + index)
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
        } else {
          // Empty State
          Column() {
            Text('🔍')
              .fontSize(48)
              .margin({ bottom: Constants.SPACE_MD })

            Text('未找到相关笔记')
              .fontSize(Constants.FONT_LG)
              .fontColor(Constants.COLOR_TEXT_SECONDARY)
              .margin({ bottom: Constants.SPACE_SM })

            Text('试试其他关键词')
              .fontSize(Constants.FONT_SM)
              .fontColor(Constants.COLOR_TEXT_HINT)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }
      } else {
        // Initial State — search suggestions
        Column() {
          Text('💡')
            .fontSize(48)
            .margin({ bottom: Constants.SPACE_MD })

          Text('搜索你的知识库')
            .fontSize(Constants.FONT_XL)
            .fontWeight(FontWeight.Medium)
            .fontColor(Constants.COLOR_TEXT_PRIMARY)
            .margin({ bottom: Constants.SPACE_SM })

          Text('输入关键词查找笔记标题、正文和标签')
            .fontSize(Constants.FONT_MD)
            .fontColor(Constants.COLOR_TEXT_SECONDARY)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.COLOR_BACKGROUND)
  }

  private performSearch(keyword: string): void {
    this.hasSearched = true;
    if (!keyword.trim()) {
      this.results = [];
      this.resultCount = 0;
      return;
    }

    this.noteStore.search(keyword.trim()).then((r: NoteModel[]) => {
      this.resultCount = r.length;
      this.results = r;
    });
  }
}
