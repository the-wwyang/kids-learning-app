/**
 * 成就数据持久化服务
 * 负责成就进度的保存和加载
 */
import { dataStorage } from './DataStorageManager';
import { Achievement, AchievementService } from '../services/AchievementService';

/**
 * 成就存储服务类
 */
export class AchievementStorageService {
  private static readonly STORE_NAME = 'achievements';
  private static readonly KEY_ACHIEVEMENTS = 'user_achievements';
  private static readonly KEY_LAST_SYNC = 'last_sync_time';

  /**
   * 保存成就数据
   * @param achievements 成就列表
   */
  static async saveAchievements(achievements: Achievement[]): Promise<void> {
    try {
      await dataStorage.saveObject(
        AchievementStorageService.STORE_NAME,
        AchievementStorageService.KEY_ACHIEVEMENTS,
        achievements
      );

      // 记录同步时间
      await dataStorage.saveString(
        AchievementStorageService.STORE_NAME,
        AchievementStorageService.KEY_LAST_SYNC,
        new Date().toISOString()
      );

      console.log(`[AchievementStorage] Saved ${achievements.length} achievements`);
    } catch (error) {
      console.error('[AchievementStorage] Failed to save achievements:', error);
      throw error;
    }
  }

  /**
   * 加载成就数据
   * @returns 成就列表，如果没有保存数据则返回初始化数据
   */
  static async loadAchievements(): Promise<Achievement[]> {
    try {
      // 先检查是否有保存的数据
      const hasData = await dataStorage.has(
        AchievementStorageService.STORE_NAME,
        AchievementStorageService.KEY_ACHIEVEMENTS
      );

      if (!hasData) {
        console.log('[AchievementStorage] No saved data, initializing default achievements');
        return AchievementService.initializeAchievements();
      }

      // 加载保存的数据
      const savedAchievements = await dataStorage.getObject<Achievement[]>(
        AchievementStorageService.STORE_NAME,
        AchievementStorageService.KEY_ACHIEVEMENTS,
        []
      );

      console.log(`[AchievementStorage] Loaded ${savedAchievements.length} achievements`);
      return savedAchievements;
    } catch (error) {
      console.error('[AchievementStorage] Failed to load achievements:', error);
      // 出错时返回初始化数据
      return AchievementService.initializeAchievements();
    }
  }

  /**
   * 更新单个成就
   * @param achievement 成就对象
   */
  static async updateAchievement(achievement: Achievement): Promise<void> {
    try {
      // 加载所有成就
      const achievements = await AchievementStorageService.loadAchievements();

      // 查找并更新
      const index = achievements.findIndex(a => a.id === achievement.id);
      if (index >= 0) {
        achievements[index] = achievement;
        await AchievementStorageService.saveAchievements(achievements);
        console.log(`[AchievementStorage] Updated achievement: ${achievement.id}`);
      } else {
        console.warn(`[AchievementStorage] Achievement not found: ${achievement.id}`);
      }
    } catch (error) {
      console.error('[AchievementStorage] Failed to update achievement:', error);
      throw error;
    }
  }

  /**
   * 解锁成就
   * @param achievementId 成就ID
   */
  static async unlockAchievement(achievementId: string): Promise<void> {
    try {
      const achievements = await AchievementStorageService.loadAchievements();
      const achievement = achievements.find(a => a.id === achievementId);

      if (achievement && !achievement.isUnlocked) {
        const unlockedAchievement = AchievementService.unlockAchievement(achievement);
        await AchievementStorageService.updateAchievement(unlockedAchievement);
        console.log(`[AchievementStorage] Unlocked achievement: ${achievementId}`);
      }
    } catch (error) {
      console.error('[AchievementStorage] Failed to unlock achievement:', error);
      throw error;
    }
  }

  /**
   * 批量解锁成就
   * @param achievementIds 成就ID列表
   */
  static async unlockAchievements(achievementIds: string[]): Promise<void> {
    try {
      const achievements = await AchievementStorageService.loadAchievements();
      let updated = false;

      for (let i = 0; i < achievementIds.length; i++) {
        const id = achievementIds[i];
        const achievement = achievements.find(a => a.id === id);

        if (achievement && !achievement.isUnlocked) {
          const unlockedAchievement = AchievementService.unlockAchievement(achievement);
          const index = achievements.findIndex(a => a.id === id);
          if (index >= 0) {
            achievements[index] = unlockedAchievement;
            updated = true;
          }
        }
      }

      if (updated) {
        await AchievementStorageService.saveAchievements(achievements);
        console.log(`[AchievementStorage] Unlocked ${achievementIds.length} achievements`);
      }
    } catch (error) {
      console.error('[AchievementStorage] Failed to unlock achievements:', error);
      throw error;
    }
  }

  /**
   * 更新成就进度
   * @param achievementId 成就ID
   * @param progress 当前进度
   */
  static async updateProgress(achievementId: string, progress: number): Promise<void> {
    try {
      const achievements = await AchievementStorageService.loadAchievements();
      const achievement = achievements.find(a => a.id === achievementId);

      if (achievement) {
        const updatedAchievement = AchievementService.updateProgress(achievement, progress);
        await AchievementStorageService.updateAchievement(updatedAchievement);
        console.log(`[AchievementStorage] Updated progress: ${achievementId} -> ${progress}`);
      }
    } catch (error) {
      console.error('[AchievementStorage] Failed to update progress:', error);
      throw error;
    }
  }

  /**
   * 重置所有成就（用于测试）
   */
  static async resetAllAchievements(): Promise<void> {
    try {
      await dataStorage.clear(AchievementStorageService.STORE_NAME);
      console.log('[AchievementStorage] All achievements reset');
    } catch (error) {
      console.error('[AchievementStorage] Failed to reset achievements:', error);
      throw error;
    }
  }

  /**
   * 获取最后同步时间
   * @returns ISO时间字符串
   */
  static async getLastSyncTime(): Promise<string> {
    try {
      return await dataStorage.getString(
        AchievementStorageService.STORE_NAME,
        AchievementStorageService.KEY_LAST_SYNC,
        ''
      );
    } catch (error) {
      console.error('[AchievementStorage] Failed to get last sync time:', error);
      return '';
    }
  }
}
