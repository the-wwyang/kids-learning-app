/**
 * 积分管理服务
 * 负责管理星星、经验值、等级系统
 */
import { appStorage, UserData } from '../storage/AppStorageManager';
import { ScoreConfig, LevelConfig } from '../common/Constants';

/**
 * 积分奖励结果
 */
export interface ScoreReward {
  stars: number;
  exp: number;
  levelUp: boolean;
  newLevel?: number;
}

/**
 * 用户等级信息
 */
export interface UserLevelInfo {
  level: number;
  currentExp: number;
  nextLevelExp: number;
  expPercent: number;
  totalStars: number;
}

/**
 * 积分服务类
 */
export class ScoreService {
  private static instance: ScoreService | null = null;

  private constructor() {}

  /**
   * 获取单例
   */
  public static getInstance(): ScoreService {
    if (ScoreService.instance === null) {
      ScoreService.instance = new ScoreService();
    }
    return ScoreService.instance;
  }

  /**
   * 添加星星和经验值
   * @param stars 星星数量
   * @returns 奖励结果
   */
  public async addStars(stars: number): Promise<ScoreReward> {
    const userData = appStorage.getCurrentUser();
    if (!userData) {
      return { stars: 0, exp: 0, levelUp: false };
    }

    const oldLevel = userData.level;

    // 添加星星
    const success = await appStorage.addStars(stars);
    if (!success) {
      return { stars: 0, exp: 0, levelUp: false };
    }

    // 计算经验值
    const exp = stars * LevelConfig.STARS_TO_EXP_RATIO;

    // 获取更新后的用户数据
    const newUserData = appStorage.getCurrentUser();
    const levelUp = newUserData ? newUserData.level > oldLevel : false;

    return {
      stars: stars,
      exp: exp,
      levelUp: levelUp,
      newLevel: newUserData?.level
    };
  }

  /**
   * 获取数学题目分数
   */
  public getMathScore(difficulty: string): number {
    switch (difficulty) {
      case 'easy':
        return ScoreConfig.MATH_CORRECT_EASY;
      case 'medium':
        return ScoreConfig.MATH_CORRECT_MEDIUM;
      case 'hard':
        return ScoreConfig.MATH_CORRECT_HARD;
      default:
        return ScoreConfig.MATH_CORRECT_EASY;
    }
  }

  /**
   * 获取拼音学习分数
   */
  public getPinyinScore(isComplete: boolean): number {
    return isComplete ? ScoreConfig.PINYIN_SECTION_COMPLETE : ScoreConfig.PINYIN_NEXT_REWARD;
  }

  /**
   * 获取用户等级信息
   */
  public getUserLevelInfo(): UserLevelInfo | null {
    const userData = appStorage.getCurrentUser();
    if (!userData) return null;

    const nextLevelExp = this.calculateNextLevelExp(userData.level);
    const expPercent = Math.round((userData.totalExp / nextLevelExp) * 100);

    return {
      level: userData.level,
      currentExp: userData.totalExp,
      nextLevelExp: nextLevelExp,
      expPercent: expPercent,
      totalStars: userData.totalStars
    };
  }

  /**
   * 计算下一级所需经验值
   */
  public calculateNextLevelExp(currentLevel: number): number {
    return (currentLevel + 1) * LevelConfig.EXP_PER_LEVEL;
  }

  /**
   * 计算等级（根据总经验值）
   */
  public calculateLevel(totalExp: number): number {
    return Math.floor(totalExp / LevelConfig.EXP_PER_LEVEL) + 1;
  }

  /**
   * 检查是否升级
   */
  public checkLevelUp(oldExp: number, newExp: number): boolean {
    const oldLevel = this.calculateLevel(oldExp);
    const newLevel = this.calculateLevel(newExp);
    return newLevel > oldLevel;
  }

  /**
   * 获取等级标题
   */
  public getLevelTitle(level: number): string {
    if (level >= 50) return '学霸';
    if (level >= 40) return '优等生';
    if (level >= 30) return '好学生';
    if (level >= 20) return '进步之星';
    if (level >= 10) return '努力者';
    return '初学者';
  }

  /**
   * 计算星星排名（返回百分位）
   */
  public calculateStarRank(stars: number): number {
    // 简单的排名算法，实际可以根据所有用户数据计算
    if (stars >= 1000) return 99;
    if (stars >= 500) return 90;
    if (stars >= 200) return 75;
    if (stars >= 100) return 60;
    if (stars >= 50) return 40;
    return 20;
  }

  /**
   * 格式化积分变化消息
   */
  public formatScoreMessage(reward: ScoreReward): string {
    if (reward.levelUp) {
      return `🎉 恭喜升级到Lv.${reward.newLevel}！获得${reward.stars}⭐ +${reward.exp}经验`;
    } else {
      return `太棒了！获得${reward.stars}⭐ +${reward.exp}经验`;
    }
  }

  /**
   * 批量添加星星（用于成就解锁等）
   */
  public async batchAddStars(starsList: number[]): Promise<ScoreReward> {
    const totalStars = starsList.reduce((sum, stars) => sum + stars, 0);
    return await this.addStars(totalStars);
  }

  /**
   * 获取每日目标完成度
   */
  public getDailyGoalProgress(currentStars: number, dailyGoal: number = 20): number {
    return Math.min(Math.round((currentStars / dailyGoal) * 100), 100);
  }

  /**
   * 检查是否完成每日目标
   */
  public isDailyGoalCompleted(currentStars: number, dailyGoal: number = 20): boolean {
    return currentStars >= dailyGoal;
  }

  /**
   * 计算连续学习奖励
   */
  public calculateStreakBonus(streakDays: number): number {
    if (streakDays >= 30) return 10; // 连续30天奖励10星
    if (streakDays >= 14) return 5;  // 连续14天奖励5星
    if (streakDays >= 7) return 3;   // 连续7天奖励3星
    if (streakDays >= 3) return 1;   // 连续3天奖励1星
    return 0;
  }

  /**
   * 获取星星总数
   */
  public getTotalStars(): number {
    const userData = appStorage.getCurrentUser();
    return userData?.totalStars || 0;
  }

  /**
   * 获取总经验值
   */
  public getTotalExp(): number {
    const userData = appStorage.getCurrentUser();
    return userData?.totalExp || 0;
  }

  /**
   * 获取当前等级
   */
  public getCurrentLevel(): number {
    const userData = appStorage.getCurrentUser();
    return userData?.level || 1;
  }
}

// 导出单例
export const scoreService: ScoreService = ScoreService.getInstance();
