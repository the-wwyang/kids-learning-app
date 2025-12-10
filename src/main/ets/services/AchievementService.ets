/**
 * 成就系统服务
 * 负责管理用户成就的解锁、进度追踪和奖励发放
 */

/**
 * 成就类型枚举
 */
export enum AchievementType {
  CONSECUTIVE_CORRECT = 'consecutive_correct',  // 连续答对
  TOTAL_QUESTIONS = 'total_questions',         // 累计答题
  DAILY_STREAK = 'daily_streak',               // 连续学习天数
  ACCURACY_RATE = 'accuracy_rate',             // 正确率
  QUESTION_TYPE_MASTER = 'question_type_master', // 题型精通
  SPEED_CHALLENGE = 'speed_challenge'          // 速度挑战
}

/**
 * 成就数据接口
 */
export interface Achievement {
  /** 成就ID */
  id: string;
  /** 成就类型 */
  type: AchievementType;
  /** 成就名称 */
  name: string;
  /** 成就描述 */
  description: string;
  /** 成就图标 */
  icon: string;
  /** 目标值 */
  targetValue: number;
  /** 当前进度 */
  currentProgress: number;
  /** 是否已解锁 */
  isUnlocked: boolean;
  /** 解锁时间 */
  unlockedAt?: string;
  /** 奖励星星数 */
  rewardStars: number;
  /** 成就等级 (1-5) */
  level: number;
}

/**
 * 成就配置接口
 */
interface AchievementConfig {
  id: string;
  type: AchievementType;
  name: string;
  description: string;
  icon: string;
  targetValue: number;
  rewardStars: number;
  level: number;
}

/**
 * 成就摘要信息接口
 */
export interface AchievementSummary {
  /** 总成就数 */
  total: number;
  /** 已解锁数 */
  unlocked: number;
  /** 完成进度百分比 */
  progress: number;
  /** 总获得星星数 */
  totalStarsEarned: number;
}

/**
 * 成就系统服务类
 */
export class AchievementService {
  /** 成就配置列表 */
  private static readonly ACHIEVEMENT_CONFIGS: AchievementConfig[] = [
    // 连续答对成就
    {
      id: 'consecutive_5',
      type: AchievementType.CONSECUTIVE_CORRECT,
      name: '小试牛刀',
      description: '连续答对5题',
      icon: '🌟',
      targetValue: 5,
      rewardStars: 5,
      level: 1
    },
    {
      id: 'consecutive_10',
      type: AchievementType.CONSECUTIVE_CORRECT,
      name: '连击高手',
      description: '连续答对10题',
      icon: '⭐',
      targetValue: 10,
      rewardStars: 10,
      level: 2
    },
    {
      id: 'consecutive_20',
      type: AchievementType.CONSECUTIVE_CORRECT,
      name: '完美连击',
      description: '连续答对20题',
      icon: '🌠',
      targetValue: 20,
      rewardStars: 20,
      level: 3
    },

    // 累计答题成就
    {
      id: 'total_50',
      type: AchievementType.TOTAL_QUESTIONS,
      name: '初出茅庐',
      description: '累计完成50题',
      icon: '📚',
      targetValue: 50,
      rewardStars: 10,
      level: 1
    },
    {
      id: 'total_100',
      type: AchievementType.TOTAL_QUESTIONS,
      name: '百题挑战',
      description: '累计完成100题',
      icon: '📖',
      targetValue: 100,
      rewardStars: 20,
      level: 2
    },
    {
      id: 'total_500',
      type: AchievementType.TOTAL_QUESTIONS,
      name: '数学达人',
      description: '累计完成500题',
      icon: '🎓',
      targetValue: 500,
      rewardStars: 50,
      level: 3
    },
    {
      id: 'total_1000',
      type: AchievementType.TOTAL_QUESTIONS,
      name: '题海战术',
      description: '累计完成1000题',
      icon: '🏆',
      targetValue: 1000,
      rewardStars: 100,
      level: 4
    },

    // 连续学习天数成就
    {
      id: 'daily_3',
      type: AchievementType.DAILY_STREAK,
      name: '坚持之星',
      description: '连续学习3天',
      icon: '✨',
      targetValue: 3,
      rewardStars: 10,
      level: 1
    },
    {
      id: 'daily_7',
      type: AchievementType.DAILY_STREAK,
      name: '一周坚持',
      description: '连续学习7天',
      icon: '🌈',
      targetValue: 7,
      rewardStars: 20,
      level: 2
    },
    {
      id: 'daily_30',
      type: AchievementType.DAILY_STREAK,
      name: '月度达人',
      description: '连续学习30天',
      icon: '🔥',
      targetValue: 30,
      rewardStars: 100,
      level: 4
    },

    // 正确率成就
    {
      id: 'accuracy_80',
      type: AchievementType.ACCURACY_RATE,
      name: '精准射手',
      description: '累计50题正确率达到80%',
      icon: '🎯',
      targetValue: 80,
      rewardStars: 15,
      level: 2
    },
    {
      id: 'accuracy_90',
      type: AchievementType.ACCURACY_RATE,
      name: '神枪手',
      description: '累计100题正确率达到90%',
      icon: '🏹',
      targetValue: 90,
      rewardStars: 30,
      level: 3
    },

    // 题型精通成就
    {
      id: 'master_calculation',
      type: AchievementType.QUESTION_TYPE_MASTER,
      name: '计算大师',
      description: '计算题完成100题且正确率85%',
      icon: '➕',
      targetValue: 100,
      rewardStars: 25,
      level: 3
    },
    {
      id: 'master_comparison',
      type: AchievementType.QUESTION_TYPE_MASTER,
      name: '比较专家',
      description: '比较题完成100题且正确率85%',
      icon: '⚖️',
      targetValue: 100,
      rewardStars: 25,
      level: 3
    },
    {
      id: 'master_all',
      type: AchievementType.QUESTION_TYPE_MASTER,
      name: '全能学霸',
      description: '所有题型都达到精通',
      icon: '👑',
      targetValue: 4,
      rewardStars: 100,
      level: 5
    }
  ];

  /**
   * 获取所有成就配置
   * @returns 成就配置列表
   */
  static getAllAchievements(): AchievementConfig[] {
    return [...AchievementService.ACHIEVEMENT_CONFIGS];
  }

  /**
   * 根据ID获取成就配置
   * @param achievementId 成就ID
   * @returns 成就配置或undefined
   */
  static getAchievementById(achievementId: string): AchievementConfig | undefined {
    return AchievementService.ACHIEVEMENT_CONFIGS.find(config => config.id === achievementId);
  }

  /**
   * 根据类型获取成就列表
   * @param type 成就类型
   * @returns 成就配置列表
   */
  static getAchievementsByType(type: AchievementType): AchievementConfig[] {
    return AchievementService.ACHIEVEMENT_CONFIGS.filter(config => config.type === type);
  }

  /**
   * 检查成就是否应该解锁
   * @param achievementId 成就ID
   * @param currentValue 当前进度值
   * @returns 是否应该解锁
   */
  static shouldUnlock(achievementId: string, currentValue: number): boolean {
    const config = AchievementService.getAchievementById(achievementId);
    if (!config) return false;
    return currentValue >= config.targetValue;
  }

  /**
   * 计算成就进度百分比
   * @param achievementId 成就ID
   * @param currentValue 当前进度值
   * @returns 进度百分比 (0-100)
   */
  static calculateProgress(achievementId: string, currentValue: number): number {
    const config = AchievementService.getAchievementById(achievementId);
    if (!config) return 0;
    const progress = (currentValue / config.targetValue) * 100;
    return Math.min(100, Math.round(progress));
  }

  /**
   * 创建成就数据对象
   * @param config 成就配置
   * @param currentProgress 当前进度
   * @param isUnlocked 是否已解锁
   * @param unlockedAt 解锁时间
   * @returns 成就数据对象
   */
  static createAchievement(
    config: AchievementConfig,
    currentProgress: number = 0,
    isUnlocked: boolean = false,
    unlockedAt?: string
  ): Achievement {
    return {
      id: config.id,
      type: config.type,
      name: config.name,
      description: config.description,
      icon: config.icon,
      targetValue: config.targetValue,
      currentProgress: currentProgress,
      isUnlocked: isUnlocked,
      unlockedAt: unlockedAt,
      rewardStars: config.rewardStars,
      level: config.level
    };
  }

  /**
   * 检查连续答对成就
   * @param consecutiveCorrect 连续答对数
   * @returns 新解锁的成就列表
   */
  static checkConsecutiveAchievements(consecutiveCorrect: number): string[] {
    const unlockedIds: string[] = [];
    const consecutiveAchievements = AchievementService.getAchievementsByType(
      AchievementType.CONSECUTIVE_CORRECT
    );

    for (const config of consecutiveAchievements) {
      if (AchievementService.shouldUnlock(config.id, consecutiveCorrect)) {
        unlockedIds.push(config.id);
      }
    }

    return unlockedIds;
  }

  /**
   * 检查累计答题成就
   * @param totalQuestions 累计答题数
   * @returns 新解锁的成就列表
   */
  static checkTotalQuestionsAchievements(totalQuestions: number): string[] {
    const unlockedIds: string[] = [];
    const totalAchievements = AchievementService.getAchievementsByType(
      AchievementType.TOTAL_QUESTIONS
    );

    for (const config of totalAchievements) {
      if (AchievementService.shouldUnlock(config.id, totalQuestions)) {
        unlockedIds.push(config.id);
      }
    }

    return unlockedIds;
  }

  /**
   * 检查正确率成就
   * @param totalQuestions 总题数
   * @param correctCount 正确数
   * @returns 新解锁的成就列表
   */
  static checkAccuracyAchievements(totalQuestions: number, correctCount: number): string[] {
    const unlockedIds: string[] = [];

    if (totalQuestions < 50) return unlockedIds; // 至少需要50题才能判断

    const accuracyRate = Math.round((correctCount / totalQuestions) * 100);
    const accuracyAchievements = AchievementService.getAchievementsByType(
      AchievementType.ACCURACY_RATE
    );

    for (const config of accuracyAchievements) {
      // 特殊处理：需要同时满足题数和正确率要求
      if (config.id === 'accuracy_80' && totalQuestions >= 50 && accuracyRate >= 80) {
        unlockedIds.push(config.id);
      } else if (config.id === 'accuracy_90' && totalQuestions >= 100 && accuracyRate >= 90) {
        unlockedIds.push(config.id);
      }
    }

    return unlockedIds;
  }

  /**
   * 获取成就摘要信息
   * @param achievements 成就列表
   * @returns 摘要信息
   */
  static getAchievementSummary(achievements: Achievement[]): AchievementSummary {
    const total = achievements.length;
    const unlocked = achievements.filter(a => a.isUnlocked).length;
    const progress = total > 0 ? Math.round((unlocked / total) * 100) : 0;
    const totalStarsEarned = achievements
      .filter(a => a.isUnlocked)
      .reduce((sum, a) => sum + a.rewardStars, 0);

    return {
      total,
      unlocked,
      progress,
      totalStarsEarned
    };
  }

  /**
   * 按等级分组成就
   * @param achievements 成就列表
   * @returns 按等级分组的成就
   */
  static groupAchievementsByLevel(achievements: Achievement[]): Map<number, Achievement[]> {
    const grouped = new Map<number, Achievement[]>();

    for (const achievement of achievements) {
      const level = achievement.level;
      if (!grouped.has(level)) {
        grouped.set(level, []);
      }
      grouped.get(level)!.push(achievement);
    }

    return grouped;
  }

  /**
   * 获取推荐的下一个成就
   * @param achievements 用户成就列表
   * @returns 推荐的成就或undefined
   */
  static getRecommendedNextAchievement(achievements: Achievement[]): Achievement | undefined {
    // 找到进度最高但未解锁的成就
    const locked = achievements.filter(a => !a.isUnlocked);
    if (locked.length === 0) return undefined;

    locked.sort((a, b) => {
      const progressA = (a.currentProgress / a.targetValue) * 100;
      const progressB = (b.currentProgress / b.targetValue) * 100;
      return progressB - progressA;
    });

    return locked[0];
  }
}
