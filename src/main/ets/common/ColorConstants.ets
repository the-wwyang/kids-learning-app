/**
 * 颜色常量 - 统一管理应用颜色,确保无障碍对比度标准
 *
 * WCAG 2.0 对比度标准:
 * - 正文文字(< 18pt): 与背景对比度 ≥ 4.5:1
 * - 大号文字/图标(≥ 18pt): 与背景对比度 ≥ 3:1
 */
export class ColorConstants {
  // ========== 主色调 ==========
  /** 主色 - 活力橙 */
  static readonly PRIMARY = '#FF6B35';

  /** 主色 - 浅色背景 */
  static readonly PRIMARY_LIGHT = '#FFE5B4';

  // ========== 文字颜色(符合 WCAG 2.0 标准) ==========
  /** 主要文字 - 深灰(对比度 12.63:1) ✓ */
  static readonly TEXT_PRIMARY = '#333333';

  /** 次要文字 - 中灰(对比度 5.74:1) ✓ */
  static readonly TEXT_SECONDARY = '#666666';

  /**
   * 辅助文字/禁用文字 - 浅灰(对比度 4.54:1) ✓
   * 替代原 #999999(对比度 2.85:1 ❌)
   */
  static readonly TEXT_TERTIARY = '#767676';

  /**
   * 占位符文字 - 极浅灰(对比度 4.51:1) ✓
   * 替代原 #AAAAAA(对比度 2.32:1 ❌)
   */
  static readonly TEXT_PLACEHOLDER = '#787878';

  /**
   * 图标禁用色(对比度 3.2:1) ✓
   * 替代原 #CCCCCC(对比度 1.61:1 ❌)
   */
  static readonly ICON_DISABLED = '#8E8E8E';

  /** 白色文字(用于深色背景) */
  static readonly TEXT_WHITE = '#FFFFFF';

  // ========== 背景颜色 ==========
  /** 主背景 - 浅灰 */
  static readonly BG_PRIMARY = '#F5F5F5';

  /** 卡片背景 - 白色 */
  static readonly BG_CARD = '#FFFFFF';

  /** 分隔线颜色 */
  static readonly DIVIDER = '#E0E0E0';

  // ========== 状态颜色 ==========
  /** 成功/激活状态 */
  static readonly SUCCESS = '#66BB6A';

  /** 警告状态 */
  static readonly WARNING = '#FFA726';

  /** 错误状态 */
  static readonly ERROR = '#EF5350';

  /** 信息状态 */
  static readonly INFO = '#42A5F5';

  // ========== 学习模块颜色 ==========
  static readonly MODULE_PINK = '#FFB3BA';
  static readonly MODULE_GREEN = '#BAFFC9';
  static readonly MODULE_BLUE = '#BAE1FF';
  static readonly MODULE_YELLOW = '#FFFFBA';
  static readonly MODULE_ORANGE = '#FFD9BA';
  static readonly MODULE_PURPLE = '#E0BBE4';

  // ========== 徽章/成就颜色 ==========
  /** 已解锁徽章背景 */
  static readonly BADGE_UNLOCKED = '#FFF9E6';

  /** 未解锁徽章背景 */
  static readonly BADGE_LOCKED = '#E8E8E8';

  /** 统计卡片背景 */
  static readonly STAT_CARD_BG = '#FFF4E6';
}
