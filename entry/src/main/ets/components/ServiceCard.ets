import { Constants } from '../common/Constants';

/**
 * Service card for the home page — displays a titled section
 * like "Recent Notes" or "Daily Review" with icon, content, and action.
 */
@Component
export struct ServiceCard {
  @Prop title: string = '';
  @Prop icon: string = '';
  @Prop subtitle: string = '';
  @Prop detail: string = '';
  @Prop cardColor: string = Constants.COLOR_SURFACE;
  onCardClick?: () => void;

  build() {
    Column() {
      Row() {
        // Icon
        Text(this.icon)
          .fontSize(28)
          .margin({ right: Constants.SPACE_MD })

        // Title + Subtitle
        Column() {
          Text(this.title)
            .fontSize(Constants.FONT_LG)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constants.COLOR_TEXT_PRIMARY)

          if (this.subtitle) {
            Text(this.subtitle)
              .fontSize(Constants.FONT_SM)
              .fontColor(Constants.COLOR_TEXT_SECONDARY)
              .margin({ top: 2 })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // Arrow
        Text('›')
          .fontSize(24)
          .fontColor(Constants.COLOR_TEXT_HINT)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (this.detail) {
        Blank(Constants.SPACE_MD)

        Row() {
          Text(this.detail)
            .fontSize(Constants.FONT_MD)
            .fontColor(Constants.COLOR_PRIMARY)
            .fontWeight(FontWeight.Medium)

          Text(' →')
            .fontSize(Constants.FONT_MD)
            .fontColor(Constants.COLOR_PRIMARY)
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
      }
    }
    .width('100%')
    .padding(Constants.SPACE_LG)
    .backgroundColor(this.cardColor)
    .borderRadius(Constants.RADIUS_LG)
    .shadow({
      radius: 8,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => {
      if (this.onCardClick) {
        this.onCardClick();
      }
    })
  }
}
