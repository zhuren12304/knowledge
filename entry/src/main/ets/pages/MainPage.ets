import { Constants } from '../common/Constants';
import { NavigationService } from '../common/NavigationService';
import { HomePage } from './HomePage';
import { NoteListPage } from './NoteListPage';
import { CategoryPage } from './CategoryPage';
import { ProfilePage } from './ProfilePage';
import { NoteEditorPage } from './NoteEditorPage';
import { SearchPage } from './SearchPage';

@Entry
@Component
struct MainPage {
  @Provide('activeTab') currentTabIndex: number = 0;
  @State refreshTrigger: number = 0;

  build() {
    Navigation(NavigationService.navStack) {
      Tabs({ barPosition: BarPosition.End, index: this.currentTabIndex }) {
        TabContent() { HomePage({ refreshCounter: this.refreshTrigger }) }
          .tabBar(this.TabBarBuilder('📖', '首页', 0))

        TabContent() { NoteListPage({ refreshCounter: this.refreshTrigger }) }
          .tabBar(this.TabBarBuilder('📝', '笔记', 1))

        TabContent() { CategoryPage({ refreshCounter: this.refreshTrigger }) }
          .tabBar(this.TabBarBuilder('📂', '分类', 2))

        TabContent() { ProfilePage() }
          .tabBar(this.TabBarBuilder('👤', '我的', 3))
      }
      .barHeight(Constants.TAB_BAR_HEIGHT)
      .barBackgroundColor('#FAFAFA')
      .animationDuration(200)
      .onChange((index: number) => {
        this.currentTabIndex = index;
        this.refreshTrigger++;
      })
      .width('100%').height('100%')
    }
    .navDestination(this.navBuilder)
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .hideToolBar(true)
    .width('100%').height('100%')
    .onNavBarStateChange((isVisible: boolean) => {
      if (!isVisible) { this.refreshTrigger++; }
    })
  }

  @Builder
  navBuilder(name: string, param: Object) {
    NavDestination() {
      if (name === 'NoteEditor') {
        NoteEditorPage({ noteId: this.getParamStr(param, 'noteId') })
      } else if (name === 'Search') {
        SearchPage({ initialKeyword: this.getParamStr(param, 'keyword') })
      } else if (name === 'NoteList') {
        NoteListPage({
          refreshCounter: 0,
          todayOnly: this.getParamStr(param, 'todayOnly') === '1'
        })
      }
    }
  }

  private getParamStr(param: Object, key: string): string {
    const rec = param as Record<string, string>;
    return rec && rec[key] ? rec[key] : '';
  }

  @Builder
  TabBarBuilder(icon: string, label: string, index: number) {
    Column() {
      Text(icon).fontSize(22)
        .fontColor(this.currentTabIndex === index ? Constants.COLOR_PRIMARY : Constants.COLOR_TEXT_HINT)
      Text(label).fontSize(10)
        .fontColor(this.currentTabIndex === index ? Constants.COLOR_PRIMARY : Constants.COLOR_TEXT_HINT)
        .fontWeight(this.currentTabIndex === index ? FontWeight.Medium : FontWeight.Normal)
        .margin({ top: 2 })
    }
    .alignItems(HorizontalAlign.Center).justifyContent(FlexAlign.Center)
    .width('100%').height('100%').padding({ top: 4, bottom: 6 })
  }
}
