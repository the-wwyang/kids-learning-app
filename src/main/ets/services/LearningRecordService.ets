/**
 * 学习记录服务
 * 负责记录和管理用户的详细学习历史数据
 */
import { MathQuestion, QuestionType, Difficulty } from './QuestionGenerator';

/**
 * 答题记录接口
 */
export interface AnswerRecord {
  /** 记录ID */
  id: string;
  /** 题目信息 */
  question: MathQuestion;
  /** 用户答案 */
  userAnswer: string;
  /** 是否正确 */
  isCorrect: boolean;
  /** 答题时间戳 */
  timestamp: string;
  /** 答题用时（秒） */
  duration: number;
  /** 题目难度 */
  difficulty: Difficulty;
  /** 获得分数 */
  points: number;
}

/**
 * 学习会话接口
 */
export interface LearningSession {
  /** 会话ID */
  id: string;
  /** 开始时间 */
  startTime: string;
  /** 结束时间 */
  endTime?: string;
  /** 答题记录列表 */
  records: AnswerRecord[];
  /** 总题数 */
  totalQuestions: number;
  /** 正确数量 */
  correctCount: number;
  /** 获得星星数 */
  starsEarned: number;
  /** 学习时长（分钟） */
  duration: number;
}

/**
 * 学习模式分析结果接口
 */
export interface LearningPatternAnalysis {
  /** 高峰学习时段(小时) */
  peakHour: number;
  /** 平均会话长度 */
  averageSessionLength: number;
  /** 偏好难度 */
  preferredDifficulty: Difficulty | null;
  /** 最常练习题型 */
  mostPracticedType: QuestionType | null;
  /** 进步趋势 */
  improvementTrend: 'improving' | 'stable' | 'declining';
}

/**
 * 学习记录服务类
 */
export class LearningRecordService {
  /**
   * 生成记录ID
   * @returns 唯一ID
   */
  static generateRecordId(): string {
    return `record_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  /**
   * 生成会话ID
   * @returns 唯一ID
   */
  static generateSessionId(): string {
    return `session_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  /**
   * 创建答题记录
   * @param question 题目信息
   * @param userAnswer 用户答案
   * @param isCorrect 是否正确
   * @param difficulty 难度
   * @param duration 用时（秒）
   * @param points 得分
   * @returns 答题记录
   */
  static createAnswerRecord(
    question: MathQuestion,
    userAnswer: string,
    isCorrect: boolean,
    difficulty: Difficulty,
    duration: number = 0,
    points: number = 0
  ): AnswerRecord {
    return {
      id: LearningRecordService.generateRecordId(),
      question,
      userAnswer,
      isCorrect,
      timestamp: new Date().toISOString(),
      duration,
      difficulty,
      points
    };
  }

  /**
   * 创建学习会话
   * @returns 新的学习会话
   */
  static createSession(): LearningSession {
    return {
      id: LearningRecordService.generateSessionId(),
      startTime: new Date().toISOString(),
      records: [],
      totalQuestions: 0,
      correctCount: 0,
      starsEarned: 0,
      duration: 0
    };
  }

  /**
   * 添加答题记录到会话
   * @param session 学习会话
   * @param record 答题记录
   * @returns 更新后的会话
   */
  static addRecordToSession(
    session: LearningSession,
    record: AnswerRecord
  ): LearningSession {
    const newRecords: AnswerRecord[] = [];
    for (let i = 0; i < session.records.length; i++) {
      newRecords.push(session.records[i]);
    }
    newRecords.push(record);

    return {
      id: session.id,
      startTime: session.startTime,
      endTime: session.endTime,
      records: newRecords,
      totalQuestions: session.totalQuestions + 1,
      correctCount: session.correctCount + (record.isCorrect ? 1 : 0),
      starsEarned: session.starsEarned + record.points,
      duration: session.duration
    };
  }

  /**
   * 结束学习会话
   * @param session 学习会话
   * @returns 更新后的会话
   */
  static endSession(session: LearningSession): LearningSession {
    const endTime = new Date().toISOString();
    const startDate = new Date(session.startTime);
    const endDate = new Date(endTime);
    const durationMs = endDate.getTime() - startDate.getTime();
    const durationMinutes = Math.round(durationMs / 60000);

    return {
      id: session.id,
      startTime: session.startTime,
      endTime: endTime,
      records: session.records,
      totalQuestions: session.totalQuestions,
      correctCount: session.correctCount,
      starsEarned: session.starsEarned,
      duration: durationMinutes
    };
  }

  /**
   * 获取最近N条记录
   * @param records 所有记录
   * @param count 数量
   * @returns 最近的记录列表
   */
  static getRecentRecords(records: AnswerRecord[], count: number = 10): AnswerRecord[] {
    return [...records]
      .sort((a, b) => b.timestamp.localeCompare(a.timestamp))
      .slice(0, count);
  }

  /**
   * 按日期分组记录
   * @param records 答题记录列表
   * @returns 按日期分组的记录
   */
  static groupRecordsByDate(records: AnswerRecord[]): Map<string, AnswerRecord[]> {
    const grouped = new Map<string, AnswerRecord[]>();

    for (const record of records) {
      const date = record.timestamp.split('T')[0]; // YYYY-MM-DD
      if (!grouped.has(date)) {
        grouped.set(date, []);
      }
      grouped.get(date)!.push(record);
    }

    return grouped;
  }

  /**
   * 按题型分组记录
   * @param records 答题记录列表
   * @returns 按题型分组的记录
   */
  static groupRecordsByType(records: AnswerRecord[]): Map<QuestionType, AnswerRecord[]> {
    const grouped = new Map<QuestionType, AnswerRecord[]>();

    for (const record of records) {
      const type = record.question.type;
      if (!grouped.has(type)) {
        grouped.set(type, []);
      }
      grouped.get(type)!.push(record);
    }

    return grouped;
  }

  /**
   * 按难度分组记录
   * @param records 答题记录列表
   * @returns 按难度分组的记录
   */
  static groupRecordsByDifficulty(records: AnswerRecord[]): Map<Difficulty, AnswerRecord[]> {
    const grouped = new Map<Difficulty, AnswerRecord[]>();

    for (const record of records) {
      const difficulty = record.difficulty;
      if (!grouped.has(difficulty)) {
        grouped.set(difficulty, []);
      }
      grouped.get(difficulty)!.push(record);
    }

    return grouped;
  }

  /**
   * 计算连续答对数
   * @param records 答题记录列表（需要按时间排序）
   * @returns 当前连续答对数
   */
  static calculateConsecutiveCorrect(records: AnswerRecord[]): number {
    if (records.length === 0) return 0;

    // 从最后一条记录开始倒数
    const sorted = [...records].sort((a, b) => b.timestamp.localeCompare(a.timestamp));

    let consecutive = 0;
    for (const record of sorted) {
      if (record.isCorrect) {
        consecutive++;
      } else {
        break;
      }
    }

    return consecutive;
  }

  /**
   * 计算平均答题时间
   * @param records 答题记录列表
   * @returns 平均时间（秒）
   */
  static calculateAverageTime(records: AnswerRecord[]): number {
    if (records.length === 0) return 0;

    const totalTime = records.reduce((sum, r) => sum + r.duration, 0);
    return Math.round(totalTime / records.length);
  }

  /**
   * 获取指定日期范围的记录
   * @param records 所有记录
   * @param startDate 开始日期 (YYYY-MM-DD)
   * @param endDate 结束日期 (YYYY-MM-DD)
   * @returns 符合条件的记录列表
   */
  static getRecordsByDateRange(
    records: AnswerRecord[],
    startDate: string,
    endDate: string
  ): AnswerRecord[] {
    return records.filter(record => {
      const recordDate = record.timestamp.split('T')[0];
      return recordDate >= startDate && recordDate <= endDate;
    });
  }

  /**
   * 导出记录为CSV格式
   * @param records 答题记录列表
   * @returns CSV字符串
   */
  static exportToCSV(records: AnswerRecord[]): string {
    const headers = ['日期时间', '题型', '难度', '题目', '用户答案', '正确答案', '是否正确', '用时(秒)', '得分'];
    const rows: string[] = [headers.join(',')];

    const typeNames: Record<QuestionType, string> = {
      [QuestionType.CALCULATION]: '计算题',
      [QuestionType.COMPARISON]: '比较题',
      [QuestionType.FILL_BLANK]: '填空题',
      [QuestionType.COUNT]: '数数题'
    };

    const difficultyNames: Record<Difficulty, string> = {
      [Difficulty.EASY]: '简单',
      [Difficulty.MEDIUM]: '中等',
      [Difficulty.HARD]: '困难'
    };

    for (const record of records) {
      const row = [
        record.timestamp,
        typeNames[record.question.type],
        difficultyNames[record.difficulty],
        `"${record.question.question}"`,
        record.userAnswer,
        record.question.answer.toString(),
        record.isCorrect ? '正确' : '错误',
        record.duration.toString(),
        record.points.toString()
      ];
      rows.push(row.join(','));
    }

    return rows.join('\n');
  }

  /**
   * 计算学习效率分数
   * @param records 答题记录列表
   * @returns 效率分数 (0-100)
   */
  static calculateEfficiencyScore(records: AnswerRecord[]): number {
    if (records.length === 0) return 0;

    // 计算正确率 (40%)
    const correctCount = records.filter(r => r.isCorrect).length;
    const accuracyScore = (correctCount / records.length) * 40;

    // 计算答题速度 (30%)
    const avgTime = LearningRecordService.calculateAverageTime(records);
    const speedScore = Math.max(0, 30 - (avgTime / 10) * 5); // 假设10秒为基准

    // 计算连续性 (30%)
    const consecutive = LearningRecordService.calculateConsecutiveCorrect(records);
    const consistencyScore = Math.min(30, consecutive * 3);

    const total = accuracyScore + speedScore + consistencyScore;
    return Math.round(Math.min(100, total));
  }

  /**
   * 获取学习高峰时段
   * @param records 答题记录列表
   * @returns 高峰时段 (小时)
   */
  static getPeakLearningHour(records: AnswerRecord[]): number {
    if (records.length === 0) return 0;

    const hourCounts = new Map<number, number>();

    for (const record of records) {
      const hour = new Date(record.timestamp).getHours();
      hourCounts.set(hour, (hourCounts.get(hour) || 0) + 1);
    }

    let maxHour = 0;
    let maxCount = 0;
    const hourEntries = Array.from(hourCounts.entries());
    for (let i = 0; i < hourEntries.length; i++) {
      const entry = hourEntries[i];
      const hour = entry[0];
      const count = entry[1];
      if (count > maxCount) {
        maxCount = count;
        maxHour = hour;
      }
    }

    return maxHour;
  }

  /**
   * 分析学习模式
   * @param records 答题记录列表
   * @returns 学习模式分析结果
   */
  static analyzeLearningPattern(records: AnswerRecord[]): LearningPatternAnalysis {
    const peakHour = LearningRecordService.getPeakLearningHour(records);

    // 计算平均会话长度（假设相隔超过1小时算不同会话）
    const sessions: AnswerRecord[][] = [];
    let currentSession: AnswerRecord[] = [];
    const sortedRecords = [...records].sort((a, b) => a.timestamp.localeCompare(b.timestamp));

    for (let i = 0; i < sortedRecords.length; i++) {
      if (currentSession.length === 0) {
        currentSession.push(sortedRecords[i]);
      } else {
        const lastTime = new Date(currentSession[currentSession.length - 1].timestamp);
        const currentTime = new Date(sortedRecords[i].timestamp);
        const diffMinutes = (currentTime.getTime() - lastTime.getTime()) / 60000;

        if (diffMinutes > 60) {
          sessions.push(currentSession);
          currentSession = [sortedRecords[i]];
        } else {
          currentSession.push(sortedRecords[i]);
        }
      }
    }
    if (currentSession.length > 0) {
      sessions.push(currentSession);
    }

    const averageSessionLength = sessions.length > 0
      ? Math.round(sessions.reduce((sum, s) => sum + s.length, 0) / sessions.length)
      : 0;

    // 偏好难度
    const difficultyGroups = LearningRecordService.groupRecordsByDifficulty(records);
    let preferredDifficulty: Difficulty | null = null;
    let maxDifficultyCount = 0;
    const difficultyEntries = Array.from(difficultyGroups.entries());
    for (let i = 0; i < difficultyEntries.length; i++) {
      const entry = difficultyEntries[i];
      const difficulty = entry[0];
      const diffRecords = entry[1];
      if (diffRecords.length > maxDifficultyCount) {
        maxDifficultyCount = diffRecords.length;
        preferredDifficulty = difficulty;
      }
    }

    // 最常练习的题型
    const typeGroups = LearningRecordService.groupRecordsByType(records);
    let mostPracticedType: QuestionType | null = null;
    let maxTypeCount = 0;
    const typeEntries = Array.from(typeGroups.entries());
    for (let i = 0; i < typeEntries.length; i++) {
      const entry = typeEntries[i];
      const type = entry[0];
      const typeRecords = entry[1];
      if (typeRecords.length > maxTypeCount) {
        maxTypeCount = typeRecords.length;
        mostPracticedType = type;
      }
    }

    // 进步趋势（比较前半部分和后半部分的正确率）
    let improvementTrend: 'improving' | 'stable' | 'declining' = 'stable';
    if (sortedRecords.length >= 10) {
      const mid = Math.floor(sortedRecords.length / 2);
      const firstHalf = sortedRecords.slice(0, mid);
      const secondHalf = sortedRecords.slice(mid);

      const firstAccuracy = (firstHalf.filter(r => r.isCorrect).length / firstHalf.length) * 100;
      const secondAccuracy = (secondHalf.filter(r => r.isCorrect).length / secondHalf.length) * 100;

      const diff = secondAccuracy - firstAccuracy;
      if (diff > 5) {
        improvementTrend = 'improving';
      } else if (diff < -5) {
        improvementTrend = 'declining';
      }
    }

    return {
      peakHour,
      averageSessionLength,
      preferredDifficulty,
      mostPracticedType,
      improvementTrend
    };
  }
}
