/**
 * 用户设置持久化服务
 * 负责用户偏好设置的保存和加载
 */
import { dataStorage } from './DataStorageManager';
import { AudioSettings } from '../utils/AudioManager';
import { Difficulty, QuestionType } from '../services/QuestionGenerator';

/**
 * 用户设置接口
 */
export interface UserSettings {
  /** 音频设置 */
  audio: AudioSettings;
  /** 默认难度 */
  defaultDifficulty: Difficulty;
  /** 默认题型 */
  defaultQuestionType: QuestionType;
  /** 是否显示答案解析 */
  showExplanation: boolean;
  /** 是否开启震动反馈 */
  vibrationEnabled: boolean;
  /** 主题模式 */
  themeMode: 'light' | 'dark' | 'auto';
  /** 字体大小 */
  fontSize: 'small' | 'medium' | 'large';
  /** 每日学习目标（题数） */
  dailyGoal: number;
  /** 是否开启学习提醒 */
  reminderEnabled: boolean;
  /** 提醒时间（HH:mm格式） */
  reminderTime: string;
  /** 是否自动保存进度 */
  autoSave: boolean;
  /** 数据统计隐私设置 */
  analyticsEnabled: boolean;
}

/**
 * 用户设置存储服务类
 */
export class UserSettingsStorageService {
  private static readonly STORE_NAME = 'user_settings';
  private static readonly KEY_SETTINGS = 'settings';
  private static readonly KEY_LAST_MODIFIED = 'last_modified';

  /**
   * 获取默认设置
   */
  private static getDefaultSettings(): UserSettings {
    return {
      audio: {
        soundEnabled: true,
        musicEnabled: false,
        soundVolume: 0.7,
        musicVolume: 0.5
      },
      defaultDifficulty: Difficulty.EASY,
      defaultQuestionType: QuestionType.CALCULATION,
      showExplanation: true,
      vibrationEnabled: true,
      themeMode: 'auto',
      fontSize: 'medium',
      dailyGoal: 20,
      reminderEnabled: false,
      reminderTime: '19:00',
      autoSave: true,
      analyticsEnabled: true
    };
  }

  /**
   * 保存用户设置
   * @param settings 用户设置对象
   */
  static async saveSettings(settings: UserSettings): Promise<void> {
    try {
      await dataStorage.saveObject(
        UserSettingsStorageService.STORE_NAME,
        UserSettingsStorageService.KEY_SETTINGS,
        settings
      );

      // 记录修改时间
      await dataStorage.saveString(
        UserSettingsStorageService.STORE_NAME,
        UserSettingsStorageService.KEY_LAST_MODIFIED,
        new Date().toISOString()
      );

      console.log('[UserSettingsStorage] Settings saved');
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to save settings:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 加载用户设置
   * @returns 用户设置对象
   */
  static async loadSettings(): Promise<UserSettings> {
    try {
      const hasData = await dataStorage.has(
        UserSettingsStorageService.STORE_NAME,
        UserSettingsStorageService.KEY_SETTINGS
      );

      if (!hasData) {
        console.log('[UserSettingsStorage] No saved settings, using defaults');
        const defaultSettings = UserSettingsStorageService.getDefaultSettings();
        // 保存默认设置
        await UserSettingsStorageService.saveSettings(defaultSettings);
        return defaultSettings;
      }

      const settings = await dataStorage.getObject<UserSettings>(
        UserSettingsStorageService.STORE_NAME,
        UserSettingsStorageService.KEY_SETTINGS,
        UserSettingsStorageService.getDefaultSettings()
      );

      console.log('[UserSettingsStorage] Settings loaded');
      return settings;
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to load settings:', error);
      return UserSettingsStorageService.getDefaultSettings();
    }
  }

  /**
   * 更新音频设置
   * @param audioSettings 音频设置
   */
  static async updateAudioSettings(audioSettings: AudioSettings): Promise<void> {
    try {
      const settings = await UserSettingsStorageService.loadSettings();
      settings.audio = audioSettings;
      await UserSettingsStorageService.saveSettings(settings);
      console.log('[UserSettingsStorage] Audio settings updated');
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to update audio settings:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 更新默认难度
   * @param difficulty 难度
   */
  static async updateDefaultDifficulty(difficulty: Difficulty): Promise<void> {
    try {
      const settings = await UserSettingsStorageService.loadSettings();
      settings.defaultDifficulty = difficulty;
      await UserSettingsStorageService.saveSettings(settings);
      console.log(`[UserSettingsStorage] Default difficulty updated: ${difficulty}`);
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to update difficulty:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 更新默认题型
   * @param questionType 题型
   */
  static async updateDefaultQuestionType(questionType: QuestionType): Promise<void> {
    try {
      const settings = await UserSettingsStorageService.loadSettings();
      settings.defaultQuestionType = questionType;
      await UserSettingsStorageService.saveSettings(settings);
      console.log(`[UserSettingsStorage] Default question type updated: ${questionType}`);
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to update question type:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 更新主题模式
   * @param mode 主题模式
   */
  static async updateThemeMode(mode: 'light' | 'dark' | 'auto'): Promise<void> {
    try {
      const settings = await UserSettingsStorageService.loadSettings();
      settings.themeMode = mode;
      await UserSettingsStorageService.saveSettings(settings);
      console.log(`[UserSettingsStorage] Theme mode updated: ${mode}`);
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to update theme mode:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 更新字体大小
   * @param size 字体大小
   */
  static async updateFontSize(size: 'small' | 'medium' | 'large'): Promise<void> {
    try {
      const settings = await UserSettingsStorageService.loadSettings();
      settings.fontSize = size;
      await UserSettingsStorageService.saveSettings(settings);
      console.log(`[UserSettingsStorage] Font size updated: ${size}`);
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to update font size:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 更新每日目标
   * @param goal 目标题数
   */
  static async updateDailyGoal(goal: number): Promise<void> {
    try {
      const settings = await UserSettingsStorageService.loadSettings();
      settings.dailyGoal = Math.max(1, Math.min(100, goal)); // 限制范围1-100
      await UserSettingsStorageService.saveSettings(settings);
      console.log(`[UserSettingsStorage] Daily goal updated: ${goal}`);
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to update daily goal:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 更新提醒设置
   * @param enabled 是否启用
   * @param time 提醒时间
   */
  static async updateReminderSettings(enabled: boolean, time?: string): Promise<void> {
    try {
      const settings = await UserSettingsStorageService.loadSettings();
      settings.reminderEnabled = enabled;
      if (time) {
        settings.reminderTime = time;
      }
      await UserSettingsStorageService.saveSettings(settings);
      console.log(`[UserSettingsStorage] Reminder settings updated: ${enabled}, ${time}`);
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to update reminder settings:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 切换设置项
   * @param key 设置键名
   */
  static async toggleSetting(key: 'showExplanation' | 'vibrationEnabled' | 'autoSave' | 'analyticsEnabled'): Promise<boolean> {
    try {
      const settings = await UserSettingsStorageService.loadSettings();

      // 使用switch语句避免索引访问
      let newValue: boolean = false;
      switch (key) {
        case 'showExplanation':
          settings.showExplanation = !settings.showExplanation;
          newValue = settings.showExplanation;
          break;
        case 'vibrationEnabled':
          settings.vibrationEnabled = !settings.vibrationEnabled;
          newValue = settings.vibrationEnabled;
          break;
        case 'autoSave':
          settings.autoSave = !settings.autoSave;
          newValue = settings.autoSave;
          break;
        case 'analyticsEnabled':
          settings.analyticsEnabled = !settings.analyticsEnabled;
          newValue = settings.analyticsEnabled;
          break;
      }

      await UserSettingsStorageService.saveSettings(settings);
      console.log(`[UserSettingsStorage] Toggled ${key}: ${newValue}`);
      return newValue;
    } catch (error) {
      console.error(`[UserSettingsStorage] Failed to toggle ${key}:`, error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 重置为默认设置
   */
  static async resetToDefaults(): Promise<void> {
    try {
      const defaultSettings = UserSettingsStorageService.getDefaultSettings();
      await UserSettingsStorageService.saveSettings(defaultSettings);
      console.log('[UserSettingsStorage] Settings reset to defaults');
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to reset settings:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 导出设置为JSON字符串
   * @returns JSON字符串
   */
  static async exportSettings(): Promise<string> {
    try {
      const settings = await UserSettingsStorageService.loadSettings();
      return JSON.stringify(settings, null, 2);
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to export settings:', error);
      return '{}';
    }
  }

  /**
   * 从JSON字符串导入设置
   * @param jsonString JSON字符串
   */
  static async importSettings(jsonString: string): Promise<void> {
    try {
      const settings = JSON.parse(jsonString) as UserSettings;
      await UserSettingsStorageService.saveSettings(settings);
      console.log('[UserSettingsStorage] Settings imported');
    } catch (error) {
      console.error('[UserSettingsStorage] Failed to import settings:', error);
      throw error instanceof Error ? error : new Error(String(error));
    }
  }

  /**
   * 获取最后修改时间
   */
  static async getLastModifiedTime(): Promise<string> {
    try {
      return await dataStorage.getString(
        UserSettingsStorageService.STORE_NAME,
        UserSettingsStorageService.KEY_LAST_MODIFIED,
        ''
      );
    } catch (error) {
      return '';
    }
  }
}
