/**
 * 学习进度管理服务
 * 负责管理所有学习模块的进度、统计和数据同步
 */
import { appStorage, LearningProgress } from '../storage/AppStorageManager';
import { achievementManager } from '../storage/AchievementManager';
import { LearningModules } from '../common/Constants';

/**
 * 学习统计数据
 */
export interface LearningStats {
  moduleName: string;
  completedLessons: number;
  totalLessons: number;
  stars: number;
  progressPercent: number;
  lastStudyTime: number;
}

/**
 * 学习记录
 */
export interface LearningRecord {
  moduleName: string;
  lessonName: string;
  score: number;
  correctCount: number;
  totalCount: number;
  timestamp: number;
}

/**
 * 总学习统计数据
 */
export interface TotalStats {
  totalStars: number;
  totalCompletedLessons: number;
  moduleCount: number;
}

/**
 * 学习进度服务类
 */
export class LearningService {
  // 使用静态初始化 - 线程安全且简洁
  private static readonly instance: LearningService = new LearningService();

  private constructor() {
    // 防止外部实例化
  }

  /**
   * 获取单例实例
   * @returns LearningService 单例对象
   */
  public static getInstance(): LearningService {
    return LearningService.instance;
  }

  /**
   * 获取模块学习进度
   */
  public async getModuleProgress(moduleName: string): Promise<LearningProgress | null> {
    return await appStorage.getLearningProgress(moduleName);
  }

  /**
   * 获取所有模块学习进度
   */
  public async getAllProgress(): Promise<LearningProgress[]> {
    return await appStorage.getAllLearningProgress();
  }

  /**
   * 获取学习统计数据
   */
  public async getModuleStats(moduleName: string, totalLessons: number): Promise<LearningStats> {
    const progress = await this.getModuleProgress(moduleName);

    if (!progress) {
      return {
        moduleName: moduleName,
        completedLessons: 0,
        totalLessons: totalLessons,
        stars: 0,
        progressPercent: 0,
        lastStudyTime: 0
      };
    }

    return {
      moduleName: moduleName,
      completedLessons: progress.completedLessons,
      totalLessons: totalLessons,
      stars: progress.stars,
      progressPercent: Math.round((progress.completedLessons / totalLessons) * 100),
      lastStudyTime: progress.lastStudyTime
    };
  }

  /**
   * 完成一节课程
   */
  public async completeLesson(
    moduleName: string,
    starsEarned: number,
    lessonName?: string
  ): Promise<boolean> {
    try {
      // 保存进度和星星
      const success = await appStorage.completeLesson(moduleName, starsEarned);

      if (success) {
        // 检查成就更新
        await achievementManager.checkAndUpdateAchievements();

        console.info(`LearningService: 完成课程 - ${moduleName}${lessonName ? '/' + lessonName : ''}, 获得${starsEarned}颗星`);
      }

      return success;
    } catch (err) {
      console.error('LearningService: 完成课程失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 记录学习活动（答题、练习等）
   */
  public recordLearningActivity(
    moduleName: string,
    lessonName: string,
    score: number,
    correctCount: number,
    totalCount: number
  ): LearningRecord {
    const record: LearningRecord = {
      moduleName: moduleName,
      lessonName: lessonName,
      score: score,
      correctCount: correctCount,
      totalCount: totalCount,
      timestamp: Date.now()
    };

    console.info('LearningService: 记录学习活动', JSON.stringify(record));
    return record;
  }

  /**
   * 计算正确率
   */
  public calculateAccuracy(correctCount: number, totalCount: number): number {
    if (totalCount === 0) return 0;
    return Math.round((correctCount / totalCount) * 100);
  }

  /**
   * 判断是否需要保存进度
   * @param currentCount 当前完成数量
   * @param saveInterval 保存间隔
   */
  public shouldSaveProgress(currentCount: number, saveInterval: number): boolean {
    return currentCount > 0 && currentCount % saveInterval === 0;
  }

  /**
   * 获取总学习统计
   */
  public async getTotalStats(): Promise<TotalStats> {
    const allProgress = await this.getAllProgress();

    let totalStars = 0;
    let totalCompletedLessons = 0;

    for (const progress of allProgress) {
      totalStars += progress.stars;
      totalCompletedLessons += progress.completedLessons;
    }

    return {
      totalStars: totalStars,
      totalCompletedLessons: totalCompletedLessons,
      moduleCount: allProgress.length
    };
  }

  /**
   * 检查模块是否已完成
   */
  public async isModuleCompleted(moduleName: string, totalLessons: number): Promise<boolean> {
    const progress = await this.getModuleProgress(moduleName);
    if (!progress) return false;
    return progress.completedLessons >= totalLessons;
  }

  /**
   * 获取最近学习的模块
   */
  public async getRecentModules(limit: number = 3): Promise<LearningProgress[]> {
    const allProgress = await this.getAllProgress();

    // 按最后学习时间排序
    allProgress.sort((a, b) => b.lastStudyTime - a.lastStudyTime);

    return allProgress.slice(0, limit);
  }

  /**
   * 重置模块进度（用于重新学习）
   */
  public async resetModuleProgress(moduleName: string): Promise<boolean> {
    try {
      const emptyProgress = new LearningProgress(moduleName, 0, 0, 0, Date.now());
      return await appStorage.updateLearningProgress(emptyProgress);
    } catch (err) {
      console.error('LearningService: 重置进度失败', JSON.stringify(err));
      return false;
    }
  }
}

// 导出单例
export const learningService: LearningService = LearningService.getInstance();
