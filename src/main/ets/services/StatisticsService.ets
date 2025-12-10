/**
 * 统计分析服务
 * 负责学习数据的统计、分析和可视化支持
 */
import { QuestionType, Difficulty } from './QuestionGenerator';

/**
 * 每日学习记录接口
 */
export interface DailyRecord {
  /** 日期 (YYYY-MM-DD) */
  date: string;
  /** 答题总数 */
  totalQuestions: number;
  /** 正确数量 */
  correctCount: number;
  /** 学习时长（分钟） */
  studyDuration: number;
  /** 获得星星数 */
  starsEarned: number;
}

/**
 * 题型统计接口
 */
export interface QuestionTypeStats {
  /** 题型 */
  type: QuestionType;
  /** 题型名称 */
  name: string;
  /** 完成题数 */
  totalCount: number;
  /** 正确数量 */
  correctCount: number;
  /** 正确率 */
  accuracyRate: number;
  /** 平均用时（秒） */
  averageTime: number;
}

/**
 * 难度统计接口
 */
export interface DifficultyStats {
  /** 难度 */
  difficulty: Difficulty;
  /** 难度名称 */
  name: string;
  /** 完成题数 */
  totalCount: number;
  /** 正确数量 */
  correctCount: number;
  /** 正确率 */
  accuracyRate: number;
}

/**
 * 学习趋势数据接口
 */
export interface TrendData {
  /** 日期列表 */
  dates: string[];
  /** 答题数量趋势 */
  questionCounts: number[];
  /** 正确率趋势 */
  accuracyRates: number[];
  /** 学习时长趋势 */
  studyDurations: number[];
}

/**
 * 学习报告接口
 */
export interface LearningReport {
  /** 报告周期开始日期 */
  startDate: string;
  /** 报告周期结束日期 */
  endDate: string;
  /** 总学习天数 */
  totalDays: number;
  /** 实际学习天数 */
  activeDays: number;
  /** 总答题数 */
  totalQuestions: number;
  /** 总正确数 */
  totalCorrect: number;
  /** 平均正确率 */
  averageAccuracy: number;
  /** 总学习时长（分钟） */
  totalStudyTime: number;
  /** 平均每日学习时长（分钟） */
  averageDailyTime: number;
  /** 获得星星总数 */
  totalStars: number;
  /** 题型统计 */
  typeStats: QuestionTypeStats[];
  /** 难度统计 */
  difficultyStats: DifficultyStats[];
  /** 每日记录 */
  dailyRecords: DailyRecord[];
  /** 擅长题型 */
  strongTypes: string[];
  /** 薄弱题型 */
  weakTypes: string[];
  /** 学习建议 */
  suggestions: string[];
}

/**
 * 薄弱知识点接口
 */
export interface WeakPoint {
  /** 题型 */
  type: QuestionType;
  /** 题型名称 */
  typeName: string;
  /** 难度 */
  difficulty?: Difficulty;
  /** 正确率 */
  accuracyRate: number;
  /** 错误次数 */
  errorCount: number;
  /** 改进建议 */
  suggestion: string;
}

/**
 * 统计分析服务类
 */
export class StatisticsService {
  /**
   * 计算正确率
   * @param correctCount 正确数量
   * @param totalCount 总数量
   * @returns 正确率百分比
   */
  static calculateAccuracy(correctCount: number, totalCount: number): number {
    if (totalCount === 0) return 0;
    return Math.round((correctCount / totalCount) * 100);
  }

  /**
   * 生成每日学习记录
   * @param date 日期
   * @param totalQuestions 答题总数
   * @param correctCount 正确数量
   * @param studyDuration 学习时长
   * @param starsEarned 获得星星
   * @returns 每日记录
   */
  static createDailyRecord(
    date: string,
    totalQuestions: number,
    correctCount: number,
    studyDuration: number,
    starsEarned: number
  ): DailyRecord {
    return {
      date,
      totalQuestions,
      correctCount,
      studyDuration,
      starsEarned
    };
  }

  /**
   * 分析题型统计数据
   * @param records 答题记录（需要包含题型和答案信息）
   * @returns 题型统计列表
   */
  static analyzeQuestionTypeStats(records: Array<{
    type: QuestionType;
    isCorrect: boolean;
    duration?: number;
  }>): QuestionTypeStats[] {
    const stats = new Map<QuestionType, {
      total: number;
      correct: number;
      totalTime: number;
      count: number;
    }>();

    // 统计各题型数据
    for (const record of records) {
      if (!stats.has(record.type)) {
        stats.set(record.type, { total: 0, correct: 0, totalTime: 0, count: 0 });
      }
      const stat = stats.get(record.type)!;
      stat.total++;
      if (record.isCorrect) {
        stat.correct++;
      }
      if (record.duration) {
        stat.totalTime += record.duration;
        stat.count++;
      }
    }

    // 转换为结果数组
    const result: QuestionTypeStats[] = [];
    const typeNames: Record<QuestionType, string> = {
      [QuestionType.CALCULATION]: '计算题',
      [QuestionType.COMPARISON]: '比较题',
      [QuestionType.FILL_BLANK]: '填空题',
      [QuestionType.COUNT]: '数数题'
    };

    for (const [type, data] of stats.entries()) {
      result.push({
        type,
        name: typeNames[type],
        totalCount: data.total,
        correctCount: data.correct,
        accuracyRate: StatisticsService.calculateAccuracy(data.correct, data.total),
        averageTime: data.count > 0 ? Math.round(data.totalTime / data.count) : 0
      });
    }

    return result;
  }

  /**
   * 分析难度统计数据
   * @param records 答题记录（需要包含难度和答案信息）
   * @returns 难度统计列表
   */
  static analyzeDifficultyStats(records: Array<{
    difficulty: Difficulty;
    isCorrect: boolean;
  }>): DifficultyStats[] {
    const stats = new Map<Difficulty, { total: number; correct: number }>();

    // 统计各难度数据
    for (const record of records) {
      if (!stats.has(record.difficulty)) {
        stats.set(record.difficulty, { total: 0, correct: 0 });
      }
      const stat = stats.get(record.difficulty)!;
      stat.total++;
      if (record.isCorrect) {
        stat.correct++;
      }
    }

    // 转换为结果数组
    const result: DifficultyStats[] = [];
    const difficultyNames: Record<Difficulty, string> = {
      [Difficulty.EASY]: '简单',
      [Difficulty.MEDIUM]: '中等',
      [Difficulty.HARD]: '困难'
    };

    for (const [difficulty, data] of stats.entries()) {
      result.push({
        difficulty,
        name: difficultyNames[difficulty],
        totalCount: data.total,
        correctCount: data.correct,
        accuracyRate: StatisticsService.calculateAccuracy(data.correct, data.total)
      });
    }

    return result;
  }

  /**
   * 生成学习趋势数据
   * @param dailyRecords 每日记录列表
   * @param days 统计天数
   * @returns 趋势数据
   */
  static generateTrendData(dailyRecords: DailyRecord[], days: number = 7): TrendData {
    // 按日期排序
    const sorted = [...dailyRecords].sort((a, b) => a.date.localeCompare(b.date));

    // 取最近N天
    const recent = sorted.slice(-days);

    const dates: string[] = [];
    const questionCounts: number[] = [];
    const accuracyRates: number[] = [];
    const studyDurations: number[] = [];

    for (const record of recent) {
      dates.push(record.date);
      questionCounts.push(record.totalQuestions);
      const accuracy = StatisticsService.calculateAccuracy(
        record.correctCount,
        record.totalQuestions
      );
      accuracyRates.push(accuracy);
      studyDurations.push(record.studyDuration);
    }

    return {
      dates,
      questionCounts,
      accuracyRates,
      studyDurations
    };
  }

  /**
   * 识别薄弱知识点
   * @param typeStats 题型统计
   * @returns 薄弱知识点列表
   */
  static identifyWeakPoints(typeStats: QuestionTypeStats[]): WeakPoint[] {
    const weakPoints: WeakPoint[] = [];
    const WEAK_THRESHOLD = 70; // 正确率低于70%认为是薄弱点

    for (const stat of typeStats) {
      if (stat.accuracyRate < WEAK_THRESHOLD && stat.totalCount >= 10) {
        weakPoints.push({
          type: stat.type,
          typeName: stat.name,
          accuracyRate: stat.accuracyRate,
          errorCount: stat.totalCount - stat.correctCount,
          suggestion: StatisticsService.generateSuggestionForType(stat.type, stat.accuracyRate)
        });
      }
    }

    // 按正确率从低到高排序
    weakPoints.sort((a, b) => a.accuracyRate - b.accuracyRate);

    return weakPoints;
  }

  /**
   * 生成学习建议
   * @param report 学习报告
   * @returns 建议列表
   */
  static generateSuggestions(report: LearningReport): string[] {
    const suggestions: string[] = [];

    // 学习频率建议
    if (report.activeDays < report.totalDays * 0.5) {
      suggestions.push('💡 建议增加学习频率，保持每天至少学习一次');
    }

    // 学习时长建议
    if (report.averageDailyTime < 10) {
      suggestions.push('⏰ 每天学习时间较短，建议增加到15-20分钟');
    } else if (report.averageDailyTime > 30) {
      suggestions.push('⏰ 学习时间较长，注意适当休息，保护视力');
    }

    // 正确率建议
    if (report.averageAccuracy < 60) {
      suggestions.push('📚 正确率偏低，建议从简单难度开始练习');
    } else if (report.averageAccuracy > 90) {
      suggestions.push('🎯 正确率很高！可以尝试更高难度的题目');
    }

    // 题型建议
    if (report.weakTypes.length > 0) {
      suggestions.push(`🎓 建议加强练习：${report.weakTypes.join('、')}`);
    }

    // 鼓励性建议
    if (report.averageAccuracy >= 80) {
      suggestions.push('🌟 学习效果很好，继续保持！');
    }

    return suggestions;
  }

  /**
   * 为特定题型生成建议
   * @param type 题型
   * @param accuracy 正确率
   * @returns 建议文本
   */
  private static generateSuggestionForType(type: QuestionType, accuracy: number): string {
    const suggestions: Record<QuestionType, string> = {
      [QuestionType.CALCULATION]: '建议多练习基础运算，可以先从加减法开始',
      [QuestionType.COMPARISON]: '注意仔细比较数字大小，可以用数轴帮助理解',
      [QuestionType.FILL_BLANK]: '多练习逆向思维，理解加减法的互逆关系',
      [QuestionType.COUNT]: '数数时可以分组计算，5个5个或10个10个地数'
    };

    return suggestions[type];
  }

  /**
   * 识别擅长和薄弱的题型
   * @param typeStats 题型统计
   * @returns { strong: 擅长题型, weak: 薄弱题型 }
   */
  static identifyStrongAndWeakTypes(typeStats: QuestionTypeStats[]): {
    strong: string[];
    weak: string[];
  } {
    const STRONG_THRESHOLD = 85; // 正确率高于85%认为擅长
    const WEAK_THRESHOLD = 70;   // 正确率低于70%认为薄弱

    const strong: string[] = [];
    const weak: string[] = [];

    for (const stat of typeStats) {
      if (stat.totalCount >= 10) { // 至少完成10题才统计
        if (stat.accuracyRate >= STRONG_THRESHOLD) {
          strong.push(stat.name);
        } else if (stat.accuracyRate < WEAK_THRESHOLD) {
          weak.push(stat.name);
        }
      }
    }

    return { strong, weak };
  }

  /**
   * 计算连续学习天数
   * @param dailyRecords 每日记录（需要按日期排序）
   * @returns 连续学习天数
   */
  static calculateStreakDays(dailyRecords: DailyRecord[]): number {
    if (dailyRecords.length === 0) return 0;

    // 按日期降序排序
    const sorted = [...dailyRecords].sort((a, b) => b.date.localeCompare(a.date));

    let streak = 0;
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    for (let i = 0; i < sorted.length; i++) {
      const recordDate = new Date(sorted[i].date);
      recordDate.setHours(0, 0, 0, 0);

      const expectedDate = new Date(today);
      expectedDate.setDate(expectedDate.getDate() - streak);

      if (recordDate.getTime() === expectedDate.getTime()) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  /**
   * 生成周报告
   * @param dailyRecords 每日记录
   * @param typeStats 题型统计
   * @param difficultyStats 难度统计
   * @returns 学习报告
   */
  static generateWeeklyReport(
    dailyRecords: DailyRecord[],
    typeStats: QuestionTypeStats[],
    difficultyStats: DifficultyStats[]
  ): LearningReport {
    const now = new Date();
    const weekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);

    const endDate = now.toISOString().split('T')[0];
    const startDate = weekAgo.toISOString().split('T')[0];

    // 筛选本周记录
    const weekRecords = dailyRecords.filter(record => {
      return record.date >= startDate && record.date <= endDate;
    });

    // 计算汇总数据
    const totalQuestions = weekRecords.reduce((sum, r) => sum + r.totalQuestions, 0);
    const totalCorrect = weekRecords.reduce((sum, r) => sum + r.correctCount, 0);
    const totalStudyTime = weekRecords.reduce((sum, r) => sum + r.studyDuration, 0);
    const totalStars = weekRecords.reduce((sum, r) => sum + r.starsEarned, 0);

    const activeDays = weekRecords.filter(r => r.totalQuestions > 0).length;
    const averageAccuracy = StatisticsService.calculateAccuracy(totalCorrect, totalQuestions);
    const averageDailyTime = activeDays > 0 ? Math.round(totalStudyTime / activeDays) : 0;

    // 识别擅长和薄弱题型
    const { strong, weak } = StatisticsService.identifyStrongAndWeakTypes(typeStats);

    const report: LearningReport = {
      startDate,
      endDate,
      totalDays: 7,
      activeDays,
      totalQuestions,
      totalCorrect,
      averageAccuracy,
      totalStudyTime,
      averageDailyTime,
      totalStars,
      typeStats,
      difficultyStats,
      dailyRecords: weekRecords,
      strongTypes: strong,
      weakTypes: weak,
      suggestions: []
    };

    // 生成学习建议
    report.suggestions = StatisticsService.generateSuggestions(report);

    return report;
  }
}
