import { TagModel } from '../model/CategoryModel';
import { Constants } from '../common/Constants';

@CustomDialog
export struct TagPickerDialog {
  controller: CustomDialogController;
  tags: TagModel[] = [];
  selected: string[] = [];
  multiSelect: boolean = true;
  onConfirm?: (selected: string[]) => void;
  @State checked: boolean[] = [];

  aboutToAppear(): void {
    this.checked = this.tags.map(t => this.selected.indexOf(t.name) >= 0);
  }

  build() {
    Column() {
      Text(this.multiSelect ? '选择标签' : '选择分类')
        .fontSize(18).fontWeight(FontWeight.Bold)
        .margin({ top: 20, bottom: 12 })

      if (this.tags.length === 0) {
        Text('暂无数据')
          .fontSize(14).fontColor(Constants.COLOR_TEXT_HINT)
          .margin({ top: 20, bottom: 20 })
      } else {
        List() {
          ForEach(this.tags, (tag: TagModel, index: number) => {
            ListItem() {
              Row() {
                Text(this.multiSelect
                  ? (this.checked[index] ? '☑' : '☐')
                  : (this.checked[index] ? '◉' : '○'))
                  .fontSize(18)
                  .fontColor(this.checked[index] ? Constants.COLOR_PRIMARY : Constants.COLOR_TEXT_HINT)
                  .margin({ right: 12 })

                Text(tag.name)
                  .fontSize(16).fontColor(Constants.COLOR_TEXT_PRIMARY)
                  .layoutWeight(1)

                Text(`${tag.noteCount}`)
                  .fontSize(12).fontColor(Constants.COLOR_TEXT_HINT)
              }
              .width('100%').padding({ top: 12, bottom: 12 })
              .onClick(() => {
                if (this.multiSelect) {
                  this.checked[index] = !this.checked[index];
                } else {
                  // Single select: uncheck all, check only selected
                  this.checked = this.tags.map((_t, i) => i === index);
                }
              })
            }
          }, (tag: TagModel, index: number) => `${index}`)
        }
        .width('100%')
        .constraintSize({ maxHeight: 360 })
        .scrollBar(BarState.Off)
      }

      Row() {
        Button('取消')
          .fontSize(15).backgroundColor('#F5F5F5').fontColor('#757575')
          .width('40%')
          .onClick(() => this.controller.close())

        Blank(12)
        Button('确定')
          .fontSize(15).backgroundColor(Constants.COLOR_PRIMARY)
          .width('40%')
          .onClick(() => {
            const result: string[] = [];
            this.tags.forEach((t, i) => {
              if (this.checked[i]) result.push(t.name);
            });
            if (this.onConfirm) this.onConfirm(result);
            this.controller.close();
          })
      }
      .width('100%').margin({ top: 16, bottom: 20 })
    }
    .padding({ left: 20, right: 20 })
    .borderRadius(16).backgroundColor(Color.White)
  }
}
