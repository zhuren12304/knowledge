import { router, promptAction } from '@kit.ArkUI';
import { Constants } from '../common/Constants';
import { RichToolbar } from '../components/RichToolbar';
import { NoteModel } from '../model/NoteModel';
import { CategoryModel } from '../model/CategoryModel';
import { NoteStore } from '../database/NoteStore';
import { CategoryStore } from '../database/CategoryStore';

@Entry
@Component
struct NoteEditorPage {
  @State noteTitle: string = '';
  @State isNewNote: boolean = true;
  @State selectedCategoryId: string = '';
  @State categories: CategoryModel[] = [];
  @State currentStyle: string = '';
  private currentNoteId: string = '';
  private noteStore: NoteStore = new NoteStore();
  private categoryStore: CategoryStore = new CategoryStore();
  private editorController: RichEditorController = new RichEditorController();

  aboutToAppear(): void {
    this.categoryStore.getAll().then((cats: CategoryModel[]) => {
      this.categories = cats;
    });
    const params = router.getParams() as Record<string, Object>;
    if (params && params['noteId']) {
      const noteId = params['noteId'] as string;
      this.currentNoteId = noteId;
      this.isNewNote = false;
      this.noteStore.getById(noteId).then((note: NoteModel | null) => {
        if (note) {
          this.noteTitle = note.title;
          this.selectedCategoryId = note.categoryId;
          this.editorController.addTextSpan(note.content, {});
        }
      });
    }
  }

  build() {
    Column() {
      Row() {
        Text('←').fontSize(22).fontColor(Constants.COLOR_TEXT_PRIMARY)
          .padding(Constants.SPACE_MD).onClick(() => router.back())
        Blank()
        Text('保存').fontSize(Constants.FONT_LG).fontColor(Constants.COLOR_PRIMARY)
          .fontWeight(FontWeight.Medium).padding(Constants.SPACE_MD)
          .onClick(() => this.saveNote())
        Text('⋮').fontSize(22).fontColor(Constants.COLOR_TEXT_PRIMARY)
          .padding({ left: Constants.SPACE_MD, right: Constants.SPACE_LG, top: Constants.SPACE_MD, bottom: Constants.SPACE_MD })
          .onClick(() => this.showMoreMenu())
      }
      .width('100%').justifyContent(FlexAlign.SpaceBetween).alignItems(VerticalAlign.Center)
      .backgroundColor(Constants.COLOR_SURFACE)
      .border({ width: { bottom: 1 }, color: Constants.COLOR_DIVIDER })

      TextInput({ placeholder: '请输入笔记标题...', text: this.noteTitle })
        .placeholderColor(Constants.COLOR_TEXT_HINT).fontSize(Constants.FONT_XXL)
        .fontWeight(FontWeight.Bold).fontColor(Constants.COLOR_TEXT_PRIMARY)
        .backgroundColor(Color.Transparent).border({ width: 0 }).width('100%')
        .padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG, top: Constants.SPACE_LG, bottom: Constants.SPACE_MD })
        .onChange((value: string) => { this.noteTitle = value; })

      Row() {
        Text('📂').fontSize(16).margin({ right: Constants.SPACE_SM })
        Text(this.getCategoryName()).fontSize(Constants.FONT_MD)
          .fontColor(this.selectedCategoryId ? Constants.COLOR_PRIMARY : Constants.COLOR_TEXT_HINT).layoutWeight(1)
        Text('›').fontSize(18).fontColor(Constants.COLOR_TEXT_HINT)
      }
      .width('100%').padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG, top: Constants.SPACE_SM, bottom: Constants.SPACE_MD })
      .onClick(() => this.showCategoryPicker())

      Divider().color(Constants.COLOR_DIVIDER).margin({ left: Constants.SPACE_LG, right: Constants.SPACE_LG })

      RichEditor({ controller: this.editorController })
        .width('100%').layoutWeight(1).padding(Constants.SPACE_LG)
        .backgroundColor(Color.Transparent).border({ width: 0 })
        .placeholder('开始记录你的知识...', {
          font: { size: Constants.FONT_LG },
          fontColor: Constants.COLOR_TEXT_HINT
        })
        .defaultFocus(true)
        .onReady(() => { /* ready */ })
        .onSelectionChange(() => this.updateStyleState())

      if (this.currentStyle) {
        Row() {
          Text(this.currentStyle).fontSize(Constants.FONT_XS)
            .fontColor(Constants.COLOR_TEXT_HINT)
            .padding({ left: Constants.SPACE_LG, bottom: Constants.SPACE_XS })
        }.width('100%').justifyContent(FlexAlign.Start)
      }

      RichToolbar({
        onBoldClick: () => this.toggleBold(),
        onItalicClick: () => this.toggleItalic(),
        onUnderlineClick: () => this.toggleUnderline(),
        onBulletListClick: () => { /* TODO */ },
        onQuoteClick: () => { /* TODO */ },
        onCodeBlockClick: () => { /* TODO */ },
        onImageClick: () => { /* TODO */ },
        onVoiceClick: () => { /* TODO */ }
      })
    }
    .width('100%').height('100%').backgroundColor(Constants.COLOR_SURFACE)
  }

  private toggleBold(): void {
    const sel = this.editorController.getSelection();
    const style = this.editorController.getTypingStyle();
    const isBold = style.fontWeight === FontWeight.Bold;
    const newWeight: number = isBold ? FontWeight.Normal : FontWeight.Bold;

    // updateSpanStyle applies to current selection (or cursor word) automatically
    this.editorController.updateSpanStyle({ textStyle: { fontWeight: newWeight } });
    this.editorController.setTypingStyle({ fontWeight: newWeight });
    this.updateStyleState();
  }

  private toggleItalic(): void {
    const style = this.editorController.getTypingStyle();
    const isItalic = style.fontStyle === FontStyle.Italic;
    const newStyle: FontStyle = isItalic ? FontStyle.Normal : FontStyle.Italic;

    this.editorController.updateSpanStyle({ textStyle: { fontStyle: newStyle } });
    this.editorController.setTypingStyle({ fontStyle: newStyle });
    this.updateStyleState();
  }

  private toggleUnderline(): void {
    const style = this.editorController.getTypingStyle();
    const decoValue = style.decoration;
    const hasUnderline = decoValue !== undefined && decoValue.type === TextDecorationType.Underline;
    const decoObj: DecorationStyleInterface = {
      type: hasUnderline ? TextDecorationType.None : TextDecorationType.Underline,
      color: Constants.COLOR_TEXT_PRIMARY
    };

    this.editorController.updateSpanStyle({ textStyle: { decoration: decoObj } });
    this.editorController.setTypingStyle({ decoration: decoObj });
    this.updateStyleState();
  }

  private updateStyleState(): void {
    const style = this.editorController.getTypingStyle();
    const parts: string[] = [];
    if (style.fontWeight === FontWeight.Bold) { parts.push('B'); }
    if (style.fontStyle === FontStyle.Italic) { parts.push('I'); }
    if (style.decoration && style.decoration.type === TextDecorationType.Underline) { parts.push('U'); }
    this.currentStyle = parts.join(' ');
  }

  private saveNote(): void {
    const now = Date.now();
    const contentStr = this.editorController.toStyledString({ start: 0, end: -1 }).getString();

    if (this.isNewNote) {
      this.currentNoteId = `note_${now}`;
      const note = new NoteModel(this.currentNoteId,
        this.noteTitle || '未命名笔记', contentStr, this.selectedCategoryId, []);
      note.createTime = now; note.updateTime = now;
      note.summary = contentStr.length > 80 ? contentStr.substring(0, 80) + '...' : contentStr;
      note.wordCount = contentStr.length;

      this.noteStore.insert(note).then(() => {
        this.isNewNote = false;
        this.noteStore.getTotalCount().then((count: number) => {
          console.info(`[NoteEditor] Save OK. Total: ${count}`);
        });
        promptAction.showToast({ message: '保存成功', duration: 2000 });
        router.back();
      }).catch((err: Error) => {
        console.error(`[NoteEditor] Save FAILED: ${err.message}`);
        promptAction.showToast({ message: '保存失败', duration: 2000 });
      });
    } else {
      this.noteStore.getById(this.currentNoteId).then((existing: NoteModel | null) => {
        if (existing) {
          existing.title = this.noteTitle || '未命名笔记';
          existing.content = contentStr;
          existing.summary = contentStr.length > 80 ? contentStr.substring(0, 80) + '...' : contentStr;
          existing.categoryId = this.selectedCategoryId;
          existing.updateTime = now;
          existing.wordCount = contentStr.length;

          this.noteStore.update(existing).then(() => {
            promptAction.showToast({ message: '保存成功', duration: 2000 });
            router.back();
          });
        }
      }).catch((err: Error) => {
        promptAction.showToast({ message: '保存失败', duration: 2000 });
      });
    }
  }

  private getCategoryName(): string {
    if (!this.selectedCategoryId) { return '选择分类（可选）'; }
    const cat = this.categories.find((c: CategoryModel) => c.id === this.selectedCategoryId);
    return cat ? `${cat.icon} ${cat.name}` : '选择分类（可选）';
  }

  private showCategoryPicker(): void {
    const maxShow = Math.min(this.categories.length, 5);
    const btnList: promptAction.Button[] = [];
    for (let i = 0; i < maxShow; i++) {
      const cat = this.categories[i];
      btnList.push({
        text: `${cat.icon} ${cat.name}${cat.id === this.selectedCategoryId ? ' ✓' : ''}`,
        color: cat.id === this.selectedCategoryId ? Constants.COLOR_PRIMARY : Constants.COLOR_TEXT_PRIMARY
      });
    }
    if (btnList.length === 0) { return; }
    const b0 = btnList[0];
    const b1 = btnList.length > 1 ? btnList[1] : undefined;
    const b2 = btnList.length > 2 ? btnList[2] : undefined;
    const b3 = btnList.length > 3 ? btnList[3] : undefined;
    const b4 = btnList.length > 4 ? btnList[4] : undefined;
    promptAction.showActionMenu({
      title: '选择分类',
      buttons: [b0, b1, b2, b3, b4]
    }).then((data) => {
      if (data.index < this.categories.length) { this.selectedCategoryId = this.categories[data.index].id; }
    }).catch((_err: Error) => {});
  }

  private showMoreMenu(): void {
    const btn: promptAction.Button = this.isNewNote
      ? { text: '放弃编辑', color: Constants.COLOR_ERROR }
      : { text: '删除笔记', color: Constants.COLOR_ERROR };
    promptAction.showActionMenu({ title: '更多操作', buttons: [btn] })
      .then((data) => {
        if (data.index === 0) {
          if (this.isNewNote) { router.back(); } else { this.confirmDelete(); }
        }
      }).catch((_err: Error) => {});
  }

  private confirmDelete(): void {
    promptAction.showDialog({
      title: '确认删除', message: '删除后不可恢复，确定删除这条笔记吗？',
      buttons: [{ text: '取消', color: Constants.COLOR_TEXT_SECONDARY }, { text: '删除', color: Constants.COLOR_ERROR }]
    }).then((data) => {
      if (data.index === 1) {
        this.noteStore.delete(this.currentNoteId).then(() => {
          promptAction.showToast({ message: '已删除', duration: 2000 });
          router.back();
        });
      }
    }).catch((_err: Error) => {});
  }
}
