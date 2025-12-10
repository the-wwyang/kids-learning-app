/**
 * 阴影配置接口
 */
export interface ShadowConfig {
  radius: number;
  color: string;
}

/**
 * 数学页面样式常量
 * 统一管理所有样式相关的魔法数字和颜色值
 */
export class MathPageStyles {
  // ========== 字体大小 ==========
  /** 小号字体 - 用于按钮标签 */
  static readonly FONT_SIZE_SMALL = 12;
  /** 中号字体 - 用于统计信息 */
  static readonly FONT_SIZE_MEDIUM = 14;
  /** 大号字体 - 用于分数显示 */
  static readonly FONT_SIZE_LARGE = 16;
  /** 超大号字体 - 用于导航标题 */
  static readonly FONT_SIZE_XLARGE = 20;
  /** 题目字体 - 用于问题显示 */
  static readonly FONT_SIZE_QUESTION = 28;
  /** 键盘字体 - 用于数字按钮 */
  static readonly FONT_SIZE_KEYBOARD = 28;
  /** 比较符号字体 */
  static readonly FONT_SIZE_OPERATOR = 32;
  /** 结果反馈字体 */
  static readonly FONT_SIZE_RESULT = 80;
  /** 圆点字体 */
  static readonly FONT_SIZE_DOT = 24;

  // ========== 按钮尺寸 ==========
  /** 小按钮高度 - 用于难度/题型选择 */
  static readonly BUTTON_HEIGHT_SMALL = 30;
  /** 中按钮高度 - 用于提交按钮 */
  static readonly BUTTON_HEIGHT_MEDIUM = 50;
  /** 大按钮高度 - 用于键盘按钮 */
  static readonly BUTTON_HEIGHT_LARGE = 60;
  /** 键盘按钮宽度 */
  static readonly BUTTON_WIDTH_KEYBOARD = 80;
  /** 比较按钮宽度 */
  static readonly BUTTON_WIDTH_COMPARE = 80;
  /** 下一题按钮宽度 */
  static readonly BUTTON_WIDTH_NEXT = 200;

  // ========== 圆角半径 ==========
  /** 小圆角 - 用于卡片 */
  static readonly BORDER_RADIUS_SMALL = 10;
  /** 中圆角 - 用于按钮 */
  static readonly BORDER_RADIUS_MEDIUM = 15;
  /** 大圆角 - 用于题目卡片 */
  static readonly BORDER_RADIUS_LARGE = 20;
  /** 超大圆角 - 用于主要按钮 */
  static readonly BORDER_RADIUS_XLARGE = 25;

  // ========== 间距 ==========
  /** 小间距 */
  static readonly SPACING_SMALL = 5;
  /** 中间距 */
  static readonly SPACING_MEDIUM = 10;
  /** 大间距 */
  static readonly SPACING_LARGE = 15;
  /** 超大间距 */
  static readonly SPACING_XLARGE = 20;

  // ========== 颜色主题 ==========
  /** 主色调 - 蓝色 */
  static readonly COLOR_PRIMARY = '#2196F3';
  /** 成功色 - 绿色 */
  static readonly COLOR_SUCCESS = '#4CAF50';
  /** 警告色 - 橙色 */
  static readonly COLOR_WARNING = '#FF9800';
  /** 错误色 - 红色 */
  static readonly COLOR_ERROR = '#F44336';
  /** 强调色 - 橘红色 */
  static readonly COLOR_ACCENT = '#FF6B35';
  /** 紫色 - 用于比较题 */
  static readonly COLOR_PURPLE = '#9C27B0';
  /** 深橙色 - 用于填空题 */
  static readonly COLOR_DEEP_ORANGE = '#FF5722';
  /** 青色 - 用于数数题 */
  static readonly COLOR_CYAN = '#00BCD4';

  // ========== 文字颜色 ==========
  /** 主要文字颜色 */
  static readonly COLOR_TEXT_PRIMARY = '#333333';
  /** 次要文字颜色 */
  static readonly COLOR_TEXT_SECONDARY = '#666666';

  // ========== 背景颜色 ==========
  /** 页面背景色 */
  static readonly COLOR_BG_PAGE = '#F5F5F5';
  /** 白色背景 */
  static readonly COLOR_BG_WHITE = Color.White;

  // ========== 阴影 ==========
  /** 卡片阴影配置 */
  static readonly SHADOW_CARD: ShadowConfig = {
    radius: 10,
    color: '#00000010'
  };

  // ========== 边框 ==========
  /** 标准边框宽度 */
  static readonly BORDER_WIDTH_STANDARD = 1;
}
