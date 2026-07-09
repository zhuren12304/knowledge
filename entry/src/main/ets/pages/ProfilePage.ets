import { Constants } from '../common/Constants';
import { NoteStore } from '../database/NoteStore';
import { CloudSyncManager, SyncState } from '../database/CloudSyncManager';

/**
 * Profile / Settings page — stats, cloud sync status, and settings.
 * Fourth tab in MainPage.
 */
@Component
export struct ProfilePage {
  @State totalNotes: number = 0;
  @State syncState: string = '未配置';
  private noteStore: NoteStore = new NoteStore();

  aboutToAppear(): void {
    this.noteStore.getTotalCount().then((count: number) => {
      this.totalNotes = count;
    });
    this.updateSyncState();
  }

  build() {
    Column() {
      // ── Profile Header ──
      Row() {
        Column() {
          Text('👤')
            .fontSize(36)
        }
        .width(64)
        .height(64)
        .backgroundColor(Constants.COLOR_PRIMARY_LIGHT)
        .borderRadius(32)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)

        Blank(Constants.SPACE_LG)

        Column() {
          Text('同学你好')
            .fontSize(Constants.FONT_XL)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constants.COLOR_TEXT_PRIMARY)

          Text(`已创建 ${this.totalNotes} 条笔记`)
            .fontSize(Constants.FONT_SM)
            .fontColor(Constants.COLOR_TEXT_SECONDARY)
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({
        left: Constants.SPACE_LG,
        right: Constants.SPACE_LG,
        top: Constants.SPACE_XXL,
        bottom: Constants.SPACE_XL
      })
      .backgroundColor(Constants.COLOR_SURFACE)

      // ── Stats Row ──
      Row() {
        this.StatItem(`${this.totalNotes}`, '笔记总数')
        this.StatItem('6', '分类')
        this.StatItem('12', '标签')
        this.StatItem('7', '连续天数')
      }
      .width('100%')
      .padding({
        left: Constants.SPACE_LG,
        right: Constants.SPACE_LG,
        top: Constants.SPACE_XL,
        bottom: Constants.SPACE_XL
      })
      .backgroundColor(Constants.COLOR_SURFACE)
      .justifyContent(FlexAlign.SpaceEvenly)

      Blank(Constants.SPACE_LG)

      // ── Cloud Sync Status ──
      Column() {
        Row() {
          Text('☁️')
            .fontSize(20)
            .margin({ right: Constants.SPACE_MD })

          Column() {
            Text('云同步')
              .fontSize(Constants.FONT_LG)
              .fontColor(Constants.COLOR_TEXT_PRIMARY)

            Text(this.getSyncStatusText())
              .fontSize(Constants.FONT_SM)
              .fontColor(this.getSyncColor())
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Text('›')
            .fontSize(20)
            .fontColor(Constants.COLOR_TEXT_HINT)
        }
        .width('100%')
        .padding({
          left: Constants.SPACE_LG,
          right: Constants.SPACE_LG,
          top: Constants.SPACE_LG,
          bottom: Constants.SPACE_LG
        })

        Divider().color(Constants.COLOR_DIVIDER).margin({ left: 48, right: Constants.SPACE_LG })

        this.SettingItem('📊', '数据统计', '查看详细学习数据')
        Divider().color(Constants.COLOR_DIVIDER).margin({ left: 48, right: Constants.SPACE_LG })
        this.SettingItem('🔔', '学习提醒', '每天 20:00')
        Divider().color(Constants.COLOR_DIVIDER).margin({ left: 48, right: Constants.SPACE_LG })
        this.SettingItem('🎨', '主题设置', '跟随系统')
        Divider().color(Constants.COLOR_DIVIDER).margin({ left: 48, right: Constants.SPACE_LG })
        this.SettingItem('ℹ️', '关于', 'v1.0.0')
      }
      .width('100%')
      .backgroundColor(Constants.COLOR_SURFACE)
      .borderRadius(Constants.RADIUS_MD)
      .margin({ left: Constants.SPACE_LG, right: Constants.SPACE_LG })

      Blank()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.COLOR_BACKGROUND)
  }

  @Builder
  StatItem(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize(Constants.FONT_XXL)
        .fontWeight(FontWeight.Bold)
        .fontColor(Constants.COLOR_PRIMARY)

      Text(label)
        .fontSize(Constants.FONT_XS)
        .fontColor(Constants.COLOR_TEXT_SECONDARY)
        .margin({ top: 2 })
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  SettingItem(icon: string, title: string, subtitle: string) {
    Row() {
      Text(icon)
        .fontSize(20)
        .margin({ right: Constants.SPACE_MD })

      Column() {
        Text(title)
          .fontSize(Constants.FONT_LG)
          .fontColor(Constants.COLOR_TEXT_PRIMARY)

        Text(subtitle)
          .fontSize(Constants.FONT_SM)
          .fontColor(Constants.COLOR_TEXT_HINT)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('›')
        .fontSize(20)
        .fontColor(Constants.COLOR_TEXT_HINT)
    }
    .width('100%')
    .padding({
      left: Constants.SPACE_LG,
      right: Constants.SPACE_LG,
      top: Constants.SPACE_LG,
      bottom: Constants.SPACE_LG
    })
  }

  private getSyncStatusText(): string {
    const state = CloudSyncManager.getInstance().getState();
    switch (state) {
      case SyncState.DISABLED:
        return '待配置（需AGC账号）';
      case SyncState.IDLE:
        return '已连接，等待同步';
      case SyncState.SYNCING:
        return '正在同步中...';
      case SyncState.ERROR:
        return '同步出错，请检查网络';
      default:
        return '未知';
    }
  }

  private getSyncColor(): string {
    const state = CloudSyncManager.getInstance().getState();
    switch (state) {
      case SyncState.DISABLED:
        return Constants.COLOR_TEXT_HINT;
      case SyncState.IDLE:
        return Constants.COLOR_SUCCESS;
      case SyncState.SYNCING:
        return Constants.COLOR_PRIMARY;
      case SyncState.ERROR:
        return Constants.COLOR_ERROR;
      default:
        return Constants.COLOR_TEXT_HINT;
    }
  }

  private updateSyncState(): void {
    const state = CloudSyncManager.getInstance().getState();
    this.syncState = state.toString();
  }
}
