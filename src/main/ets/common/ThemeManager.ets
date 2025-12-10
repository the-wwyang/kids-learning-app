// 主题管理器 - 统一管理应用主题
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

/**
 * 主题配置类
 */
export class ThemeConfig {
  id: string = '';
  name: string = '';
  primaryColor: string = '';
  secondaryColor: string = '';
  emoji: string = '';
  description: string = '';

  constructor(
    id: string,
    name: string,
    primaryColor: string,
    secondaryColor: string,
    emoji: string,
    description: string
  ) {
    this.id = id;
    this.name = name;
    this.primaryColor = primaryColor;
    this.secondaryColor = secondaryColor;
    this.emoji = emoji;
    this.description = description;
  }
}

/**
 * 主题管理器
 */
export class ThemeManager {
  private static instance: ThemeManager | null = null;
  private dataPreferences: preferences.Preferences | null = null;
  private static readonly STORE_NAME: string = 'theme_store';
  private static readonly THEME_KEY: string = 'current_theme';

  // 当前主题
  private currentThemeConfig: ThemeConfig | null = null;

  // 预定义主题列表
  private static readonly THEMES: ThemeConfig[] = [
    new ThemeConfig(
      'default',
      '活力橙',
      '#FF6B35',
      '#FFE5B4',
      '🍊',
      '充满活力的橙色主题'
    ),
    new ThemeConfig(
      'blue',
      '海洋蓝',
      '#4A90E2',
      '#E3F2FD',
      '🌊',
      '清新自然的蓝色主题'
    ),
    new ThemeConfig(
      'pink',
      '甜心粉',
      '#F06292',
      '#FCE4EC',
      '🌸',
      '温柔可爱的粉色主题'
    ),
    new ThemeConfig(
      'green',
      '森林绿',
      '#66BB6A',
      '#E8F5E9',
      '🌲',
      '清新护眼的绿色主题'
    ),
    new ThemeConfig(
      'purple',
      '梦幻紫',
      '#AB47BC',
      '#F3E5F5',
      '💜',
      '神秘梦幻的紫色主题'
    )
  ];

  private constructor() {
    // 默认主题
    this.currentThemeConfig = ThemeManager.THEMES[0];
  }

  /**
   * 获取单例
   */
  public static getInstance(): ThemeManager {
    if (ThemeManager.instance === null) {
      ThemeManager.instance = new ThemeManager();
    }
    return ThemeManager.instance;
  }

  /**
   * 初始化
   */
  public async init(context: common.UIAbilityContext): Promise<void> {
    try {
      this.dataPreferences = await preferences.getPreferences(context, ThemeManager.STORE_NAME);
      console.info('ThemeManager: 初始化成功');

      // 加载保存的主题
      await this.loadTheme();
    } catch (err) {
      console.error('ThemeManager: 初始化失败', JSON.stringify(err));
    }
  }

  /**
   * 加载保存的主题
   */
  private async loadTheme(): Promise<void> {
    if (this.dataPreferences === null) {
      return;
    }

    try {
      const themeId = await this.dataPreferences.get(ThemeManager.THEME_KEY, 'default') as string;
      const theme = this.getThemeById(themeId);
      if (theme) {
        this.currentThemeConfig = theme;
        console.info('ThemeManager: 已加载主题', themeId);
      }
    } catch (err) {
      console.error('ThemeManager: 加载主题失败', JSON.stringify(err));
    }
  }

  /**
   * 保存主题
   */
  private async saveTheme(themeId: string): Promise<boolean> {
    if (this.dataPreferences === null) {
      return false;
    }

    try {
      await this.dataPreferences.put(ThemeManager.THEME_KEY, themeId);
      await this.dataPreferences.flush();
      console.info('ThemeManager: 主题已保存', themeId);
      return true;
    } catch (err) {
      console.error('ThemeManager: 保存主题失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 获取所有主题
   */
  public getAllThemes(): ThemeConfig[] {
    return ThemeManager.THEMES;
  }

  /**
   * 根据ID获取主题
   */
  public getThemeById(themeId: string): ThemeConfig | null {
    for (let i = 0; i < ThemeManager.THEMES.length; i++) {
      if (ThemeManager.THEMES[i].id === themeId) {
        return ThemeManager.THEMES[i];
      }
    }
    return null;
  }

  /**
   * 获取当前主题
   */
  public getCurrentTheme(): ThemeConfig {
    if (this.currentThemeConfig === null) {
      return ThemeManager.THEMES[0];
    }
    return this.currentThemeConfig;
  }

  /**
   * 切换主题
   */
  public async setTheme(themeId: string): Promise<boolean> {
    const theme = this.getThemeById(themeId);
    if (theme === null) {
      return false;
    }

    this.currentThemeConfig = theme;
    const saved = await this.saveTheme(themeId);

    if (saved) {
      console.info('ThemeManager: 切换主题成功', themeId);
    }

    return saved;
  }

  /**
   * 获取主色
   */
  public getPrimaryColor(): string {
    return this.getCurrentTheme().primaryColor;
  }

  /**
   * 获取辅色
   */
  public getSecondaryColor(): string {
    return this.getCurrentTheme().secondaryColor;
  }

  /**
   * 判断是否为当前主题
   */
  public isCurrentTheme(themeId: string): boolean {
    return this.getCurrentTheme().id === themeId;
  }
}

// 导出单例
export const themeManager: ThemeManager = ThemeManager.getInstance();
