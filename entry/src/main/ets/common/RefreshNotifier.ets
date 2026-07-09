/**
 * Simple event bus for cross-page data refresh notifications.
 * Solves the problem of notifying tab pages when data changes
 * in other pages (e.g., after saving a note in the editor).
 */
export class RefreshNotifier {
  private static listeners: Map<string, Array<() => void>> = new Map();

  /**
   * Register a listener for a specific event.
   */
  static on(event: string, callback: () => void): void {
    if (!this.listeners.has(event)) {
      this.listeners.set(event, []);
    }
    const list = this.listeners.get(event);
    if (list) {
      list.push(callback);
    }
  }

  /**
   * Notify all listeners for an event.
   */
  static notify(event: string): void {
    const list = this.listeners.get(event);
    if (list) {
      list.forEach(cb => cb());
    }
  }

  /**
   * Remove a specific listener.
   */
  static off(event: string, callback: () => void): void {
    const list = this.listeners.get(event);
    if (list) {
      const idx = list.indexOf(callback);
      if (idx >= 0) {
        list.splice(idx, 1);
      }
    }
  }
}
