@Entry
@Component
struct WidgetCardCard {
  @LocalStorageProp('totalNotes') totalNotes: string = '0';
  @LocalStorageProp('todayCount') todayCount: string = '0';
  @LocalStorageProp('recentTitle') recentTitle: string = '';

  build() {
    Stack() {
      Column() {
        Row() {
          Text('📖').fontSize(18)
          Text(' 知识库').fontSize(16).fontWeight(FontWeight.Bold).fontColor(Color.White)
        }.width('100%').justifyContent(FlexAlign.Start)

        Blank()

        Row() {
          Column() {
            Text(this.totalNotes).fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color.White)
            Text('笔记').fontSize(10).fontColor('#99FFFFFF')
          }.alignItems(HorizontalAlign.Center).layoutWeight(1)

          Column() {
            Text(this.todayCount).fontSize(28).fontWeight(FontWeight.Bold).fontColor('#4CAF50')
            Text('今日').fontSize(10).fontColor('#99FFFFFF')
          }.alignItems(HorizontalAlign.Center).layoutWeight(1)
        }.width('100%')

        if (this.recentTitle.trim()) {
          Text(this.recentTitle).fontSize(11).fontColor('#99FFFFFF')
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%').margin({ top: 6 })
        }
      }
      .width('100%').height('100%')
      .padding(12)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.End)
    }
    .width('100%').height('100%')
    .linearGradient({
      angle: 135,
      colors: [['#1E88E5', 0], ['#1565C0', 1]]
    })
    .onClick(() => {
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: { message: 'open' }
      });
    })
  }
}
