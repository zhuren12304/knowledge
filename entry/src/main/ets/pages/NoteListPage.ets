import { promptAction } from '@kit.ArkUI';
import { Constants } from '../common/Constants';
import { NavigationService } from '../common/NavigationService';
import { NoteModel } from '../model/NoteModel';
import { NoteCard } from '../components/NoteCard';
import { SearchBar } from '../components/SearchBar';
import { FilterChipBar, ChipItem } from '../components/FilterChipBar';
import { CategoryModel } from '../model/CategoryModel';
import { NoteStore } from '../database/NoteStore';
import { CategoryStore } from '../database/CategoryStore';

/**
 * Note list page — search, filter chips, lazy-loaded note list, and a FAB.
 */
@Component
export struct NoteListPage {
  @Prop @Watch('onRefresh') refreshCounter: number = 0;
  @Prop todayOnly: boolean = false;
  @State searchText: string = '';
  @State selectedFilter: string = 'all';
  @State displayNotes: NoteModel[] = [];
  @State filterChips: ChipItem[] = [new ChipItem('全部', 'all', 'category')];
  private allNotes: NoteModel[] = [];
  private noteStore: NoteStore = new NoteStore();
  private categoryStore: CategoryStore = new CategoryStore();

  onRefresh(): void {
    this.loadChips();
    this.loadNotes();
  }

  aboutToAppear(): void {
    this.loadChips();
    this.loadNotes();
  }

  build() {
    Stack() {
      Column() {
        // ── Search Bar ──
        SearchBar({
          placeholder: '搜索笔记...',
          showVoiceButton: false,
          showBackButton: false,
          onSubmit: (text: string) => {
            NavigationService.pushSearch(text);
          },
          onChange: (text: string) => {
            this.searchText = text;
            this.applyLocalFilter();
          }
        })
          .margin({
            left: Constants.SPACE_LG,
            right: Constants.SPACE_LG,
            top: Constants.SPACE_LG
          })

        // ── Filter Chips ──
        FilterChipBar({
          chips: this.filterChips,
          onChipSelected: (_index: number, item: ChipItem) => {
            this.selectedFilter = item.value;
            this.loadNotes();
          }
        })

        // ── Note List ──
        if (this.displayNotes.length > 0) {
          List() {
            ForEach(this.displayNotes, (note: NoteModel, index: number) => {
              ListItem() {
                NoteCard({
                  note: note,
                  onCardClick: () => {
                    NavigationService.pushEditor(note.id);
                  },
                  onDelete: () => {
                    this.deleteNote(note);
                  },
                  onTogglePin: () => {
                    this.togglePin(note);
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
          .padding({ top: Constants.SPACE_SM })
        } else {
          Column() {
            Text('📝')
              .fontSize(48)
              .margin({ bottom: Constants.SPACE_MD })

            Text('暂无笔记')
              .fontSize(Constants.FONT_LG)
              .fontColor(Constants.COLOR_TEXT_SECONDARY)
              .margin({ bottom: Constants.SPACE_SM })

            Text('点击右下角按钮创建第一条笔记')
              .fontSize(Constants.FONT_SM)
              .fontColor(Constants.COLOR_TEXT_HINT)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }
      }
      .width('100%')
      .height('100%')

      // ── FAB ──
      Button() {
        Text('＋')
          .fontSize(28)
          .fontColor(Color.White)
      }
      .width(Constants.FAB_SIZE)
      .height(Constants.FAB_SIZE)
      .backgroundColor(Constants.COLOR_PRIMARY)
      .borderRadius(Constants.FAB_SIZE / 2)
      .shadow({
        radius: 12,
        color: '#33000000',
        offsetX: 0,
        offsetY: 4
      })
      .position({ x: '85%', y: '88%' })
      .onClick(() => {
        NavigationService.pushEditor();
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.COLOR_BACKGROUND)
    .onAppear(() => {
      this.loadNotes();
    })
  }

  private loadChips(): void {
    this.categoryStore.getAll().then((categories: CategoryModel[]) => {
      const chips: ChipItem[] = [new ChipItem('全部', 'all', 'category')];
      categories.forEach(cat => {
        if (cat.id !== 'cat_all') {
          chips.push(new ChipItem(cat.name, cat.id, 'category'));
        }
      });
      chips.push(new ChipItem('最新', 'time_desc', 'sort'));
      chips.push(new ChipItem('最早', 'time_asc', 'sort'));
      this.filterChips = chips;
    });
  }

  private loadNotes(): void {
    if (this.todayOnly) {
      this.noteStore.getAll().then((notes: NoteModel[]) => {
        const todayStart = new Date();
        todayStart.setHours(0, 0, 0, 0);
        const ts = todayStart.getTime();
        this.allNotes = notes.filter(n => n.createTime >= ts || n.updateTime >= ts);
        this.applyLocalFilter();
      });
      return;
    }
    if (this.selectedFilter === 'all' || this.selectedFilter === 'time_desc' || this.selectedFilter === 'time_asc') {
      this.noteStore.getAll().then((notes: NoteModel[]) => {
        console.info(`[NoteList] loadNotes: ${notes.length} notes loaded from DB`);
        this.allNotes = notes;
        this.applyLocalFilter();
      });
    } else {
      this.noteStore.getByCategory(this.selectedFilter).then((notes: NoteModel[]) => {
        console.info(`[NoteList] loadNotes by category: ${notes.length} notes loaded`);
        this.allNotes = notes;
        this.applyLocalFilter();
      });
    }
  }

  private applyLocalFilter(): void {
    let filtered = this.allNotes;

    if (this.searchText.trim()) {
      const keyword = this.searchText.trim().toLowerCase();
      filtered = filtered.filter(note =>
        note.title.toLowerCase().includes(keyword) ||
        note.content.toLowerCase().includes(keyword) ||
        note.tags.some(tag => tag.toLowerCase().includes(keyword))
      );
    }

    if (this.selectedFilter === 'time_desc') {
      filtered = [...filtered].sort((a, b) => b.updateTime - a.updateTime);
    } else if (this.selectedFilter === 'time_asc') {
      filtered = [...filtered].sort((a, b) => a.updateTime - b.updateTime);
    }

    this.displayNotes = filtered;
    console.info(`[NoteList] displayNotes updated: ${this.displayNotes.length} items`);
  }

  private deleteNote(note: NoteModel): void {
    this.noteStore.delete(note.id).then(() => {
      promptAction.showToast({ message: '已删除', duration: 2000 });
this.loadNotes();
    }).catch((_err: Error) => {
      promptAction.showToast({ message: '删除失败', duration: 2000 });
    });
  }

  private togglePin(note: NoteModel): void {
    note.isPinned = !note.isPinned;
    note.updateTime = Date.now();
    this.noteStore.update(note).then(() => {
      const msg = note.isPinned ? '已置顶' : '已取消置顶';
      promptAction.showToast({ message: msg, duration: 2000 });
      this.loadNotes();
    }).catch((_err: Error) => {
      promptAction.showToast({ message: '操作失败', duration: 2000 });
    });
  }
}
