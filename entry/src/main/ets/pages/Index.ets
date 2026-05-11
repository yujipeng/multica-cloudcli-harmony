import { TABS, TabConfig } from '../common/TabConfig';
import { WebTab } from './WebTab';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  private tabsController: TabsController = new TabsController();

  @Builder
  TabBuilder(item: TabConfig, index: number) {
    Column() {
      Text(item.iconGlyph)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .width(28)
        .height(28)
        .textAlign(TextAlign.Center)
        .borderRadius(14)
        .backgroundColor(this.currentIndex === index
          ? $r('app.color.tab_bar_active')
          : $r('app.color.tab_bar_inactive'))
        .fontColor('#FFFFFFFF');
      Text(item.labelResource)
        .fontSize(12)
        .margin({ top: 4 })
        .fontColor(this.currentIndex === index
          ? $r('app.color.tab_bar_active')
          : $r('app.color.tab_bar_inactive'));
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center);
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex, controller: this.tabsController }) {
        ForEach(TABS, (tab: TabConfig, index: number) => {
          TabContent() {
            WebTab({ tabKey: tab.key, initialUrl: tab.url })
          }
          .tabBar(this.TabBuilder(tab, index));
        }, (tab: TabConfig) => tab.key);
      }
      .vertical(false)
      .scrollable(false)
      .barMode(BarMode.Fixed)
      .barHeight(64)
      .barBackgroundColor($r('app.color.tab_bar_background'))
      .animationDuration(200)
      .onChange((index: number) => {
        this.currentIndex = index;
      })
      .width('100%')
      .height('100%');
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background'));
  }
}
