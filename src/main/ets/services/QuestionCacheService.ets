/**
 * 题目缓存服务
 * 负责题目预生成、缓存管理、去重和智能难度调节
 *
 * 核心功能：
 * 1. 题目池预生成 - 避免实时生成卡顿
 * 2. 智能去重机制 - 避免短期内重复题目
 * 3. 自适应难度 - 根据答题表现动态调整
 *
 * @author 傲娇大小姐工程师 (￣▽￣)ﾉ
 */
import { QuestionGenerator, QuestionType, Difficulty, MathQuestion } from './QuestionGenerator';

/**
 * 答题历史记录
 */
interface AnswerHistory {
  /** 是否答对 */
  isCorrect: boolean;
  /** 答题难度 */
  difficulty: Difficulty;
  /** 答题时间戳 */
  timestamp: number;
}

/**
 * 题目池配置
 */
interface PoolConfig {
  /** 池子最小容量（低于此值触发补充） */
  minSize: number;
  /** 池子最大容量 */
  maxSize: number;
  /** 历史记录保留数量（用于去重） */
  historySize: number;
}

/**
 * 难度调节配置
 */
interface DifficultyAdjustConfig {
  /** 连续答对多少题后提升难度 */
  upgradeThreshold: number;
  /** 连续答错多少题后降低难度 */
  downgradeThreshold: number;
  /** 评估答题表现的窗口大小 */
  windowSize: number;
}

/**
 * 缓存统计信息
 */
export interface CacheStatistics {
  /** 题目池数量 */
  poolsCount: number;
  /** 总题目数 */
  totalQuestions: number;
  /** 历史记录大小 */
  historySize: number;
  /** 答题历史记录大小 */
  answerHistorySize: number;
  /** 当前建议难度 */
  currentDifficulty: Difficulty;
  /** 正确率 */
  accuracy: number;
}

/**
 * 题目缓存服务（单例模式）
 */
export class QuestionCacheService {
  // ========== 单例实例 ==========
  private static instance: QuestionCacheService | null = null;

  // ========== 题目池 ==========
  /** 题目池：按题型和难度分类存储 */
  private questionPools: Map<string, MathQuestion[]> = new Map();

  /** 题目历史哈希集合（用于去重） */
  private questionHistory: Set<string> = new Set();

  /** 答题历史记录 */
  private answerHistory: AnswerHistory[] = [];

  // ========== 配置 ==========
  private readonly poolConfig: PoolConfig = {
    minSize: 5,      // 池子最少保留5道题
    maxSize: 15,     // 池子最多缓存15道题
    historySize: 20  // 保留最近20道题的记录
  };

  private readonly difficultyConfig: DifficultyAdjustConfig = {
    upgradeThreshold: 5,    // 连续答对5题提升难度
    downgradeThreshold: 3,  // 连续答错3题降低难度
    windowSize: 10          // 考察最近10题的表现
  };

  // ========== 单例模式 ==========
  private constructor() {
    // 私有构造函数，防止直接实例化
  }

  /**
   * 获取单例实例
   */
  static getInstance(): QuestionCacheService {
    if (!QuestionCacheService.instance) {
      QuestionCacheService.instance = new QuestionCacheService();
    }
    return QuestionCacheService.instance;
  }

  // ========== 核心API ==========

  /**
   * 获取题目（从缓存池中取出，自动补充）
   * @param type 题型
   * @param difficulty 难度（可选，不传则使用自适应难度）
   * @returns 题目对象
   */
  getQuestion(type: QuestionType, difficulty?: Difficulty): MathQuestion {
    // 如果未指定难度，使用智能难度调节
    const targetDifficulty = difficulty || this.getAdaptiveDifficulty();

    // 获取题目池的key
    const poolKey = this.getPoolKey(type, targetDifficulty);

    // 确保池子中有足够的题目
    this.ensurePoolSize(poolKey, type, targetDifficulty);

    // 从池子中取出题目
    const pool = this.questionPools.get(poolKey);
    if (!pool || pool.length === 0) {
      // 降级处理：直接生成一道题
      return QuestionGenerator.generate(type, targetDifficulty);
    }

    // 取出第一道题（FIFO）
    const question = pool.shift()!;

    // 添加到历史记录
    this.addToHistory(question);

    return question;
  }

  /**
   * 记录答题结果（用于智能难度调节）
   * @param isCorrect 是否答对
   * @param difficulty 题目难度
   */
  recordAnswer(isCorrect: boolean, difficulty: Difficulty): void {
    const record: AnswerHistory = {
      isCorrect,
      difficulty,
      timestamp: Date.now()
    };

    this.answerHistory.push(record);

    // 限制历史记录大小
    if (this.answerHistory.length > this.difficultyConfig.windowSize * 2) {
      this.answerHistory = this.answerHistory.slice(-this.difficultyConfig.windowSize * 2);
    }
  }

  /**
   * 预热题目池（应用启动时调用）
   * @param type 题型
   * @param difficulty 难度
   * @param count 预生成数量
   */
  preloadQuestions(type: QuestionType, difficulty: Difficulty, count: number = 10): void {
    const poolKey = this.getPoolKey(type, difficulty);
    this.fillPool(poolKey, type, difficulty, count);
  }

  /**
   * 清空所有缓存（用于重置）
   */
  clearCache(): void {
    this.questionPools.clear();
    this.questionHistory.clear();
    this.answerHistory = [];
  }

  /**
   * 获取当前建议难度（基于答题历史）
   */
  getAdaptiveDifficulty(): Difficulty {
    if (this.answerHistory.length < 3) {
      // 答题太少，返回简单难度
      return Difficulty.EASY;
    }

    // 获取最近的答题记录
    const recentAnswers = this.answerHistory.slice(-this.difficultyConfig.windowSize);
    const correctCount = recentAnswers.filter(a => a.isCorrect).length;
    const accuracy = correctCount / recentAnswers.length;

    // 获取当前平均难度
    const currentDifficulty = this.getCurrentAverageDifficulty();

    // 根据正确率调整难度
    if (accuracy >= 0.8 && this.consecutiveCorrect() >= this.difficultyConfig.upgradeThreshold) {
      // 正确率高且连续答对 -> 提升难度
      return this.upgradeDifficulty(currentDifficulty);
    } else if (accuracy <= 0.4 && this.consecutiveWrong() >= this.difficultyConfig.downgradeThreshold) {
      // 正确率低且连续答错 -> 降低难度
      return this.downgradeDifficulty(currentDifficulty);
    }

    // 保持当前难度
    return currentDifficulty;
  }

  // ========== 私有辅助方法 ==========

  /**
   * 生成题目池的键
   */
  private getPoolKey(type: QuestionType, difficulty: Difficulty): string {
    return `${type}_${difficulty}`;
  }

  /**
   * 确保池子中有足够的题目
   */
  private ensurePoolSize(poolKey: string, type: QuestionType, difficulty: Difficulty): void {
    const pool = this.questionPools.get(poolKey) || [];
    const currentSize = pool.length;

    if (currentSize < this.poolConfig.minSize) {
      // 补充题目到最大容量
      const needCount = this.poolConfig.maxSize - currentSize;
      this.fillPool(poolKey, type, difficulty, needCount);
    }
  }

  /**
   * 填充题目池
   */
  private fillPool(poolKey: string, type: QuestionType, difficulty: Difficulty, count: number): void {
    let pool = this.questionPools.get(poolKey);
    if (!pool) {
      pool = [];
      this.questionPools.set(poolKey, pool);
    }

    let generatedCount = 0;
    let attempts = 0;
    const maxAttempts = count * 3; // 防止无限循环

    while (generatedCount < count && attempts < maxAttempts) {
      attempts++;

      // 生成新题目
      const question = QuestionGenerator.generate(type, difficulty);

      // 检查是否重复
      if (!this.isDuplicate(question)) {
        pool.push(question);
        generatedCount++;
      }
    }
  }

  /**
   * 检查题目是否重复
   */
  private isDuplicate(question: MathQuestion): boolean {
    const hash = this.generateQuestionHash(question);
    return this.questionHistory.has(hash);
  }

  /**
   * 生成题目的唯一哈希值
   */
  private generateQuestionHash(question: MathQuestion): string {
    // 根据题型生成不同的哈希策略
    switch (question.type) {
      case QuestionType.CALCULATION:
        // 计算题：基于操作数和运算符
        return `${question.type}_${question.num1}_${question.operator}_${question.num2}`;

      case QuestionType.COMPARISON:
        // 比较题：基于两个数字
        return `${question.type}_${question.num1}_${question.num2}`;

      case QuestionType.FILL_BLANK:
      case QuestionType.COUNT:
        // 填空题和数数题：基于答案
        return `${question.type}_${question.answer}`;

      default:
        // 默认：基于题目文本
        return `${question.type}_${question.question}`;
    }
  }

  /**
   * 添加题目到历史记录
   */
  private addToHistory(question: MathQuestion): void {
    const hash = this.generateQuestionHash(question);
    this.questionHistory.add(hash);

    // 限制历史记录大小（FIFO）
    if (this.questionHistory.size > this.poolConfig.historySize) {
      // Set没有直接的FIFO删除，转为数组后删除最旧的
      const historyArray = Array.from(this.questionHistory);
      this.questionHistory.clear();
      historyArray.slice(-this.poolConfig.historySize).forEach(h => this.questionHistory.add(h));
    }
  }

  /**
   * 获取当前平均难度
   */
  private getCurrentAverageDifficulty(): Difficulty {
    if (this.answerHistory.length === 0) {
      return Difficulty.EASY;
    }

    const recentAnswers = this.answerHistory.slice(-this.difficultyConfig.windowSize);
    const difficultyScores = recentAnswers.map(a => this.difficultyToScore(a.difficulty));
    const avgScore = difficultyScores.reduce((sum, score) => sum + score, 0) / difficultyScores.length;

    return this.scoreToDifficulty(avgScore);
  }

  /**
   * 难度转分数
   */
  private difficultyToScore(difficulty: Difficulty): number {
    const scoreMap: Record<Difficulty, number> = {
      [Difficulty.EASY]: 1,
      [Difficulty.MEDIUM]: 2,
      [Difficulty.HARD]: 3
    };
    return scoreMap[difficulty];
  }

  /**
   * 分数转难度
   */
  private scoreToDifficulty(score: number): Difficulty {
    if (score <= 1.4) return Difficulty.EASY;
    if (score <= 2.4) return Difficulty.MEDIUM;
    return Difficulty.HARD;
  }

  /**
   * 提升难度
   */
  private upgradeDifficulty(current: Difficulty): Difficulty {
    if (current === Difficulty.EASY) return Difficulty.MEDIUM;
    if (current === Difficulty.MEDIUM) return Difficulty.HARD;
    return Difficulty.HARD; // 已经是最高难度
  }

  /**
   * 降低难度
   */
  private downgradeDifficulty(current: Difficulty): Difficulty {
    if (current === Difficulty.HARD) return Difficulty.MEDIUM;
    if (current === Difficulty.MEDIUM) return Difficulty.EASY;
    return Difficulty.EASY; // 已经是最低难度
  }

  /**
   * 计算连续答对次数
   */
  private consecutiveCorrect(): number {
    let count = 0;
    for (let i = this.answerHistory.length - 1; i >= 0; i--) {
      if (this.answerHistory[i].isCorrect) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  /**
   * 计算连续答错次数
   */
  private consecutiveWrong(): number {
    let count = 0;
    for (let i = this.answerHistory.length - 1; i >= 0; i--) {
      if (!this.answerHistory[i].isCorrect) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  // ========== 调试和统计方法 ==========

  /**
   * 获取缓存统计信息
   */
  getStatistics(): CacheStatistics {
    let totalQuestions = 0;
    this.questionPools.forEach(pool => {
      totalQuestions += pool.length;
    });

    const recentAnswers = this.answerHistory.slice(-this.difficultyConfig.windowSize);
    const correctCount = recentAnswers.filter(a => a.isCorrect).length;
    const accuracy = recentAnswers.length > 0 ? correctCount / recentAnswers.length : 0;

    const result: CacheStatistics = {
      poolsCount: this.questionPools.size,
      totalQuestions: totalQuestions,
      historySize: this.questionHistory.size,
      answerHistorySize: this.answerHistory.length,
      currentDifficulty: this.getAdaptiveDifficulty(),
      accuracy: accuracy
    };
    return result;
  }
}

// 导出单例实例
export const questionCacheService = QuestionCacheService.getInstance();
