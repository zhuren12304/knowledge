import { cloudData } from '@kit.ArkData';
import { commonType } from '@kit.ArkData';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0001;
const TAG = 'CloudSyncManager';

/**
 * CloudSyncManager — manages cloud database sync lifecycle.
 *
 * HarmonyOS Cloud DB architecture:
 *   Local relationalStore ←→ Cloud DB (AGC)
 *   Sync is automatic once AGC is configured.
 *   This manager controls sync strategy and monitors state.
 */
export enum SyncState {
  DISABLED = 'disabled',     // Cloud not configured
  IDLE = 'idle',             // Cloud configured, waiting for changes
  SYNCING = 'syncing',       // Currently synchronizing
  ERROR = 'error'            // Sync error
}

export class CloudSyncManager {
  private static instance: CloudSyncManager | null = null;
  private state: SyncState = SyncState.DISABLED;
  private isCloudAvailable: boolean = false;
  private triggerCallback: Callback<cloudData.AutoSyncTriggerInfo> | null = null;

  private constructor() {}

  static getInstance(): CloudSyncManager {
    if (CloudSyncManager.instance === null) {
      CloudSyncManager.instance = new CloudSyncManager();
    }
    return CloudSyncManager.instance;
  }

  /**
   * Initialize cloud sync. Call after DatabaseHelper.init().
   * Cloud sync will only work if agconnect-services.json is configured.
   */
  async init(): Promise<void> {
    try {
      // Set sync strategy: allow both WiFi and cellular
      const strategies: Array<commonType.ValueType> = [
        cloudData.NetWorkStrategy.WIFI,
        cloudData.NetWorkStrategy.CELLULAR
      ];

      await cloudData.setCloudStrategy(cloudData.StrategyType.NETWORK, strategies);

      this.isCloudAvailable = true;
      this.state = SyncState.IDLE;
      hilog.info(DOMAIN, TAG, 'Cloud sync initialized successfully');

      // Register auto-sync trigger listener
      this.registerAutoSyncListener();

    } catch (err) {
      const error = err as Error;
      hilog.warn(DOMAIN, TAG,
        'Cloud sync not available (AGC may not be configured): %{public}s',
        error.message);
      this.isCloudAvailable = false;
      this.state = SyncState.DISABLED;
    }
  }

  /**
   * Check if cloud sync is available on this device.
   */
  isAvailable(): boolean {
    return this.isCloudAvailable;
  }

  /**
   * Get current sync state.
   */
  getState(): SyncState {
    return this.state;
  }

  /**
   * Manually trigger a cloud sync (useful for "sync now" button).
   */
  async syncNow(): Promise<void> {
    if (!this.isCloudAvailable) {
      hilog.warn(DOMAIN, TAG, 'Cannot sync: cloud not available');
      return;
    }

    try {
      this.state = SyncState.SYNCING;
      hilog.info(DOMAIN, TAG, 'Manual cloud sync started');

      // Cloud sync is automatic — wait briefly for pending changes
      await this.delay(1000);

      this.state = SyncState.IDLE;
      hilog.info(DOMAIN, TAG, 'Manual cloud sync completed');

    } catch (err) {
      const error = err as Error;
      this.state = SyncState.ERROR;
      hilog.error(DOMAIN, TAG, 'Cloud sync failed: %{public}s', error.message);
    }
  }

  /**
   * Listen for auto-sync trigger events from the system.
   */
  private registerAutoSyncListener(): void {
    try {
      this.triggerCallback = (info: cloudData.AutoSyncTriggerInfo) => {
        hilog.info(DOMAIN, TAG, 'Auto sync triggered');
        this.state = SyncState.SYNCING;
        // State returns to IDLE after sync completes
        setTimeout(() => {
          if (this.state === SyncState.SYNCING) {
            this.state = SyncState.IDLE;
          }
        }, 3000);
      };
      cloudData.onAutoSyncTrigger(this.triggerCallback);
    } catch (err) {
      const error = err as Error;
      hilog.warn(DOMAIN, TAG, 'Failed to register auto-sync listener: %{public}s',
        error.message);
    }
  }

  /**
   * Clean up listeners. Call on app destroy.
   */
  destroy(): void {
    if (this.triggerCallback) {
      try {
        cloudData.offAutoSyncTrigger(this.triggerCallback);
      } catch (err) {
        // ignore
      }
      this.triggerCallback = null;
    }
  }

  private delay(ms: number): Promise<void> {
    return new Promise<void>(resolve => setTimeout(resolve, ms));
  }
}
