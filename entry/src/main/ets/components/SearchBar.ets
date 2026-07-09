import { Constants } from '../common/Constants';

/**
 * Search bar with optional voice-input button.
 * Emits search text changes and submit events via callbacks.
 */
@Component
export struct SearchBar {
  @Prop placeholder: string = '搜索笔记...';
  @Prop showVoiceButton: boolean = true;
  @Prop showBackButton: boolean = false;
  @State searchText: string = '';
  onSubmit?: (text: string) => void;
  onChange?: (text: string) => void;
  onVoiceClick?: () => void;
  onBackClick?: () => void;

  build() {
    Row() {
      // Back button (for search page)
      if (this.showBackButton) {
        Text('←')
          .fontSize(22)
          .fontColor(Constants.COLOR_TEXT_PRIMARY)
          .margin({ right: Constants.SPACE_MD })
          .onClick(() => {
            if (this.onBackClick) {
              this.onBackClick();
            }
          })
      }

      // Search input area
      Row() {
        Text('🔍')
          .fontSize(16)
          .margin({ right: Constants.SPACE_SM })

        TextInput({ placeholder: this.placeholder, text: this.searchText })
          .placeholderColor(Constants.COLOR_TEXT_HINT)
          .fontSize(Constants.FONT_MD)
          .backgroundColor(Color.Transparent)
          .border({ width: 0 })
          .layoutWeight(1)
          .onChange((value: string) => {
            this.searchText = value;
            if (this.onChange) {
              this.onChange(value);
            }
          })
          .onSubmit((_enterKey: EnterKeyType) => {
            if (this.onSubmit) {
              this.onSubmit(this.searchText);
            }
          })
      }
      .layoutWeight(1)

      // Voice input button
      if (this.showVoiceButton) {
        Text('🎤')
          .fontSize(20)
          .margin({ left: Constants.SPACE_MD })
          .onClick(() => {
            if (this.onVoiceClick) {
              this.onVoiceClick();
            }
          })
      }
    }
    .width('100%')
    .height(Constants.SEARCH_BAR_HEIGHT)
    .padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG })
    .backgroundColor(Constants.COLOR_SURFACE)
    .borderRadius(Constants.RADIUS_FULL)
  }
}
