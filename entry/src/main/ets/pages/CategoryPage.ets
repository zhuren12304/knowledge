import { promptAction } from '@kit.ArkUI';
import { Constants } from '../common/Constants';
import { CategoryModel, TagModel } from '../model/CategoryModel';
import { CategoryStore } from '../database/CategoryStore';
import { TagStore } from '../database/TagStore';
import { InputDialog } from '../components/InputDialog';

/**
 * Category & Tag management page with full CRUD.
 */
@Component
export struct CategoryPage {
  @Prop @Watch('onRefresh') refreshCounter: number = 0;
  @State categories: CategoryModel[] = [];
  @State tags: TagModel[] = [];
  private categoryStore: CategoryStore = new CategoryStore();
  private tagStore: TagStore = new TagStore();
  private catDialogController: CustomDialogController = new CustomDialogController({
    builder: InputDialog({ title: '', placeholder: '', confirm: undefined }),
    autoCancel: true
  });
  private tagDialogController: CustomDialogController = new CustomDialogController({
    builder: InputDialog({ title: '', placeholder: '', confirm: undefined }),
    autoCancel: true
  });

  onRefresh(): void {
    this.loadData();
  }

  aboutToAppear(): void {
    this.loadData();
  }

  build() {
    Scroll() {
      Column() {
        // ── Category Header ──
        Row() {
          Text('分类管理')
            .fontSize(Constants.FONT_XXL)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constants.COLOR_TEXT_PRIMARY)

          Blank()

          Text('＋ 新增')
            .fontSize(Constants.FONT_MD)
            .fontColor(Constants.COLOR_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .onClick(() => {
              this.showAddCategoryDialog();
            })
        }
        .width('100%')
        .padding({
          left: Constants.SPACE_LG,
          right: Constants.SPACE_LG,
          top: Constants.SPACE_LG,
          bottom: Constants.SPACE_MD
        })

        // ── Category Grid ──
        Grid() {
          ForEach(this.categories, (category: CategoryModel) => {
            GridItem() {
              this.CategoryGridItem(category)
            }
          }, (category: CategoryModel) => category.id)
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(Constants.SPACE_MD)
        .rowsGap(Constants.SPACE_MD)
        .width('100%')
        .padding({
          left: Constants.SPACE_LG,
          right: Constants.SPACE_LG,
          bottom: Constants.SPACE_LG
        })

        Divider()
          .color(Constants.COLOR_DIVIDER)
          .margin({ left: Constants.SPACE_LG, right: Constants.SPACE_LG })
          .height(1)

        // ── Tag Header ──
        Row() {
          Text('标签管理')
            .fontSize(Constants.FONT_XXL)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constants.COLOR_TEXT_PRIMARY)

          Blank()

          Text('＋ 新增')
            .fontSize(Constants.FONT_MD)
            .fontColor(Constants.COLOR_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .onClick(() => {
              this.showAddTagDialog();
            })
        }
        .width('100%')
        .padding({
          left: Constants.SPACE_LG,
          right: Constants.SPACE_LG,
          top: Constants.SPACE_XL,
          bottom: Constants.SPACE_MD
        })

        // ── Tag Cloud ──
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.tags, (tag: TagModel) => {
            this.TagChip(tag)
          }, (tag: TagModel) => tag.id)
        }
        .width('100%')
        .padding({
          left: Constants.SPACE_LG,
          right: Constants.SPACE_LG,
          bottom: Constants.SPACE_XXL
        })

        Blank(Constants.SPACE_XXL)
      }
      .width('100%')
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.COLOR_BACKGROUND)
    .onAppear(() => {
      this.loadData();
    })
  }

  @Builder
  CategoryGridItem(category: CategoryModel) {
    Column() {
      Text(category.icon)
        .fontSize(28)
        .margin({ bottom: Constants.SPACE_SM })

      Text(category.name)
        .fontSize(Constants.FONT_MD)
        .fontWeight(FontWeight.Medium)
        .fontColor(Constants.COLOR_TEXT_PRIMARY)
        .margin({ bottom: 2 })

      Text(`${category.noteCount}条笔记`)
        .fontSize(Constants.FONT_XS)
        .fontColor(Constants.COLOR_TEXT_SECONDARY)
    }
    .width('100%')
    .padding({
      top: Constants.SPACE_XL,
      bottom: Constants.SPACE_XL
    })
    .backgroundColor(Constants.COLOR_SURFACE)
    .borderRadius(Constants.RADIUS_LG)
    .shadow({
      radius: 4,
      color: '#0D000000',
      offsetX: 0,
      offsetY: 1
    })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .gesture(
      LongPressGesture({ repeat: false, duration: 500 })
        .onAction(() => {
          this.showCategoryMenu(category);
        })
    )
  }

  @Builder
  TagChip(tag: TagModel) {
    Row() {
      Text(`# ${tag.name}`)
        .fontSize(Constants.FONT_SM)
        .fontColor(Constants.COLOR_SURFACE)
        .fontWeight(FontWeight.Medium)

      if (tag.noteCount > 0) {
        Text(` (${tag.noteCount})`)
          .fontSize(Constants.FONT_XS)
          .fontColor(Constants.COLOR_SURFACE)
      }
    }
    .padding({
      left: Constants.SPACE_LG,
      right: Constants.SPACE_LG,
      top: Constants.SPACE_SM,
      bottom: Constants.SPACE_SM
    })
    .backgroundColor(tag.color || Constants.COLOR_PRIMARY)
    .borderRadius(Constants.RADIUS_FULL)
    .margin({
      right: Constants.SPACE_SM,
      bottom: Constants.SPACE_SM
    })
    .gesture(
      LongPressGesture({ repeat: false, duration: 500 })
        .onAction(() => {
          this.showTagMenu(tag);
        })
    )
  }

  // ── Category CRUD ──

  private showAddCategoryDialog(): void {
    this.catDialogController = new CustomDialogController({
      builder: InputDialog({
        title: '新增分类',
        placeholder: '输入分类名称',
        initialValue: '',
        confirm: (value: string) => {
          const id = `cat_${Date.now()}`;
          const category = new CategoryModel(id, value, '#1E88E5', '📌', 0);
          this.categoryStore.insert(category).then(() => {
            promptAction.showToast({ message: '分类已创建', duration: 2000 });
            this.loadData();
          });
        }
      }),
      autoCancel: true
    });
    this.catDialogController.open();
  }

  private showCategoryMenu(category: CategoryModel): void {
    if (category.id === 'cat_all') {
      return;
    }

    promptAction.showActionMenu({
      title: category.name,
      buttons: [
        { text: '编辑名称', color: Constants.COLOR_PRIMARY },
        { text: '删除', color: Constants.COLOR_ERROR }
      ]
    }).then((data) => {
      if (data.index === 0) {
        this.showEditCategoryDialog(category);
      } else if (data.index === 1) {
        this.confirmDeleteCategory(category);
      }
    }).catch((_err: Error) => {});
  }

  private showEditCategoryDialog(category: CategoryModel): void {
    this.catDialogController = new CustomDialogController({
      builder: InputDialog({
        title: '编辑分类',
        placeholder: '输入新名称',
        initialValue: category.name,
        confirm: (value: string) => {
          category.name = value;
          this.categoryStore.update(category).then(() => {
            promptAction.showToast({ message: '已更新', duration: 2000 });
            this.loadData();
          });
        }
      }),
      autoCancel: true
    });
    this.catDialogController.open();
  }

  private confirmDeleteCategory(category: CategoryModel): void {
    promptAction.showDialog({
      title: '确认删除',
      message: `删除分类"${category.name}"后，其下的笔记不会删除但会变为未分类。`,
      buttons: [
        { text: '取消', color: Constants.COLOR_TEXT_SECONDARY },
        { text: '删除', color: Constants.COLOR_ERROR }
      ]
    }).then((data) => {
      if (data.index === 1) {
        this.categoryStore.delete(category.id).then(() => {
          promptAction.showToast({ message: '已删除', duration: 2000 });
          this.loadData();
        });
      }
    }).catch((_err: Error) => {});
  }

  // ── Tag CRUD ──

  private showAddTagDialog(): void {
    this.tagDialogController = new CustomDialogController({
      builder: InputDialog({
        title: '新增标签',
        placeholder: '输入标签名称',
        initialValue: '',
        confirm: (value: string) => {
          const id = `tag_${Date.now()}`;
          const tag = new TagModel(id, value, '#757575', 0);
          this.tagStore.insert(tag).then(() => {
            promptAction.showToast({ message: '标签已创建', duration: 2000 });
            this.loadData();
          });
        }
      }),
      autoCancel: true
    });
    this.tagDialogController.open();
  }

  private showTagMenu(tag: TagModel): void {
    promptAction.showActionMenu({
      title: tag.name,
      buttons: [
        { text: '编辑名称', color: Constants.COLOR_PRIMARY },
        { text: '删除', color: Constants.COLOR_ERROR }
      ]
    }).then((data) => {
      if (data.index === 0) {
        this.showEditTagDialog(tag);
      } else if (data.index === 1) {
        this.confirmDeleteTag(tag);
      }
    }).catch((_err: Error) => {});
  }

  private showEditTagDialog(tag: TagModel): void {
    this.tagDialogController = new CustomDialogController({
      builder: InputDialog({
        title: '编辑标签',
        placeholder: '输入新名称',
        initialValue: tag.name,
        confirm: (value: string) => {
          tag.name = value;
          this.tagStore.update(tag).then(() => {
            promptAction.showToast({ message: '已更新', duration: 2000 });
            this.loadData();
          });
        }
      }),
      autoCancel: true
    });
    this.tagDialogController.open();
  }

  private confirmDeleteTag(tag: TagModel): void {
    promptAction.showDialog({
      title: '确认删除',
      message: `确定删除标签"${tag.name}"吗？`,
      buttons: [
        { text: '取消', color: Constants.COLOR_TEXT_SECONDARY },
        { text: '删除', color: Constants.COLOR_ERROR }
      ]
    }).then((data) => {
      if (data.index === 1) {
        this.tagStore.delete(tag.id).then(() => {
          promptAction.showToast({ message: '已删除', duration: 2000 });
          this.loadData();
        });
      }
    }).catch((_err: Error) => {});
  }

  private loadData(): void {
    this.categoryStore.getAll().then((cats: CategoryModel[]) => {
      this.categories = cats;
    });
    this.tagStore.getAll().then((t: TagModel[]) => {
      this.tags = t;
    });
  }
}
