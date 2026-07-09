import { promptAction } from '@kit.ArkUI';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { Constants } from '../common/Constants';
import { NavigationService } from '../common/NavigationService';
import { SpeechService } from '../common/SpeechService';
import { RichToolbar } from '../components/RichToolbar';
import { TagPickerDialog } from '../components/TagPickerDialog';
import { NoteModel } from '../model/NoteModel';
import { CategoryModel, TagModel } from '../model/CategoryModel';
import { NoteStore } from '../database/NoteStore';
import { CategoryStore } from '../database/CategoryStore';
import { TagStore } from '../database/TagStore';

@Component
export struct NoteEditorPage {
  @Prop noteId: string = '';
  @State noteTitle: string = '';
  @State isNewNote: boolean = true;
  @State selectedCategoryId: string = '';
  @State selectedTags: string[] = [];
  @State categories: CategoryModel[] = [];
  @State allTags: TagModel[] = [];
  @State currentStyle: string = '';
  private currentNoteId: string = '';
  private insertedImages: string[] = []; // Track inserted image URIs
  private noteStore: NoteStore = new NoteStore();
  private categoryStore: CategoryStore = new CategoryStore();
  private tagStore: TagStore = new TagStore();
  private editorController: RichEditorController = new RichEditorController();
  private tagDialogController: CustomDialogController | null = null;
  private catDialogController: CustomDialogController | null = null;

  aboutToAppear(): void {
    this.categoryStore.getAll().then((cats: CategoryModel[]) => {
      this.categories = cats;
    });
    this.tagStore.getAll().then((tags: TagModel[]) => {
      this.allTags = tags;
    });
    if (this.noteId) {
      this.currentNoteId = this.noteId;
      this.isNewNote = false;
      this.noteStore.getById(this.noteId).then((note: NoteModel | null) => {
        if (note) {
          this.noteTitle = note.title;
          this.selectedCategoryId = note.categoryId;
          this.selectedTags = [...note.tags];
          this.loadNoteContent(note.content);
        }
      });
    }
  }

  build() {
    Column() {
      Row() {
        Text('←').fontSize(22).fontColor(Constants.COLOR_TEXT_PRIMARY)
          .padding(Constants.SPACE_MD).onClick(() => NavigationService.back())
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

      Row() {
        Text('🏷️').fontSize(16).margin({ right: Constants.SPACE_SM })
        Text(this.getTagsText()).fontSize(Constants.FONT_MD)
          .fontColor(this.selectedTags.length > 0 ? Constants.COLOR_PRIMARY : Constants.COLOR_TEXT_HINT).layoutWeight(1)
        Text('›').fontSize(18).fontColor(Constants.COLOR_TEXT_HINT)
      }
      .width('100%').padding({ left: Constants.SPACE_LG, right: Constants.SPACE_LG, top: Constants.SPACE_SM, bottom: Constants.SPACE_MD })
      .onClick(() => this.showTagPicker())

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
        onBulletListClick: () => this.insertBullet(),
        onQuoteClick: () => this.insertQuote(),
        onCodeBlockClick: () => this.toggleCodeBlock(),
        onImageClick: () => this.insertImage(),
        onVoiceClick: () => this.startVoiceInput(),
        onReadAloudClick: () => this.readAloud()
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

  // ── Bullet List ──

  private insertBullet(): void {
    // Insert "• " at current paragraph start, with indent margin
    const text = '\n• ';
    this.editorController.addTextSpan(text, {});
    const style = this.editorController.getSelection();
    const startIdx = style.selection[0];
    const endIdx = startIdx + text.length;
    this.editorController.updateParagraphStyle({
      start: startIdx > 0 ? startIdx : 0,
      end: endIdx > 0 ? endIdx : 2,
      style: { leadingMargin: 16 }
    });
  }

  // ── Quote ──

  private insertQuote(): void {
    // Insert "▎ " prefix with gray color and indent
    const text = '\n▎ ';
    this.editorController.addTextSpan(text, {
      style: { fontColor: '#9E9E9E' }
    });
    this.editorController.setTypingStyle({ fontColor: '#9E9E9E' });
    this.updateStyleState();
  }

  // ── Code Block ──

  private toggleCodeBlock(): void {
    const style = this.editorController.getTypingStyle();
    const isCode = style.fontFamily === 'monospace';
    const newFamily: string = isCode ? 'HarmonyOS Sans' : 'monospace';
    this.editorController.updateSpanStyle({
      textStyle: { fontFamily: newFamily }
    });
    this.editorController.setTypingStyle({ fontFamily: newFamily });
    this.updateStyleState();
  }

  // ── Image ──

  private insertImage(): void {
    // Open photo picker and insert selected image
    const photoPicker = new photoAccessHelper.PhotoViewPicker();
    photoPicker.select({
      MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
      maxSelectNumber: 1
    }).then((result: photoAccessHelper.PhotoSelectResult) => {
      const uris: string[] = result.photoUris;
      if (uris.length > 0) {
        this.editorController.addImageSpan(uris[0], {});
        this.insertedImages.push(uris[0]);
      }
    }).catch((_err: Error) => {
      // User cancelled picker
    });
  }

  // ── Voice Input ──

  private startVoiceInput(): void {
    promptAction.showToast({ message: '开始说话...', duration: 1000 });
    SpeechService.startListening(
      getContext(this),
      (text: string) => {
        // Insert recognized text at cursor
        this.editorController.addTextSpan(text, {});
        promptAction.showToast({ message: '识别完成', duration: 1000 });
      },
      (msg: string) => {
        promptAction.showToast({ message: msg, duration: 2000 });
      }
    );
  }

  // ── Read Aloud ──

  private readAloud(): void {
    const text = this.editorController.toStyledString({ start: 0, end: -1 }).getString();
    if (!text.trim()) {
      promptAction.showToast({ message: '没有可朗读的内容', duration: 1000 });
      return;
    }
    promptAction.showToast({ message: '开始朗读...', duration: 1000 });
    SpeechService.speak(text).catch((_e: Error) => {
      promptAction.showToast({ message: '朗读失败，需要真机或HMS Core', duration: 2000 });
    });
  }

  private loadNoteContent(contentStr: string): void {
    if (contentStr.startsWith('{')) {
      const raw: Record<string, Object> = JSON.parse(contentStr) as Record<string, Object>;
      const text: string = (raw['text'] as string) || '';
      const imgs: string[] = (raw['images'] as string[]) || [];
      if (text) { this.editorController.addTextSpan(text, {}); }
      for (let i = 0; i < imgs.length; i++) {
        this.editorController.addImageSpan(imgs[i], {});
        this.insertedImages.push(imgs[i]);
      }
      return;
    }
    // Fallback: plain text for old notes
    if (contentStr) { this.editorController.addTextSpan(contentStr, {}); }
  }

  private buildContent(): string {
    const text = this.editorController.toStyledString({ start: 0, end: -1 }).getString();
    const data: Record<string, Object> = {
      'text': text,
      'images': this.insertedImages
    };
    return JSON.stringify(data);
  }

  private saveNote(): void {
    const now = Date.now();
    const contentStr = this.buildContent();

    if (this.isNewNote) {
      this.currentNoteId = `note_${now}`;
      const note = new NoteModel(this.currentNoteId,
        this.noteTitle || '未命名笔记', contentStr, this.selectedCategoryId, this.selectedTags);
      note.createTime = now; note.updateTime = now;
      note.summary = this.editorController.toStyledString({ start: 0, end: -1 }).getString();
      note.summary = note.summary.length > 80 ? note.summary.substring(0, 80) + '...' : note.summary;
      note.wordCount = note.summary.length;

      this.noteStore.insert(note).then(() => {
        this.isNewNote = false;
        this.noteStore.getTotalCount().then((count: number) => {
          console.info(`[NoteEditor] Save OK. Total: ${count}`);
        });
        promptAction.showToast({ message: '保存成功', duration: 2000 });
        NavigationService.back();
      }).catch((err: Error) => {
        console.error(`[NoteEditor] Save FAILED: ${err.message}`);
        promptAction.showToast({ message: '保存失败', duration: 2000 });
      });
    } else {
      this.noteStore.getById(this.currentNoteId).then((existing: NoteModel | null) => {
        if (existing) {
          existing.title = this.noteTitle || '未命名笔记';
          existing.content = contentStr;
          const plainText = this.editorController.toStyledString({ start: 0, end: -1 }).getString();
          existing.summary = plainText.length > 80 ? plainText.substring(0, 80) + '...' : plainText;
          existing.categoryId = this.selectedCategoryId;
          existing.tags = this.selectedTags;
          existing.updateTime = now;
          existing.wordCount = contentStr.length;

          this.noteStore.update(existing).then(() => {
            promptAction.showToast({ message: '保存成功', duration: 2000 });
            NavigationService.back();
          });
        }
      }).catch((err: Error) => {
        promptAction.showToast({ message: '保存失败', duration: 2000 });
      });
    }
  }

  private getTagsText(): string {
    return this.selectedTags.length > 0 ? this.selectedTags.join(', ') : '选择标签（可选）';
  }

  private showTagPicker(): void {
    this.tagDialogController = new CustomDialogController({
      builder: TagPickerDialog({
        tags: this.allTags,
        selected: this.selectedTags,
        onConfirm: (result: string[]) => {
          this.selectedTags = result;
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Bottom
    });
    this.tagDialogController.open();
  }

  private getCategoryName(): string {
    if (!this.selectedCategoryId) { return '选择分类（可选）'; }
    const cat = this.categories.find((c: CategoryModel) => c.id === this.selectedCategoryId);
    return cat ? `${cat.icon} ${cat.name}` : '选择分类（可选）';
  }

  private showCategoryPicker(): void {
    this.catDialogController = new CustomDialogController({
      builder: TagPickerDialog({
        tags: this.categories,
        selected: this.selectedCategoryId ? [this.getCategoryNameById(this.selectedCategoryId)] : [],
        multiSelect: false,
        onConfirm: (result: string[]) => {
          if (result.length > 0) {
            const cat = this.categories.find(c => c.name === result[0]);
            if (cat) { this.selectedCategoryId = cat.id; }
          } else {
            this.selectedCategoryId = '';
          }
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Bottom
    });
    this.catDialogController.open();
  }

  private getCategoryNameById(id: string): string {
    const cat = this.categories.find(c => c.id === id);
    return cat ? cat.name : '';
  }

  private showMoreMenu(): void {
    const btn: promptAction.Button = this.isNewNote
      ? { text: '放弃编辑', color: Constants.COLOR_ERROR }
      : { text: '删除笔记', color: Constants.COLOR_ERROR };
    promptAction.showActionMenu({ title: '更多操作', buttons: [btn] })
      .then((data) => {
        if (data.index === 0) {
          if (this.isNewNote) { NavigationService.back(); } else { this.confirmDelete(); }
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
          NavigationService.back();
        });
      }
    }).catch((_err: Error) => {});
  }
}
