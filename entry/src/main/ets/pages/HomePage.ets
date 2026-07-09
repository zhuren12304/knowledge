import { router } from '@kit.ArkUI';
import { Constants } from '../common/Constants';
import { SearchBar } from '../components/SearchBar';
import { ServiceCard } from '../components/ServiceCard';
import { NoteModel } from '../model/NoteModel';
import { NoteStore } from '../database/NoteStore';

/**
 * Home page — greeting, service cards, and quick-action buttons.
 */
@Component
export struct HomePage {
  @Prop @Watch('onRefresh') refreshCounter: number = 0;
  @State totalNoteCount: number = 0;
  @State dailyCount: number = 3;
  @State streak: number = 7;
  @State recentTitle: string = '';
  @State dateStr: string = '';
  private noteStore: NoteStore = new NoteStore();

  onRefresh(): void {
    this.refreshData();
  }

  aboutToAppear(): void {
    this.refreshData();
  }

  build() {
    Scroll() {
      Column() {
        this.GreetingSection()

        Blank(Constants.SPACE_XL)

        Row() {
          SearchBar({
            placeholder: '搜索笔记...',
            showVoiceButton: true,
            showBackButton: false,
            onSubmit: (text: string) => {
              router.pushUrl({ url: 'pages/SearchPage', params: { keyword: text } });
            }
          })
        }
        .width('100%')
        .padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG })
        .onClick(() => {
          router.pushUrl({ url: 'pages/SearchPage' });
        })

        Blank(Constants.SPACE_XXL)

        Text('快捷入口')
          .fontSize(Constants.FONT_XL)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constants.COLOR_TEXT_PRIMARY)
          .width('100%')
          .padding({ left: Constants.SPACE_LG })
          .margin({ bottom: Constants.SPACE_MD })

        ServiceCard({
          title: '最近编辑',
          icon: '📌',
          subtitle: this.recentTitle
            ? `${this.recentTitle}`
            : `共 ${this.totalNoteCount} 条笔记`,
          detail: '查看全部',
          onCardClick: () => {
            router.pushUrl({ url: 'pages/NoteListWrapperPage' });
          }
        })

        Blank(Constants.SPACE_LG)

        ServiceCard({
          title: '每日学习回顾',
          icon: '🌟',
          subtitle: `今日已记 ${this.dailyCount} 条，连续 ${this.streak} 天`,
          detail: '查看回顾',
          cardColor: '#E3F2FD',
          onCardClick: () => {
            router.pushUrl({ url: 'pages/NoteListWrapperPage' });
          }
        })

        Blank(Constants.SPACE_XXL)

        Text('快速操作')
          .fontSize(Constants.FONT_XL)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constants.COLOR_TEXT_PRIMARY)
          .width('100%')
          .padding({ left: Constants.SPACE_LG })
          .margin({ bottom: Constants.SPACE_MD })

        Row() {
          this.QuickActionButton('＋', '新建笔记', Constants.COLOR_PRIMARY, '#E3F2FD', () => {
            router.pushUrl({ url: 'pages/NoteEditorPage' });
          })
          this.QuickActionButton('🎤', '语音录入', '#FF6F00', '#FFF3E0', () => {
            router.pushUrl({ url: 'pages/NoteEditorPage', params: { useVoice: true } });
          })
          this.QuickActionButton('📋', '全部笔记', '#43A047', '#E8F5E9', () => {
            router.pushUrl({ url: 'pages/NoteListWrapperPage' });
          })
        }
        .width('100%')
        .padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG })
        .justifyContent(FlexAlign.SpaceBetween)

        Blank(Constants.SPACE_XXL)
      }
      .padding({ top: Constants.SPACE_LG })
      .width('100%')
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.COLOR_BACKGROUND)
    .onAppear(() => {
      this.refreshData();
    })
  }

  @Builder
  GreetingSection() {
    Column() {
      Row() {
        Text('👋 你好，同学!')
          .fontSize(Constants.FONT_TITLE)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constants.COLOR_TEXT_PRIMARY)
      }
      .width('100%')
      .padding({ left: Constants.SPACE_LG })

      Blank(Constants.SPACE_XS)

      Text(this.dateStr || '2026年7月7日 星期二')
        .fontSize(Constants.FONT_MD)
        .fontColor(Constants.COLOR_TEXT_SECONDARY)
        .width('100%')
        .padding({ left: Constants.SPACE_LG })
    }
  }

  @Builder
  QuickActionButton(icon: string, label: string, iconColor: string, bgColor: string, onClick: () => void) {
    Column() {
      Text(icon)
        .fontSize(24)
        .width(52)
        .height(52)
        .textAlign(TextAlign.Center)
        .backgroundColor(bgColor)
        .borderRadius(Constants.RADIUS_LG)
        .margin({ bottom: Constants.SPACE_SM })

      Text(label)
        .fontSize(Constants.FONT_SM)
        .fontColor(Constants.COLOR_TEXT_PRIMARY)
    }
    .alignItems(HorizontalAlign.Center)
    .onClick(onClick)
  }

  private refreshData(): void {
    this.noteStore.getTotalCount().then((count: number) => {
      this.totalNoteCount = count;
    });

    this.noteStore.getRecent(1).then((notes: NoteModel[]) => {
      if (notes.length > 0) {
        this.recentTitle = notes[0].title;
      }
    });
  }
}
