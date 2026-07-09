import { relationalStore } from '@kit.ArkData';
import { DatabaseConstants } from './DatabaseConstants';
import { DatabaseHelper } from './DatabaseHelper';
import { CategoryModel } from '../model/CategoryModel';

/**
 * CategoryStore — CRUD operations for the categories table.
 */
export class CategoryStore {
  private getStore(): relationalStore.RdbStore {
    return DatabaseHelper.getInstance().getStore();
  }

  async insert(category: CategoryModel): Promise<void> {
    const store = this.getStore();
    const vb: relationalStore.ValuesBucket = {
      'id': category.id,
      'name': category.name,
      'color': category.color,
      'icon': category.icon,
      'note_count': category.noteCount,
      'create_time': category.createTime
    };
    await store.insert(DatabaseConstants.TABLE_CATEGORIES, vb);
  }

  async update(category: CategoryModel): Promise<void> {
    const store = this.getStore();
    const vb: relationalStore.ValuesBucket = {
      'name': category.name,
      'color': category.color,
      'icon': category.icon,
      'note_count': category.noteCount
    };

    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_CATEGORIES);
    predicates.equalTo(DatabaseConstants.COL_CAT_ID, category.id);
    await store.update(vb, predicates);
  }

  async delete(categoryId: string): Promise<void> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_CATEGORIES);
    predicates.equalTo(DatabaseConstants.COL_CAT_ID, categoryId);
    await store.delete(predicates);
  }

  async getAll(): Promise<CategoryModel[]> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_CATEGORIES);
    predicates.orderByAsc(DatabaseConstants.COL_CAT_CREATE_TIME);

    const resultSet = await store.query(predicates);
    const categories: CategoryModel[] = [];
    while (resultSet.goToNextRow()) {
      categories.push(this.rowToCategory(resultSet));
    }
    resultSet.close();
    return categories;
  }

  async getById(categoryId: string): Promise<CategoryModel | null> {
    const store = this.getStore();
    let predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_CATEGORIES);
    predicates.equalTo(DatabaseConstants.COL_CAT_ID, categoryId);

    const resultSet = await store.query(predicates);
    let category: CategoryModel | null = null;
    if (resultSet.goToFirstRow()) {
      category = this.rowToCategory(resultSet);
    }
    resultSet.close();
    return category;
  }

  private rowToCategory(resultSet: relationalStore.ResultSet): CategoryModel {
    return new CategoryModel(
      resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_CAT_ID)),
      resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_CAT_NAME)),
      resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_CAT_COLOR)),
      resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_CAT_ICON)),
      resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_CAT_NOTE_COUNT)) as number
    );
  }
}
