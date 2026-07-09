/**
 * Reusable input dialog for creating/editing category and tag names.
 */
@CustomDialog
export struct InputDialog {
  controller: CustomDialogController;
  title: string = '';
  placeholder: string = '请输入名称';
  initialValue: string = '';
  confirm?: (value: string) => void;
  inputValue: string = '';

  aboutToAppear(): void {
    this.inputValue = this.initialValue;
  }

  build() {
    Column() {
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 24, bottom: 16 })

      TextInput({ placeholder: this.placeholder, text: this.inputValue })
        .width('90%')
        .margin({ bottom: 20 })
        .onChange((value: string) => {
          this.inputValue = value;
        })

      Row() {
        Button('取消')
          .fontSize(15)
          .backgroundColor('#F5F5F5')
          .fontColor('#757575')
          .width('40%')
          .onClick(() => {
            this.controller.close();
          })

        Blank(16)

        Button('确定')
          .fontSize(15)
          .backgroundColor('#1E88E5')
          .width('40%')
          .onClick(() => {
            if (this.confirm && this.inputValue.trim()) {
              this.confirm(this.inputValue.trim());
            }
            this.controller.close();
          })
      }
      .width('90%')
      .margin({ bottom: 24 })
    }
    .borderRadius(16)
    .backgroundColor(Color.White)
  }
}
