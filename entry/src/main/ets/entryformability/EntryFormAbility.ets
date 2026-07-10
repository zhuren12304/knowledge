import { formBindingData, FormExtensionAbility, formProvider } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';
import { DatabaseHelper } from '../database/DatabaseHelper';
import { NoteStore } from '../database/NoteStore';

export default class EntryFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    this.initDb();
    const fid = want.parameters?.['ohos.extra.param.key.form_identity'] as string;
    if (fid) {
      // Set refresh every 5 minutes (300 seconds)
      formProvider.setFormNextRefreshTime(fid, 5);
    }
    const data = this.buildData();
    return formBindingData.createFormBindingData(data);
  }

  onUpdateForm(formId: string): void {
    this.initDb();
    const fd = formBindingData.createFormBindingData(this.buildData());
    // TODO: find correct form update API for API 18
  }

  private initDb(): void {
    DatabaseHelper.getInstance().initSync(this.context);
  }

  private buildData(): Record<string, string> {
    try {
      const store = new NoteStore();
      return {
        'totalNotes': `${store.getTotalCountSync()}`,
        'todayCount': `${store.getTodayCountSync()}`,
        'recentTitle': store.getRecentSync() || '暂无笔记'
      };
    } catch (_e) {
      return { 'totalNotes': '0', 'todayCount': '0', 'recentTitle': '暂无' };
    }
  }
}
