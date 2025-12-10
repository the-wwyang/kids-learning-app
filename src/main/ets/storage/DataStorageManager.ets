/**
 * 数据存储管理器
 * 基于 HarmonyOS Preferences API 的通用数据持久化封装
 */
import preferences from '@ohos.data.preferences';

/**
 * 存储管理器类
 */
export class DataStorageManager {
  private static instance: DataStorageManager | null = null;
  private preferencesMap: Map<string, preferences.Preferences> = new Map();
  private context: Context | null = null;

  /**
   * 私有构造函数
   */
  private constructor() {}

  /**
   * 获取单例实例
   */
  static getInstance(): DataStorageManager {
    if (!DataStorageManager.instance) {
      DataStorageManager.instance = new DataStorageManager();
    }
    return DataStorageManager.instance;
  }

  /**
   * 初始化存储管理器
   * @param context 应用上下文
   */
  async initialize(context: Context): Promise<void> {
    this.context = context;
    console.log('[DataStorageManager] Initialized with context');
  }

  /**
   * 获取或创建Preferences实例
   * @param name 存储文件名
   * @returns Preferences实例
   */
  private async getPreferences(name: string): Promise<preferences.Preferences> {
    if (this.preferencesMap.has(name)) {
      return this.preferencesMap.get(name)!;
    }

    if (!this.context) {
      throw new Error('DataStorageManager not initialized. Call initialize() first.');
    }

    const prefs = await preferences.getPreferences(this.context, name);
    this.preferencesMap.set(name, prefs);
    return prefs;
  }

  /**
   * 保存字符串数据
   * @param storeName 存储文件名
   * @param key 键名
   * @param value 值
   */
  async saveString(storeName: string, key: string, value: string): Promise<void> {
    try {
      const prefs = await this.getPreferences(storeName);
      await prefs.put(key, value);
      await prefs.flush();
      console.log(`[DataStorageManager] Saved string: ${storeName}/${key}`);
    } catch (error) {
      console.error(`[DataStorageManager] Failed to save string: ${error}`);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 读取字符串数据
   * @param storeName 存储文件名
   * @param key 键名
   * @param defaultValue 默认值
   * @returns 读取的值或默认值
   */
  async getString(storeName: string, key: string, defaultValue: string = ''): Promise<string> {
    try {
      const prefs = await this.getPreferences(storeName);
      const value = await prefs.get(key, defaultValue);
      return value as string;
    } catch (error) {
      console.error(`[DataStorageManager] Failed to get string: ${error}`);
      return defaultValue;
    }
  }

  /**
   * 保存数字数据
   * @param storeName 存储文件名
   * @param key 键名
   * @param value 值
   */
  async saveNumber(storeName: string, key: string, value: number): Promise<void> {
    try {
      const prefs = await this.getPreferences(storeName);
      await prefs.put(key, value);
      await prefs.flush();
      console.log(`[DataStorageManager] Saved number: ${storeName}/${key}`);
    } catch (error) {
      console.error(`[DataStorageManager] Failed to save number: ${error}`);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 读取数字数据
   * @param storeName 存储文件名
   * @param key 键名
   * @param defaultValue 默认值
   * @returns 读取的值或默认值
   */
  async getNumber(storeName: string, key: string, defaultValue: number = 0): Promise<number> {
    try {
      const prefs = await this.getPreferences(storeName);
      const value = await prefs.get(key, defaultValue);
      return value as number;
    } catch (error) {
      console.error(`[DataStorageManager] Failed to get number: ${error}`);
      return defaultValue;
    }
  }

  /**
   * 保存布尔数据
   * @param storeName 存储文件名
   * @param key 键名
   * @param value 值
   */
  async saveBoolean(storeName: string, key: string, value: boolean): Promise<void> {
    try {
      const prefs = await this.getPreferences(storeName);
      await prefs.put(key, value);
      await prefs.flush();
      console.log(`[DataStorageManager] Saved boolean: ${storeName}/${key}`);
    } catch (error) {
      console.error(`[DataStorageManager] Failed to save boolean: ${error}`);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 读取布尔数据
   * @param storeName 存储文件名
   * @param key 键名
   * @param defaultValue 默认值
   * @returns 读取的值或默认值
   */
  async getBoolean(storeName: string, key: string, defaultValue: boolean = false): Promise<boolean> {
    try {
      const prefs = await this.getPreferences(storeName);
      const value = await prefs.get(key, defaultValue);
      return value as boolean;
    } catch (error) {
      console.error(`[DataStorageManager] Failed to get boolean: ${error}`);
      return defaultValue;
    }
  }

  /**
   * 保存对象数据（序列化为JSON）
   * @param storeName 存储文件名
   * @param key 键名
   * @param value 对象
   */
  async saveObject<T>(storeName: string, key: string, value: T): Promise<void> {
    try {
      const jsonString = JSON.stringify(value);
      await this.saveString(storeName, key, jsonString);
      console.log(`[DataStorageManager] Saved object: ${storeName}/${key}`);
    } catch (error) {
      console.error(`[DataStorageManager] Failed to save object: ${error}`);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 读取对象数据（从JSON反序列化）
   * @param storeName 存储文件名
   * @param key 键名
   * @param defaultValue 默认值
   * @returns 读取的对象或默认值
   */
  async getObject<T>(storeName: string, key: string, defaultValue: T): Promise<T> {
    try {
      const jsonString = await this.getString(storeName, key, '');
      if (jsonString === '') {
        return defaultValue;
      }
      return JSON.parse(jsonString) as T;
    } catch (error) {
      console.error(`[DataStorageManager] Failed to get object: ${error}`);
      return defaultValue;
    }
  }

  /**
   * 删除数据
   * @param storeName 存储文件名
   * @param key 键名
   */
  async remove(storeName: string, key: string): Promise<void> {
    try {
      const prefs = await this.getPreferences(storeName);
      await prefs.delete(key);
      await prefs.flush();
      console.log(`[DataStorageManager] Removed: ${storeName}/${key}`);
    } catch (error) {
      console.error(`[DataStorageManager] Failed to remove: ${error}`);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 清空指定存储文件的所有数据
   * @param storeName 存储文件名
   */
  async clear(storeName: string): Promise<void> {
    try {
      const prefs = await this.getPreferences(storeName);
      await prefs.clear();
      await prefs.flush();
      console.log(`[DataStorageManager] Cleared: ${storeName}`);
    } catch (error) {
      console.error(`[DataStorageManager] Failed to clear: ${error}`);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 检查键是否存在
   * @param storeName 存储文件名
   * @param key 键名
   * @returns 是否存在
   */
  async has(storeName: string, key: string): Promise<boolean> {
    try {
      const prefs = await this.getPreferences(storeName);
      return await prefs.has(key);
    } catch (error) {
      console.error(`[DataStorageManager] Failed to check has: ${error}`);
      return false;
    }
  }

  /**
   * 获取所有键名
   * @param storeName 存储文件名
   * @returns 键名数组
   */
  async getAllKeys(storeName: string): Promise<string[]> {
    try {
      const prefs = await this.getPreferences(storeName);
      // HarmonyOS Preferences 没有直接获取所有key的方法
      // 这里返回空数组，实际使用时需要应用层维护键列表
      console.warn('[DataStorageManager] getAllKeys not fully supported');
      return [];
    } catch (error) {
      console.error(`[DataStorageManager] Failed to get all keys: ${error}`);
      return [];
    }
  }
}

/**
 * 导出单例实例
 */
export const dataStorage = DataStorageManager.getInstance();
