import { Constants } from '../common/Constants';

@Component
export struct RichToolbar {
  onBoldClick?: () => void;
  onItalicClick?: () => void;
  onUnderlineClick?: () => void;
  onBulletListClick?: () => void;
  onQuoteClick?: () => void;
  onCodeBlockClick?: () => void;
  onImageClick?: () => void;
  onVoiceClick?: () => void;

  build() {
    Row() {
      Button('B')
        .fontSize(18).fontWeight(FontWeight.Bold)
        .fontColor(Constants.COLOR_TEXT_PRIMARY)
        .backgroundColor(Color.Transparent)
        .width(36).height(36)
        .onClick(() => { if (this.onBoldClick) this.onBoldClick(); })

      Button('I')
        .fontSize(18).fontStyle(FontStyle.Italic)
        .fontColor(Constants.COLOR_TEXT_PRIMARY)
        .backgroundColor(Color.Transparent)
        .width(36).height(36)
        .onClick(() => { if (this.onItalicClick) this.onItalicClick(); })

      Button('U')
        .fontSize(16)
        .fontColor(Constants.COLOR_TEXT_PRIMARY)
        .backgroundColor(Color.Transparent)
        .width(36).height(36)
        .onClick(() => { if (this.onUnderlineClick) this.onUnderlineClick(); })

      Divider().vertical(true).height(20).color(Constants.COLOR_DIVIDER)
        .margin({ left: Constants.SPACE_SM, right: Constants.SPACE_SM })

      Button('≡')
        .fontSize(16)
        .fontColor(Constants.COLOR_TEXT_PRIMARY)
        .backgroundColor(Color.Transparent)
        .width(36).height(36)
        .onClick(() => { if (this.onBulletListClick) this.onBulletListClick(); })

      Button('❝')
        .fontSize(16)
        .fontColor(Constants.COLOR_TEXT_PRIMARY)
        .backgroundColor(Color.Transparent)
        .width(36).height(36)
        .onClick(() => { if (this.onQuoteClick) this.onQuoteClick(); })

      Button('<>')
        .fontSize(16)
        .fontColor(Constants.COLOR_TEXT_PRIMARY)
        .backgroundColor(Color.Transparent)
        .width(36).height(36)
        .onClick(() => { if (this.onCodeBlockClick) this.onCodeBlockClick(); })

      Divider().vertical(true).height(20).color(Constants.COLOR_DIVIDER)
        .margin({ left: Constants.SPACE_SM, right: Constants.SPACE_SM })

      Button('🖼')
        .fontSize(16)
        .backgroundColor(Color.Transparent)
        .width(36).height(36)
        .onClick(() => { if (this.onImageClick) this.onImageClick(); })

      Button('🎤')
        .fontSize(16)
        .backgroundColor(Color.Transparent)
        .width(36).height(36)
        .onClick(() => { if (this.onVoiceClick) this.onVoiceClick(); })
    }
    .width('100%')
    .height(Constants.TOOLBAR_HEIGHT)
    .padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG })
    .backgroundColor(Constants.COLOR_SURFACE)
    .justifyContent(FlexAlign.SpaceEvenly)
    .alignItems(VerticalAlign.Center)
    .border({ width: { top: 1 }, color: Constants.COLOR_DIVIDER })
  }
}
