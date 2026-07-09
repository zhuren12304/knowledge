import { Constants } from '../common/Constants';

/**
 * Horizontal scrolling filter chip bar.
 * Supports selection state and emits the selected filter value.
 */
@Component
export struct FilterChipBar {
  @Prop chips: ChipItem[] = [];
  @State selectedIndex: number = 0;
  onChipSelected?: (index: number, item: ChipItem) => void;

  build() {
    Scroll() {
      Row() {
        ForEach(this.chips, (chip: ChipItem, index: number) => {
          Text(chip.label)
            .fontSize(Constants.FONT_MD)
            .fontColor(this.selectedIndex === index
              ? Constants.COLOR_SURFACE
              : Constants.COLOR_TEXT_SECONDARY)
            .fontWeight(this.selectedIndex === index
              ? FontWeight.Medium
              : FontWeight.Normal)
            .padding({
              left: Constants.SPACE_LG,
              right: Constants.SPACE_LG,
              top: Constants.SPACE_SM,
              bottom: Constants.SPACE_SM
            })
            .backgroundColor(this.selectedIndex === index
              ? Constants.COLOR_PRIMARY
              : Constants.COLOR_BACKGROUND)
            .borderRadius(Constants.RADIUS_FULL)
            .margin({ right: Constants.SPACE_SM })
            .onClick(() => {
              this.selectedIndex = index;
              if (this.onChipSelected) {
                this.onChipSelected(index, chip);
              }
            })
        }, (chip: ChipItem) => chip.value)
      }
      .padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG })
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .height(48)
    .padding({ top: Constants.SPACE_SM, bottom: Constants.SPACE_SM })
  }
}

/**
 * Data type for a single filter chip.
 */
export class ChipItem {
  label: string = '';
  value: string = '';
  type: 'category' | 'tag' | 'sort' = 'category';

  constructor(label: string, value: string, type: 'category' | 'tag' | 'sort' = 'category') {
    this.label = label;
    this.value = value;
    this.type = type;
  }
}
