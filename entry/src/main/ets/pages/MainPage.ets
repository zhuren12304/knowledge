import { Constants } from '../common/Constants';
import { HomePage } from './HomePage';
import { NoteListPage } from './NoteListPage';
import { CategoryPage } from './CategoryPage';
import { ProfilePage } from './ProfilePage';

/**
 * Main entry page — bottom tab navigation container.
 */
@Entry
@Component
struct MainPage {
  @Provide('activeTab') currentTabIndex: number = 0;
  @State refreshTrigger: number = 0;

  onPageShow(): void {
    this.refreshTrigger++;
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentTabIndex }) {
      TabContent() {
        HomePage({ refreshCounter: this.refreshTrigger })
      }
      .tabBar(this.TabBarBuilder('📖', '首页', 0))

      TabContent() {
        NoteListPage({ refreshCounter: this.refreshTrigger })
      }
      .tabBar(this.TabBarBuilder('📝', '笔记', 1))

      TabContent() {
        CategoryPage({ refreshCounter: this.refreshTrigger })
      }
      .tabBar(this.TabBarBuilder('📂', '分类', 2))

      TabContent() {
        ProfilePage()
      }
      .tabBar(this.TabBarBuilder('👤', '我的', 3))
    }
    .barHeight(Constants.TAB_BAR_HEIGHT)
    .barBackgroundColor('#FAFAFA')
    .animationDuration(200)
    .onChange((index: number) => {
      this.currentTabIndex = index;
      this.refreshTrigger++;
    })
    .width('100%')
    .height('100%')
  }

  @Builder
  TabBarBuilder(icon: string, label: string, index: number) {
    Column() {
      Text(icon)
        .fontSize(22)
        .fontColor(this.currentTabIndex === index
          ? Constants.COLOR_PRIMARY
          : Constants.COLOR_TEXT_HINT)

      Text(label)
        .fontSize(10)
        .fontColor(this.currentTabIndex === index
          ? Constants.COLOR_PRIMARY
          : Constants.COLOR_TEXT_HINT)
        .fontWeight(this.currentTabIndex === index
          ? FontWeight.Medium
          : FontWeight.Normal)
        .margin({ top: 2 })
    }
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height('100%')
    .padding({ top: 4, bottom: 6 })
  }
}
