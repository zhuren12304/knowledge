import { promptAction } from '@kit.ArkUI';
import { NoteModel } from '../model/NoteModel';
import { Constants } from '../common/Constants';

/**
 * Note card component — shows title, summary, tags, and time.
 * Supports click (open) and long-press (delete/pin menu).
 */
@Component
export struct NoteCard {
  @Prop note: NoteModel = new NoteModel('', '', '');
  @Prop highlight: string = '';
  onCardClick?: () => void;
  onDelete?: () => void;
  onTogglePin?: () => void;

  build() {
    Column() {
      Row() {
        if (this.note.isPinned) {
          Text('📌').fontSize(14).margin({ right: Constants.SPACE_SM })
        }
        Text() {
          this.HighlightSpans(this.note.title || '未命名笔记')
        }
        .fontSize(Constants.FONT_LG).fontWeight(FontWeight.Medium)
        .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).layoutWeight(1)
      }
      .width('100%')

      Blank(Constants.SPACE_SM)

      Text() {
        this.HighlightSpans(this.note.summary || '暂无内容')
      }
      .fontSize(Constants.FONT_MD).fontColor(Constants.COLOR_TEXT_SECONDARY)
      .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%')

      Blank(Constants.SPACE_MD)

      Row() {
        // Tags
        if (this.note.tags.length > 0) {
          ForEach(this.note.tags.slice(0, 2), (tag: string) => {
            Text(`#${tag}`)
              .fontSize(Constants.FONT_XS)
              .fontColor(Constants.COLOR_PRIMARY)
              .backgroundColor(Constants.COLOR_PRIMARY_LIGHT)
              .borderRadius(Constants.RADIUS_SM)
              .padding({
                left: Constants.SPACE_SM,
                right: Constants.SPACE_SM,
                top: 2,
                bottom: 2
              })
              .margin({ right: Constants.SPACE_SM })
          }, (tag: string) => tag)
        }

        Blank()

        Text(this.formatTime(this.note.updateTime))
          .fontSize(Constants.FONT_SM)
          .fontColor(Constants.COLOR_TEXT_HINT)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(Constants.SPACE_LG)
    .backgroundColor(Constants.COLOR_CARD)
    .borderRadius(Constants.RADIUS_MD)
    .onClick(() => {
      if (this.onCardClick) {
        this.onCardClick();
      }
    })
    .gesture(
      LongPressGesture({ repeat: false, duration: 500 })
        .onAction(() => {
          this.showContextMenu();
        })
    )
  }

  @Builder
  HighlightSpans(text: string) {
    if (!this.highlight || !text) {
      Span(text)
    } else {
      ForEach(this.splitByHighlight(text), (part: HighlightPart) => {
        Span(part.text)
          .fontColor(part.isMatch ? '#FF6F00' : undefined)
          .fontWeight(part.isMatch ? FontWeight.Bold : undefined)
          .textBackgroundStyle(part.isMatch ? {
            color: '#FFF3E0',
            radius: 2
          } : undefined)
      }, (_part: HighlightPart, index: number) => `${index}`)
    }
  }

  private splitByHighlight(text: string): HighlightPart[] {
    const result: HighlightPart[] = [];
    const lowerText = text.toLowerCase();
    const lowerKw = this.highlight.toLowerCase();
    let pos = 0;

    while (pos < text.length) {
      const idx = lowerText.indexOf(lowerKw, pos);
      if (idx === -1) {
        result.push({ text: text.substring(pos), isMatch: false });
        break;
      }
      if (idx > pos) {
        result.push({ text: text.substring(pos, idx), isMatch: false });
      }
      result.push({ text: text.substring(idx, idx + lowerKw.length), isMatch: true });
      pos = idx + lowerKw.length;
    }
    return result;
  }

  private showContextMenu(): void {
    // Use ActionSheet for context menu
    promptAction.showActionMenu({
      title: this.note.title,
      buttons: [
        {
          text: this.note.isPinned ? '取消置顶' : '置顶',
          color: Constants.COLOR_PRIMARY
        },
        {
          text: '删除',
          color: Constants.COLOR_ERROR
        }
      ]
    }).then((data) => {
      if (data.index === 0) {
        // Toggle pin
        if (this.onTogglePin) {
          this.onTogglePin();
        }
      } else if (data.index === 1) {
        // Delete
        this.confirmDelete();
      }
    }).catch((_err: Error) => {
      // User cancelled
    });
  }

  private confirmDelete(): void {
    promptAction.showDialog({
      title: '确认删除',
      message: '删除后不可恢复，确定删除这条笔记吗？',
      buttons: [
        { text: '取消', color: Constants.COLOR_TEXT_SECONDARY },
        { text: '删除', color: Constants.COLOR_ERROR }
      ]
    }).then((data) => {
      if (data.index === 1 && this.onDelete) {
        this.onDelete();
      }
    }).catch((_err: Error) => {
      // User cancelled
    });
  }

  private formatTime(timestamp: number): string {
    if (timestamp === 0) {
      return '';
    }
    const now = Date.now();
    const diff = now - timestamp;
    const minutes = Math.floor(diff / 60000);
    const hours = Math.floor(diff / 3600000);
    const days = Math.floor(diff / 86400000);

    if (minutes < 1) {
      return '刚刚';
    }
    if (minutes < 60) {
      return `${minutes}分钟前`;
    }
    if (hours < 24) {
      return `${hours}小时前`;
    }
    if (days < 7) {
      return `${days}天前`;
    }
    const date = new Date(timestamp);
    return `${date.getMonth() + 1}/${date.getDate()}`;
  }
}

interface HighlightPart {
  text: string;
  isMatch: boolean;
}
