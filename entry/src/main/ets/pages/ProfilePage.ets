import { Constants } from '../common/Constants';
import { NoteStore } from '../database/NoteStore';
import { CategoryStore } from '../database/CategoryStore';
import { TagStore } from '../database/TagStore';
import { CloudSyncManager, SyncState } from '../database/CloudSyncManager';

@Component
export struct ProfilePage {
  @State totalNotes: number = 0;
  @State totalCategories: number = 0;
  @State totalTags: number = 0;
  private noteStore: NoteStore = new NoteStore();
  private categoryStore: CategoryStore = new CategoryStore();
  private tagStore: TagStore = new TagStore();

  aboutToAppear(): void {
    this.noteStore.getTotalCount().then((count: number) => { this.totalNotes = count; });
    this.categoryStore.getAll().then((cats) => { this.totalCategories = cats.length; });
    this.tagStore.getAll().then((t) => { this.totalTags = t.length; });
  }

  build() {
    Scroll() {
      Column() {
        // ── Profile Header Card ──
        Column() {
          Row() {
            Column() {
              Text('👤').fontSize(28)
            }
            .width(56).height(56)
            .backgroundColor('#FFFFFF33').borderRadius(28)
            .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)

            Column() {
              Text('同学你好').fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.White)
              Text(`已创建 ${this.totalNotes} 条笔记`).fontSize(12).fontColor('#FFFFFFCC').margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start).margin({ left: 14 }).layoutWeight(1)
          }
          .width('100%')

          Blank(16)

          Row() {
            this.HeaderStat(`${this.totalNotes}`, '笔记')
            this.HeaderStat(`${this.totalCategories}`, '分类')
            this.HeaderStat(`${this.totalTags}`, '标签')
          }
          .width('100%').justifyContent(FlexAlign.SpaceAround)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 24, bottom: 20 })
        .borderRadius(20)
        .linearGradient({
          angle: 135,
          colors: [['#1E88E5', 0], ['#42A5F5', 0.5], ['#1565C0', 1]]
        })
        .margin({ left: 16, right: 16, top: 12 })
        .shadow({ radius: 12, color: '#301E88E5', offsetY: 4 })

        // ── Cloud Sync ──
        Column() {
          Row() {
            Text('☁️').fontSize(22).margin({ right: 12 })
            Column() {
              Text('云同步').fontSize(15).fontWeight(FontWeight.Medium).fontColor(Constants.COLOR_TEXT_PRIMARY)
              Text(this.getSyncStatusText()).fontSize(12).fontColor(this.getSyncColor()).margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start).layoutWeight(1)
            Text('›').fontSize(20).fontColor(Constants.COLOR_TEXT_HINT)
          }
          .width('100%').padding(14)
        }
        .width('100%').backgroundColor(Color.White).borderRadius(14)
        .margin({ left: 16, right: 16, top: 16 })
        .shadow({ radius: 4, color: '#0D000000', offsetY: 1 })

        // ── Settings List ──
        Column() {
          this.SettingItem('📊', '数据统计', '查看学习数据')
          Divider().color(Constants.COLOR_DIVIDER).margin({ left: 52 })
          this.SettingItem('🔔', '学习提醒', '每日 20:00')
          Divider().color(Constants.COLOR_DIVIDER).margin({ left: 52 })
          this.SettingItem('🎨', '主题设置', '跟随系统')
          Divider().color(Constants.COLOR_DIVIDER).margin({ left: 52 })
          this.SettingItem('ℹ️', '关于', '知识库 v1.0.0')
        }
        .width('100%').backgroundColor(Color.White).borderRadius(14)
        .margin({ left: 16, right: 16, top: 16 })
        .shadow({ radius: 4, color: '#0D000000', offsetY: 1 })

        Blank(24)
      }
      .width('100%')
    }
    .scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off)
    .width('100%').height('100%')
    .backgroundColor(Constants.COLOR_BACKGROUND)
    .onAppear(() => {
      this.noteStore.getTotalCount().then((count: number) => { this.totalNotes = count; });
    })
  }

  @Builder
  HeaderStat(value: string, label: string) {
    Column() {
      Text(value).fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color.White)
      Text(label).fontSize(11).fontColor('#FFFFFFCC').margin({ top: 2 })
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  SettingItem(icon: string, title: string, subtitle: string) {
    Row() {
      Text(icon).fontSize(20).margin({ right: 12 })
      Column() {
        Text(title).fontSize(15).fontColor(Constants.COLOR_TEXT_PRIMARY)
        Text(subtitle).fontSize(12).fontColor(Constants.COLOR_TEXT_HINT).margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start).layoutWeight(1)
      Text('›').fontSize(20).fontColor(Constants.COLOR_TEXT_HINT)
    }
    .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
  }

  private getSyncStatusText(): string {
    switch (CloudSyncManager.getInstance().getState()) {
      case SyncState.DISABLED: return '待配置（需AGC账号）';
      case SyncState.IDLE: return '已连接，等待同步';
      case SyncState.SYNCING: return '正在同步中...';
      case SyncState.ERROR: return '同步出错，请检查网络';
      default: return '未知';
    }
  }

  private getSyncColor(): string {
    switch (CloudSyncManager.getInstance().getState()) {
      case SyncState.DISABLED: return Constants.COLOR_TEXT_HINT;
      case SyncState.IDLE: return Constants.COLOR_SUCCESS;
      case SyncState.SYNCING: return Constants.COLOR_PRIMARY;
      case SyncState.ERROR: return Constants.COLOR_ERROR;
      default: return Constants.COLOR_TEXT_HINT;
    }
  }
}
