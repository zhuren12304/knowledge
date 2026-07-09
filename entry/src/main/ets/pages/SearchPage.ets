import { Constants } from '../common/Constants';
import { NavigationService } from '../common/NavigationService';
import { NoteModel } from '../model/NoteModel';
import { NoteCard } from '../components/NoteCard';
import { SearchBar } from '../components/SearchBar';
import { NoteStore } from '../database/NoteStore';

@Component
export struct SearchPage {
  @Prop initialKeyword: string = '';
  @State searchKeyword: string = '';
  @State resultCount: number = 0;
  @State hasSearched: boolean = false;
  @State results: NoteModel[] = [];
  private noteStore: NoteStore = new NoteStore();
  private debounceTimer: number = 0;

  aboutToAppear(): void {
    if (this.initialKeyword) {
      this.searchKeyword = this.initialKeyword;
      this.doSearch(this.initialKeyword);
    }
  }

  build() {
    Column() {
      Row() {
        SearchBar({
          placeholder: '输入关键词搜索...',
          showVoiceButton: false, showBackButton: true,
          searchText: this.searchKeyword,
          onBackClick: () => NavigationService.back(),
          onSubmit: (text: string) => this.doSearch(text),
          onChange: (text: string) => {
            this.searchKeyword = text;
            if (text.trim()) {
              this.debounceSearch(text);
            } else {
              this.results = [];
              this.resultCount = 0;
              this.hasSearched = false;
            }
          }
        })
      }
      .width('100%').padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG, top: Constants.SPACE_LG, bottom: Constants.SPACE_MD })
      .backgroundColor(Constants.COLOR_SURFACE)

      if (this.hasSearched) {
        Row() {
          Text(this.resultCount > 0
            ? `搜索 "${this.searchKeyword}" — ${this.resultCount} 条结果`
            : `未找到 "${this.searchKeyword}"`)
            .fontSize(Constants.FONT_SM).fontColor(Constants.COLOR_TEXT_SECONDARY)
        }
        .width('100%').padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG, top: Constants.SPACE_MD, bottom: Constants.SPACE_MD })

        if (this.resultCount > 0) {
          List() {
            ForEach(this.results, (note: NoteModel, index: number) => {
              ListItem() {
                NoteCard({
                  note: note,
                  highlight: this.searchKeyword,
                  onCardClick: () => {
                    NavigationService.pushEditor(note.id);
                  }
                })
                  .margin({ left: Constants.SPACE_LG, right: Constants.SPACE_LG, top: Constants.SPACE_SM, bottom: Constants.SPACE_SM })
              }
            }, (_note: NoteModel, index: number) => `${index}`)
          }
          .width('100%').layoutWeight(1).scrollBar(BarState.Off)
        } else {
          Column() {
            Text('🔍').fontSize(48).margin({ bottom: Constants.SPACE_MD })
            Text('未找到相关笔记').fontSize(Constants.FONT_LG).fontColor(Constants.COLOR_TEXT_SECONDARY)
              .margin({ bottom: Constants.SPACE_SM })
            Text('试试其他关键词').fontSize(Constants.FONT_SM).fontColor(Constants.COLOR_TEXT_HINT)
          }
          .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
        }
      } else {
        Column() {
          Text('💡').fontSize(48).margin({ bottom: Constants.SPACE_MD })
          Text('全文搜索').fontSize(Constants.FONT_XL).fontWeight(FontWeight.Medium)
            .fontColor(Constants.COLOR_TEXT_PRIMARY).margin({ bottom: Constants.SPACE_SM })
          Text('输入关键词快速查找笔记标题、正文和标签').fontSize(Constants.FONT_MD)
            .fontColor(Constants.COLOR_TEXT_SECONDARY)
        }
        .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%').height('100%').backgroundColor(Constants.COLOR_BACKGROUND)
  }

  // ── Debounced search ──

  private debounceSearch(keyword: string): void {
    if (this.debounceTimer) {
      clearTimeout(this.debounceTimer);
    }
    this.debounceTimer = setTimeout(() => {
      this.doSearch(keyword);
    }, 300);
  }

  private doSearch(keyword: string): void {
    this.hasSearched = true;
    if (!keyword.trim()) {
      this.results = [];
      this.resultCount = 0;
      return;
    }
    this.noteStore.search(keyword.trim()).then((r: NoteModel[]) => {
      this.resultCount = r.length;
      this.results = r;
      console.info(`[Search] FTS5 search "${keyword}" — ${r.length} results`);
    });
  }
}
