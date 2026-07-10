import { Constants } from '../common/Constants';
import { NavigationService } from '../common/NavigationService';
import { SearchBar } from '../components/SearchBar';
import { ServiceCard } from '../components/ServiceCard';
import { NoteModel } from '../model/NoteModel';
import { NoteStore } from '../database/NoteStore';

@Component
export struct HomePage {
  @Prop @Watch('onRefresh') refreshCounter: number = 0;
  @State totalNoteCount: number = 0;
  @State todayCount: number = 0;
  @State recentTitle: string = '';
  @State recentNoteId: string = '';
  @State dateStr: string = '';
  private noteStore: NoteStore = new NoteStore();

  onRefresh(): void { this.refreshData(); }

  aboutToAppear(): void {
    this.refreshData();
    this.dateStr = this.getCurrentDate();
  }

  build() {
    Scroll() {
      Column() {
        // ── Header Card ──
        Column() {
          Row() {
            Column() {
              Text(this.getGreeting())
                .fontSize(24).fontWeight(FontWeight.Bold)
                .fontColor(Color.White)

              Text(this.dateStr || '2026年7月9日')
                .fontSize(13).fontColor('#FFFFFFCC')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Column() {
              Text(`${this.totalNoteCount}`)
                .fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color.White)
              Text('笔记')
                .fontSize(11).fontColor('#FFFFFFCC')
            }
            .alignItems(HorizontalAlign.Center)
            .margin({ left: 16 })

            Column() {
              Text(`${this.todayCount}`)
                .fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color.White)
              Text('今日')
                .fontSize(11).fontColor('#FFFFFFCC')
            }
            .alignItems(HorizontalAlign.Center)
            .margin({ left: 16 })
          }
          .width('100%')
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 24, bottom: 24 })
        .borderRadius(20)
        .linearGradient({
          angle: 135,
          colors: [['#1E88E5', 0], ['#42A5F5', 0.5], ['#1565C0', 1]]
        })
        .margin({ left: 16, right: 16, top: 12 })
        .shadow({ radius: 12, color: '#301E88E5', offsetY: 4 })

        // ── Search Bar ──
        Row() {
          SearchBar({
            placeholder: '搜索笔记...',
            showVoiceButton: false,
            showBackButton: false,
            onSubmit: (text: string) => {
              NavigationService.pushSearch(text);
            }
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .margin({ top: 20 })
        .onClick(() => { NavigationService.pushSearch(); })

        // ── Quick Actions ──
        Row() {
          this.ActionButton('＋', '新建', '#1E88E5', '#E3F2FD', () => {
            NavigationService.pushEditor();
          })
          this.ActionButton('📋', '全部笔记', '#43A047', '#E8F5E9', () => {
            NavigationService.pushNoteList();
          })
          this.ActionButton('🔍', '搜索', '#FF6F00', '#FFF3E0', () => {
            NavigationService.pushSearch();
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ top: 20 })

        // ── Section: 最近 ──
        Row() {
          Text('📌').fontSize(16).margin({ right: 6 })
          Text('最近编辑').fontSize(16).fontWeight(FontWeight.Bold)
            .fontColor(Constants.COLOR_TEXT_PRIMARY)
        }
        .width('100%').padding({ left: 20, right: 20 })
        .margin({ top: 24, bottom: 10 })

        Column() {
          Row() {
            Column() {
              Text(this.recentTitle || '还没有笔记')
                .fontSize(15).fontWeight(FontWeight.Medium)
                .fontColor(this.recentTitle ? Constants.COLOR_TEXT_PRIMARY : Constants.COLOR_TEXT_HINT)
                .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })

              Text(this.recentTitle ? '点击继续编辑 →' : '点击新建第一条笔记')
                .fontSize(12).fontColor(Constants.COLOR_TEXT_SECONDARY)
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text('›')
              .fontSize(22).fontColor(Constants.COLOR_TEXT_HINT)
          }
          .width('100%').padding(16)
          .onClick(() => {
            if (this.recentNoteId) {
              NavigationService.pushEditor(this.recentNoteId);
            } else {
              NavigationService.pushEditor();
            }
          })
        }
        .width('100%')
        .backgroundColor(Color.White).borderRadius(14)
        .margin({ left: 16, right: 16 })
        .shadow({ radius: 4, color: '#0D000000', offsetY: 1 })
        .onClick(() => {
          if (this.recentNoteId) { NavigationService.pushEditor(this.recentNoteId); }
        })

        // ── Section: 每日回顾 ──
        Row() {
          Text('🌟').fontSize(16).margin({ right: 6 })
          Text('每日学习回顾').fontSize(16).fontWeight(FontWeight.Bold)
            .fontColor(Constants.COLOR_TEXT_PRIMARY)
        }
        .width('100%').padding({ left: 20, right: 20 })
        .margin({ top: 24, bottom: 10 })

        Column() {
          Row() {
            Text(this.todayCount > 0 ? '📝' : '💤')
              .fontSize(32)

            Column() {
              Text(this.todayCount > 0
                ? `今天已记录 ${this.todayCount} 条笔记`
                : '今天还没有记笔记')
                .fontSize(15).fontWeight(FontWeight.Medium)
                .fontColor(Constants.COLOR_TEXT_PRIMARY)

              Text(this.todayCount > 0
                ? '点击查看今日笔记 →'
                : '写点什么开始积累知识吧')
                .fontSize(12).fontColor(Constants.COLOR_TEXT_SECONDARY)
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 12 })
          }
          .width('100%').padding(16)
        }
        .width('100%')
        .backgroundColor('#E3F2FD').borderRadius(14)
        .margin({ left: 16, right: 16 })
        .shadow({ radius: 4, color: '#0D000000', offsetY: 1 })
        .onClick(() => {
          NavigationService.pushNoteList(true);
        })

        Blank(24)
      }
      .width('100%')
    }
    .scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off)
    .width('100%').height('100%')
    .backgroundColor(Constants.COLOR_BACKGROUND)
    .onAppear(() => { this.refreshData(); })
  }

  @Builder
  ActionButton(icon: string, label: string, iconColor: string, bgColor: string, onClick: () => void) {
    Column() {
      Text(icon)
        .fontSize(28)
        .width(56).height(56)
        .textAlign(TextAlign.Center)
        .backgroundColor(bgColor)
        .borderRadius(16)
        .margin({ bottom: 8 })

      Text(label)
        .fontSize(12).fontColor(Constants.COLOR_TEXT_PRIMARY)
        .fontWeight(FontWeight.Medium)
    }
    .alignItems(HorizontalAlign.Center)
    .onClick(onClick)
  }

  private refreshData(): void {
    this.noteStore.getTotalCount().then((count: number) => {
      this.totalNoteCount = count;
    });
    this.noteStore.getTodayCount().then((count: number) => {
      this.todayCount = count;
    });
    this.noteStore.getRecent(1).then((notes: NoteModel[]) => {
      if (notes.length > 0) {
        this.recentTitle = notes[0].title;
        this.recentNoteId = notes[0].id;
      }
    });
  }

  private getGreeting(): string {
    const h = new Date().getHours();
    if (h < 6) return '🌙 夜深了';
    if (h < 12) return '☀️ 早上好';
    if (h < 18) return '🌤️ 下午好';
    return '🌙 晚上好';
  }

  private getCurrentDate(): string {
    const d = new Date();
    const days = ['日', '一', '二', '三', '四', '五', '六'];
    return `${d.getFullYear()}年${d.getMonth() + 1}月${d.getDate()}日 星期${days[d.getDay()]}`;
  }
}
