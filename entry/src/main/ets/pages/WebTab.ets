import { webview } from '@kit.ArkWeb';

@Component
export struct WebTab {
  @Prop tabKey: string = '';
  @Prop initialUrl: string = 'about:blank';

  private controller: webview.WebviewController = new webview.WebviewController();
  @State isLoading: boolean = true;
  @State hasContent: boolean = false;

  aboutToAppear(): void {
    this.hasContent = this.initialUrl.length > 0 && this.initialUrl !== 'about:blank';
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      if (this.hasContent) {
        Web({ src: this.initialUrl, controller: this.controller })
          .domStorageAccess(true)
          .databaseAccess(true)
          .geolocationAccess(false)
          .mixedMode(MixedMode.None)
          .javaScriptAccess(true)
          .fileAccess(false)
          .onPageBegin(() => {
            this.isLoading = true;
          })
          .onPageEnd(() => {
            this.isLoading = false;
          })
          .onErrorReceive(() => {
            this.isLoading = false;
          })
          .width('100%')
          .height('100%');

        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(48)
              .height(48);
            Text($r('app.string.loading_label'))
              .fontSize(14)
              .margin({ top: 8 });
          }
        }
      } else {
        Column() {
          Text($r('app.string.empty_label'))
            .fontSize(16)
            .fontColor('#FF8E8E93');
          Text(`tab: ${this.tabKey}`)
            .fontSize(12)
            .fontColor('#FFB0B0B5')
            .margin({ top: 4 });
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background'));
  }
}
