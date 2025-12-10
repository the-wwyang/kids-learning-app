/**
 * 数学页面文本常量
 * 统一管理所有文本，便于维护和国际化
 */
export class MathPageStrings {
  // ========== 导航栏 ==========
  /** 页面标题 */
  static readonly TITLE = '数学练习';
  /** 返回按钮 */
  static readonly BACK = '‹';

  // ========== 难度等级 ==========
  /** 简单难度 */
  static readonly DIFFICULTY_EASY = '简单';
  /** 中等难度 */
  static readonly DIFFICULTY_MEDIUM = '中等';
  /** 困难难度 */
  static readonly DIFFICULTY_HARD = '困难';

  // ========== 题型名称 ==========
  /** 计算题 */
  static readonly TYPE_CALCULATION = '计算';
  /** 比较题 */
  static readonly TYPE_COMPARISON = '比大小';
  /** 填空题 */
  static readonly TYPE_FILL_BLANK = '填空';
  /** 数数题 */
  static readonly TYPE_COUNT = '数数';

  // ========== 题型中文名（用于保存进度） ==========
  /** 计算题（完整） */
  static readonly TYPE_NAME_CALCULATION = '计算题';
  /** 比较题（完整） */
  static readonly TYPE_NAME_COMPARISON = '比较题';
  /** 填空题（完整） */
  static readonly TYPE_NAME_FILL_BLANK = '填空题';
  /** 数数题（完整） */
  static readonly TYPE_NAME_COUNT = '数数题';

  // ========== 题目内容 ==========
  /** 数数题问题 */
  static readonly COUNT_QUESTION = '数一数有几个圆点？';

  // ========== 答题反馈 ==========
  /** 回答正确 */
  static readonly CORRECT = '回答正确！';
  /** 正确答案前缀 */
  static readonly CORRECT_ANSWER_PREFIX = '正确答案是 ';
  /** 用户答案前缀 */
  static readonly YOUR_ANSWER_PREFIX = '你的答案: ';
  /** 下一题按钮 */
  static readonly NEXT_QUESTION = '下一题';

  // ========== 统计信息 ==========
  /** 答题数量前缀 */
  static readonly STAT_TOTAL_PREFIX = '答题: ';
  /** 正确数量前缀 */
  static readonly STAT_CORRECT_PREFIX = '正确: ';
  /** 正确率前缀 */
  static readonly STAT_RATE_PREFIX = '正确率: ';
  /** 百分号 */
  static readonly PERCENT = '%';

  // ========== 按钮文本 ==========
  /** 清除按钮 */
  static readonly BUTTON_CLEAR = 'C';
  /** 确认按钮 */
  static readonly BUTTON_CONFIRM = '✓';
  /** 大于符号 */
  static readonly SYMBOL_GREATER = '>';
  /** 等于符号 */
  static readonly SYMBOL_EQUAL = '=';
  /** 小于符号 */
  static readonly SYMBOL_LESS = '<';
  /** 正确符号 */
  static readonly SYMBOL_CORRECT = '✓';
  /** 错误符号 */
  static readonly SYMBOL_WRONG = '✗';
  /** 星星图标 */
  static readonly ICON_STAR = '⭐';

  // ========== 消息提示 ==========
  /** 加载进度失败 */
  static readonly MSG_LOAD_ERROR = '加载进度失败，请重试';
  /** 保存进度失败 */
  static readonly MSG_SAVE_ERROR = '保存进度失败';

  /**
   * 里程碑奖励消息
   * @param count 完成题目数量
   * @returns 奖励消息
   */
  static getMilestoneReward(count: number): string {
    return `太棒了！完成${count}题奖励1颗星星${MathPageStrings.ICON_STAR}`;
  }

  /**
   * 得分消息
   * @param points 获得的分数
   * @returns 得分消息
   */
  static getScoreGained(points: number): string {
    return `太棒了！+${points}分`;
  }

  /**
   * 正确答案消息
   * @param answer 正确答案
   * @returns 完整消息
   */
  static getCorrectAnswer(answer: number | string): string {
    return `${MathPageStrings.CORRECT_ANSWER_PREFIX}${answer}`;
  }

  /**
   * 用户答案显示
   * @param answer 用户答案
   * @returns 完整消息
   */
  static getUserAnswer(answer: string): string {
    return `${MathPageStrings.YOUR_ANSWER_PREFIX}${answer}`;
  }

  /**
   * 统计显示
   */
  static getStatTotal(count: number): string {
    return `${MathPageStrings.STAT_TOTAL_PREFIX}${count}`;
  }

  static getStatCorrect(count: number): string {
    return `${MathPageStrings.STAT_CORRECT_PREFIX}${count}`;
  }

  static getStatRate(rate: number): string {
    return `${MathPageStrings.STAT_RATE_PREFIX}${rate}${MathPageStrings.PERCENT}`;
  }
}
