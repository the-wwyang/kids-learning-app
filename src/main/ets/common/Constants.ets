/**
 * 应用常量配置
 * 统一管理所有魔法数字和配置常量
 */

/**
 * 积分奖励配置
 */
export class ScoreConfig {
  // 点击学习卡片奖励（已废弃，不应该点击就给分）
  // static readonly LESSON_CLICK_REWARD = 2;

  // 游戏开始奖励（已废弃，不应该开始就给分）
  // static readonly GAME_START_REWARD = 5;

  // 数学题答对奖励
  static readonly MATH_CORRECT_EASY = 10;
  static readonly MATH_CORRECT_MEDIUM = 15;
  static readonly MATH_CORRECT_HARD = 20;

  // 完成学习模块奖励
  static readonly PINYIN_SECTION_COMPLETE = 5;  // 完成一组拼音（声母或韵母）
  static readonly PINYIN_NEXT_REWARD = 5;       // 学习下一个拼音

  // 每X题保存一次进度
  static readonly MATH_SAVE_INTERVAL = 5;       // 数学每5题保存一次
}

/**
 * 用户等级配置
 */
export class LevelConfig {
  static readonly EXP_PER_LEVEL = 500;          // 每级需要500经验
  static readonly STARS_TO_EXP_RATIO = 10;      // 1颗星星=10经验
}

/**
 * 学习模块配置
 */
export class LearningModules {
  static readonly PINYIN = '拼音';
  static readonly MATH = '数学';
  static readonly ENGLISH = '英语';
  static readonly LITERACY = '识字';
  static readonly POETRY = '古诗';
  static readonly DRAWING = '绘画';
}

/**
 * 数学难度配置接口
 */
export interface MathDifficultyConfig {
  maxNum: number;
  operators: string[];
}

/**
 * 数学难度等级配置接口
 */
export interface MathDifficultyLevels {
  EASY: MathDifficultyConfig;
  MEDIUM: MathDifficultyConfig;
  HARD: MathDifficultyConfig;
}

/**
 * 游戏配置
 */
export class GameConfig {
  // 数学游戏难度配置
  static readonly MATH_DIFFICULTY: MathDifficultyLevels = {
    EASY: { maxNum: 10, operators: ['+', '-'] },
    MEDIUM: { maxNum: 50, operators: ['+', '-', '×'] },
    HARD: { maxNum: 100, operators: ['+', '-', '×', '÷'] }
  };
}

/**
 * 颜色配置接口
 */
export interface ColorConfig {
  PRIMARY: string;
  SUCCESS: string;
  DANGER: string;
  WARNING: string;
  INFO: string;
}

/**
 * UI配置
 */
export class UIConfig {
  // Toast提示持续时间
  static readonly TOAST_SHORT: number = 1000;
  static readonly TOAST_NORMAL: number = 1500;
  static readonly TOAST_LONG: number = 2000;
  static readonly TOAST_EXTRA_LONG: number = 3000;

  // 颜色主题
  static readonly COLORS: ColorConfig = {
    PRIMARY: '#FF6B35',
    SUCCESS: '#4CAF50',
    DANGER: '#F44336',
    WARNING: '#FF9800',
    INFO: '#2196F3'
  };
}

/**
 * 存储key配置
 */
export class StorageKeys {
  static readonly USER_STORE = 'user_store';
  static readonly APP_STORAGE = 'app_storage';
  static readonly CURRENT_PROFILE = 'current_profile';
  static readonly PROFILES_LIST = 'profiles_list';
}
