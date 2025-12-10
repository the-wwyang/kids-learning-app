/**
 * 错题本服务
 * 负责错题的记录、管理和复习功能
 */
import { MathQuestion, QuestionType, Difficulty } from './QuestionGenerator';

/**
 * 错题记录接口
 */
export interface WrongQuestionRecord {
  /** 记录ID */
  id: string;
  /** 题目信息 */
  question: MathQuestion;
  /** 用户答案 */
  userAnswer: string;
  /** 正确答案 */
  correctAnswer: number | string;
  /** 错误次数 */
  errorCount: number;
  /** 第一次错误时间 */
  firstErrorTime: string;
  /** 最后错误时间 */
  lastErrorTime: string;
  /** 是否已掌握 */
  isMastered: boolean;
  /** 复习次数 */
  reviewCount: number;
  /** 最后复习时间 */
  lastReviewTime?: string;
}

/**
 * 错题筛选条件接口
 */
export interface WrongQuestionFilter {
  /** 题型 */
  type?: QuestionType;
  /** 难度 */
  difficulty?: Difficulty;
  /** 是否只显示未掌握 */
  onlyUnmastered?: boolean;
  /** 最大返回数量 */
  limit?: number;
}

/**
 * 错题统计接口
 */
export interface WrongQuestionStats {
  /** 总错题数 */
  totalCount: number;
  /** 未掌握数量 */
  unmasteredCount: number;
  /** 已掌握数量 */
  masteredCount: number;
  /** 按题型分类统计 */
  byType: Map<QuestionType, number>;
  /** 按难度分类统计 */
  byDifficulty: Map<Difficulty, number>;
  /** 最常错的题型 */
  mostWrongType: QuestionType | null;
}

/**
 * 错题本服务类
 */
export class WrongQuestionService {
  /**
   * 生成错题记录ID
   * @param question 题目信息
   * @returns 唯一ID
   */
  static generateRecordId(question: MathQuestion): string {
    // 使用题目内容生成唯一ID
    const content = `${question.type}_${question.question}_${question.answer}`;
    return content.replace(/\s+/g, '_');
  }

  /**
   * 创建错题记录
   * @param question 题目信息
   * @param userAnswer 用户答案
   * @returns 错题记录
   */
  static createWrongQuestionRecord(
    question: MathQuestion,
    userAnswer: string
  ): WrongQuestionRecord {
    const now = new Date().toISOString();
    return {
      id: WrongQuestionService.generateRecordId(question),
      question,
      userAnswer,
      correctAnswer: question.answer,
      errorCount: 1,
      firstErrorTime: now,
      lastErrorTime: now,
      isMastered: false,
      reviewCount: 0
    };
  }

  /**
   * 更新错题记录（再次答错）
   * @param record 现有记录
   * @param userAnswer 新的错误答案
   * @returns 更新后的记录
   */
  static updateWrongQuestionRecord(
    record: WrongQuestionRecord,
    userAnswer: string
  ): WrongQuestionRecord {
    return {
      id: record.id,
      question: record.question,
      userAnswer: userAnswer,
      correctAnswer: record.correctAnswer,
      errorCount: record.errorCount + 1,
      firstErrorTime: record.firstErrorTime,
      lastErrorTime: new Date().toISOString(),
      isMastered: false, // 又答错了，标记为未掌握
      reviewCount: record.reviewCount,
      lastReviewTime: record.lastReviewTime
    };
  }

  /**
   * 标记错题为已掌握
   * @param record 错题记录
   * @returns 更新后的记录
   */
  static markAsMastered(record: WrongQuestionRecord): WrongQuestionRecord {
    return {
      id: record.id,
      question: record.question,
      userAnswer: record.userAnswer,
      correctAnswer: record.correctAnswer,
      errorCount: record.errorCount,
      firstErrorTime: record.firstErrorTime,
      lastErrorTime: record.lastErrorTime,
      isMastered: true,
      reviewCount: record.reviewCount,
      lastReviewTime: new Date().toISOString()
    };
  }

  /**
   * 记录复习
   * @param record 错题记录
   * @param isCorrect 本次复习是否答对
   * @returns 更新后的记录
   */
  static recordReview(
    record: WrongQuestionRecord,
    isCorrect: boolean
  ): WrongQuestionRecord {
    const currentTime = new Date().toISOString();

    // 根据答题情况确定各字段值
    let isMastered = record.isMastered;
    let errorCount = record.errorCount;
    let lastErrorTime = record.lastErrorTime;

    // 如果连续复习正确3次，标记为已掌握
    if (isCorrect && record.reviewCount >= 2) {
      isMastered = true;
    } else if (!isCorrect) {
      isMastered = false;
      errorCount = record.errorCount + 1;
      lastErrorTime = currentTime;
    }

    return {
      id: record.id,
      question: record.question,
      userAnswer: record.userAnswer,
      correctAnswer: record.correctAnswer,
      errorCount: errorCount,
      firstErrorTime: record.firstErrorTime,
      lastErrorTime: lastErrorTime,
      isMastered: isMastered,
      reviewCount: record.reviewCount + 1,
      lastReviewTime: currentTime
    };
  }

  /**
   * 筛选错题
   * @param records 所有错题记录
   * @param filter 筛选条件
   * @returns 符合条件的错题列表
   */
  static filterWrongQuestions(
    records: WrongQuestionRecord[],
    filter?: WrongQuestionFilter
  ): WrongQuestionRecord[] {
    let filtered = [...records];

    // 按题型筛选
    if (filter?.type) {
      filtered = filtered.filter(r => r.question.type === filter.type);
    }

    // 按难度筛选（需要从题目中获取难度信息）
    // 注意：当前MathQuestion接口中没有difficulty字段，这里预留扩展
    // if (filter?.difficulty) {
    //   filtered = filtered.filter(r => r.question.difficulty === filter.difficulty);
    // }

    // 只显示未掌握
    if (filter?.onlyUnmastered) {
      filtered = filtered.filter(r => !r.isMastered);
    }

    // 按错误次数降序排序
    filtered.sort((a, b) => b.errorCount - a.errorCount);

    // 限制返回数量
    if (filter?.limit && filter.limit > 0) {
      filtered = filtered.slice(0, filter.limit);
    }

    return filtered;
  }

  /**
   * 获取需要复习的错题
   * @param records 所有错题记录
   * @param count 返回数量
   * @returns 需要复习的错题列表
   */
  static getQuestionsForReview(
    records: WrongQuestionRecord[],
    count: number = 10
  ): WrongQuestionRecord[] {
    // 优先选择：
    // 1. 未掌握的
    // 2. 错误次数多的
    // 3. 最近没有复习过的

    const unmastered = records.filter(r => !r.isMastered);

    // 按优先级排序
    unmastered.sort((a, b) => {
      // 首先按错误次数降序
      if (b.errorCount !== a.errorCount) {
        return b.errorCount - a.errorCount;
      }

      // 然后按最后复习时间升序（时间早的优先）
      const timeA = a.lastReviewTime || a.lastErrorTime;
      const timeB = b.lastReviewTime || b.lastErrorTime;
      return timeA.localeCompare(timeB);
    });

    return unmastered.slice(0, count);
  }

  /**
   * 统计错题数据
   * @param records 所有错题记录
   * @returns 统计信息
   */
  static calculateStats(records: WrongQuestionRecord[]): WrongQuestionStats {
    const totalCount = records.length;
    const unmasteredCount = records.filter(r => !r.isMastered).length;
    const masteredCount = totalCount - unmasteredCount;

    // 按题型统计
    const byType = new Map<QuestionType, number>();
    for (const record of records) {
      const type = record.question.type;
      byType.set(type, (byType.get(type) || 0) + 1);
    }

    // 按难度统计（预留）
    const byDifficulty = new Map<Difficulty, number>();

    // 找出最常错的题型
    let mostWrongType: QuestionType | null = null;
    let maxCount = 0;
    const entries = Array.from(byType.entries());
    for (let i = 0; i < entries.length; i++) {
      const entry = entries[i];
      const type = entry[0];
      const count = entry[1];
      if (count > maxCount) {
        maxCount = count;
        mostWrongType = type;
      }
    }

    return {
      totalCount,
      unmasteredCount,
      masteredCount,
      byType,
      byDifficulty,
      mostWrongType
    };
  }

  /**
   * 获取错题分析报告
   * @param records 错题记录列表
   * @returns 分析报告文本
   */
  static getAnalysisReport(records: WrongQuestionRecord[]): string[] {
    const stats = WrongQuestionService.calculateStats(records);
    const report: string[] = [];

    if (stats.totalCount === 0) {
      report.push('🎉 太棒了！目前没有错题记录');
      return report;
    }

    // 总体情况
    report.push(`📊 共有 ${stats.totalCount} 道错题`);
    report.push(`✅ 已掌握 ${stats.masteredCount} 道`);
    report.push(`📝 待掌握 ${stats.unmasteredCount} 道`);

    // 题型分析
    if (stats.byType.size > 0) {
      report.push('');
      report.push('📚 错题题型分布：');
      const typeNames: Record<QuestionType, string> = {
        [QuestionType.CALCULATION]: '计算题',
        [QuestionType.COMPARISON]: '比较题',
        [QuestionType.FILL_BLANK]: '填空题',
        [QuestionType.COUNT]: '数数题'
      };

      const typeEntries = Array.from(stats.byType.entries());
      for (let i = 0; i < typeEntries.length; i++) {
        const entry = typeEntries[i];
        const type = entry[0];
        const count = entry[1];
        const percentage = Math.round((count / stats.totalCount) * 100);
        report.push(`  ${typeNames[type]}: ${count}道 (${percentage}%)`);
      }
    }

    // 学习建议
    if (stats.mostWrongType) {
      report.push('');
      const typeNames: Record<QuestionType, string> = {
        [QuestionType.CALCULATION]: '计算题',
        [QuestionType.COMPARISON]: '比较题',
        [QuestionType.FILL_BLANK]: '填空题',
        [QuestionType.COUNT]: '数数题'
      };
      report.push(`💡 建议重点练习：${typeNames[stats.mostWrongType]}`);
    }

    if (stats.unmasteredCount > 10) {
      report.push('💡 错题较多，建议每天复习5-10道');
    }

    return report;
  }

  /**
   * 清理已掌握的旧错题
   * @param records 错题记录列表
   * @param daysAgo 多少天前掌握的错题可以清理
   * @returns 清理后的错题列表
   */
  static cleanupMasteredQuestions(
    records: WrongQuestionRecord[],
    daysAgo: number = 30
  ): WrongQuestionRecord[] {
    const cutoffDate = new Date();
    cutoffDate.setDate(cutoffDate.getDate() - daysAgo);
    const cutoffTime = cutoffDate.toISOString();

    return records.filter(record => {
      // 保留未掌握的
      if (!record.isMastered) return true;

      // 保留最近掌握的
      if (record.lastReviewTime && record.lastReviewTime > cutoffTime) {
        return true;
      }

      // 清理旧的已掌握题目
      return false;
    });
  }

  /**
   * 检查是否为相似错题（题目结构相同但数字不同）
   * @param q1 题目1
   * @param q2 题目2
   * @returns 是否相似
   */
  static areSimilarQuestions(q1: MathQuestion, q2: MathQuestion): boolean {
    // 题型必须相同
    if (q1.type !== q2.type) return false;

    // 对于计算题，检查运算符是否相同
    if (q1.type === QuestionType.CALCULATION) {
      return q1.operator === q2.operator;
    }

    // 其他题型认为同类型就是相似的
    return true;
  }

  /**
   * 获取相似错题
   * @param records 所有错题记录
   * @param targetQuestion 目标题目
   * @returns 相似的错题列表
   */
  static getSimilarWrongQuestions(
    records: WrongQuestionRecord[],
    targetQuestion: MathQuestion
  ): WrongQuestionRecord[] {
    return records.filter(record =>
      WrongQuestionService.areSimilarQuestions(record.question, targetQuestion)
    );
  }

  /**
   * 生成错题复习计划
   * @param records 错题记录列表
   * @param dailyGoal 每日复习目标数量
   * @returns 复习计划（按天分配）
   */
  static generateReviewPlan(
    records: WrongQuestionRecord[],
    dailyGoal: number = 5
  ): Map<string, WrongQuestionRecord[]> {
    const plan = new Map<string, WrongQuestionRecord[]>();
    const unmastered = records.filter(r => !r.isMastered);

    // 按错误次数和时间排序
    unmastered.sort((a, b) => {
      if (b.errorCount !== a.errorCount) {
        return b.errorCount - a.errorCount;
      }
      const timeA = a.lastReviewTime || a.lastErrorTime;
      const timeB = b.lastReviewTime || b.lastErrorTime;
      return timeA.localeCompare(timeB);
    });

    // 分配到各天
    const today = new Date();
    let dayIndex = 0;
    for (let i = 0; i < unmastered.length; i += dailyGoal) {
      const date = new Date(today);
      date.setDate(date.getDate() + dayIndex);
      const dateStr = date.toISOString().split('T')[0];

      const dailyQuestions = unmastered.slice(i, i + dailyGoal);
      plan.set(dateStr, dailyQuestions);
      dayIndex++;
    }

    return plan;
  }
}
