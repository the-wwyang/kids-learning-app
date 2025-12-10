// 成就系统管理器 - 管理成就解锁、追踪进度
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { appStorage } from './AppStorageManager';

/**
 * 成就类型枚举
 */
export enum AchievementType {
  LEARNING = 'learning',     // 学习相关
  GAMING = 'gaming',         // 游戏相关
  SOCIAL = 'social',         // 社交相关
  STREAK = 'streak',         // 连续相关
  MILESTONE = 'milestone'    // 里程碑
}

/**
 * 成就数据类
 */
export class Achievement {
  id: string;                // 成就ID
  icon: string;              // 图标emoji
  name: string;              // 成就名称
  description: string;       // 成就描述
  type: AchievementType;     // 成就类型
  unlocked: boolean;         // 是否解锁
  progress: number;          // 当前进度
  target: number;            // 目标进度
  reward: number;            // 奖励星星数
  unlockTime: number;        // 解锁时间戳

  constructor(
    id: string,
    icon: string,
    name: string,
    description: string,
    type: AchievementType,
    unlocked: boolean = false,
    progress: number = 0,
    target: number = 1,
    reward: number = 10,
    unlockTime: number = 0
  ) {
    this.id = id;
    this.icon = icon;
    this.name = name;
    this.description = description;
    this.type = type;
    this.unlocked = unlocked;
    this.progress = progress;
    this.target = target;
    this.reward = reward;
    this.unlockTime = unlockTime;
  }
}

/**
 * 成就解锁事件
 */
export class AchievementUnlockedEvent {
  achievement: Achievement;
  message: string;

  constructor(achievement: Achievement, message: string) {
    this.achievement = achievement;
    this.message = message;
  }
}

/**
 * 成就管理器
 */
export class AchievementManager {
  private static instance: AchievementManager | null = null;
  private dataPreferences: preferences.Preferences | null = null;
  private static readonly STORE_NAME: string = 'achievement_storage';
  private static readonly ACHIEVEMENTS_KEY: string = 'achievements';

  // 预定义的所有成就
  private allAchievements: Achievement[] = [];

  private constructor() {
    this.initializeAchievements();
  }

  /**
   * 获取单例
   */
  public static getInstance(): AchievementManager {
    if (AchievementManager.instance === null) {
      AchievementManager.instance = new AchievementManager();
    }
    return AchievementManager.instance;
  }

  /**
   * 初始化预定义成就列表
   */
  private initializeAchievements(): void {
    this.allAchievements = [
      // 学习类成就
      new Achievement(
        'first_lesson',
        '🎓',
        '初次学习',
        '完成第一节课程',
        AchievementType.LEARNING,
        false, 0, 1, 5
      ),
      new Achievement(
        'pinyin_master',
        '📝',
        '拼音达人',
        '完成所有拼音课程',
        AchievementType.LEARNING,
        false, 0, 20, 50
      ),
      new Achievement(
        'math_genius',
        '🔢',
        '数学天才',
        '完成所有数学课程',
        AchievementType.LEARNING,
        false, 0, 30, 50
      ),
      new Achievement(
        'drawing_artist',
        '🎨',
        '小画家',
        '完成10幅绘画作品',
        AchievementType.LEARNING,
        false, 0, 10, 30
      ),

      // 连续学习成就
      new Achievement(
        'streak_3',
        '🔥',
        '三日坚持',
        '连续学习3天',
        AchievementType.STREAK,
        false, 0, 3, 15
      ),
      new Achievement(
        'streak_7',
        '⭐',
        '一周坚持',
        '连续学习7天',
        AchievementType.STREAK,
        false, 0, 7, 30
      ),
      new Achievement(
        'streak_30',
        '🌟',
        '全勤宝宝',
        '连续学习30天',
        AchievementType.STREAK,
        false, 0, 30, 100
      ),

      // 游戏类成就
      new Achievement(
        'game_first_win',
        '🎮',
        '初次胜利',
        '第一次游戏获胜',
        AchievementType.GAMING,
        false, 0, 1, 5
      ),
      new Achievement(
        'memory_master',
        '🃏',
        '记忆大师',
        '记忆翻牌游戏得分超过1000',
        AchievementType.GAMING,
        false, 0, 1000, 30
      ),

      // 里程碑成就
      new Achievement(
        'stars_100',
        '💫',
        '星星收集者',
        '累计获得100颗星星',
        AchievementType.MILESTONE,
        false, 0, 100, 20
      ),
      new Achievement(
        'stars_500',
        '🌠',
        '星星富翁',
        '累计获得500颗星星',
        AchievementType.MILESTONE,
        false, 0, 500, 50
      ),
      new Achievement(
        'level_10',
        '🚀',
        '进步神速',
        '达到10级',
        AchievementType.MILESTONE,
        false, 0, 10, 50
      )
    ];
  }

  /**
   * 初始化
   */
  public async init(context: common.UIAbilityContext): Promise<void> {
    try {
      this.dataPreferences = await preferences.getPreferences(context, AchievementManager.STORE_NAME);
      console.info('AchievementManager: 初始化成功');
    } catch (err) {
      console.error('AchievementManager: 初始化失败', JSON.stringify(err));
    }
  }

  /**
   * 获取用户的所有成就
   */
  public async getUserAchievements(): Promise<Achievement[]> {
    const currentUser = appStorage.getCurrentUser();
    if (this.dataPreferences === null || currentUser === null) {
      return this.allAchievements.slice();
    }

    try {
      const username = currentUser.username;
      const key = `${AchievementManager.ACHIEVEMENTS_KEY}_${username}`;

      const achievementsJson = await this.dataPreferences.get(key, '{}') as string;
      const achievementsObj: Record<string, object> = JSON.parse(achievementsJson) as Record<string, object>;

      // 合并预定义成就和用户成就数据
      const result: Achievement[] = [];
      for (let i = 0; i < this.allAchievements.length; i++) {
        const achievement = this.allAchievements[i];
        const userData = achievementsObj[achievement.id];

        if (userData) {
          const data = userData as Record<string, string | number | boolean>;
          result.push(new Achievement(
            achievement.id,
            achievement.icon,
            achievement.name,
            achievement.description,
            achievement.type as AchievementType,
            data['unlocked'] as boolean,
            data['progress'] as number,
            achievement.target,
            achievement.reward,
            data['unlockTime'] as number
          ));
        } else {
          result.push(achievement);
        }
      }

      return result;
    } catch (err) {
      console.error('AchievementManager: 获取用户成就失败', JSON.stringify(err));
      return this.allAchievements.slice();
    }
  }

  /**
   * 保存用户成就
   */
  private async saveUserAchievements(achievements: Achievement[]): Promise<boolean> {
    const currentUser = appStorage.getCurrentUser();
    if (this.dataPreferences === null || currentUser === null) {
      return false;
    }

    try {
      const username = currentUser.username;
      const key = `${AchievementManager.ACHIEVEMENTS_KEY}_${username}`;

      const achievementsObj: Record<string, object> = {};
      for (let i = 0; i < achievements.length; i++) {
        const achievement = achievements[i];
        const achievementRecord: Record<string, string | number | boolean> = {
          'unlocked': achievement.unlocked,
          'progress': achievement.progress,
          'unlockTime': achievement.unlockTime
        };
        achievementsObj[achievement.id] = achievementRecord;
      }

      await this.dataPreferences.put(key, JSON.stringify(achievementsObj));
      await this.dataPreferences.flush();
      return true;
    } catch (err) {
      console.error('AchievementManager: 保存用户成就失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 检查并更新成就进度
   */
  public async checkAndUpdateAchievements(): Promise<AchievementUnlockedEvent[]> {
    const currentUser = appStorage.getCurrentUser();
    if (currentUser === null) {
      return [];
    }

    const achievements = await this.getUserAchievements();
    const unlockedEvents: AchievementUnlockedEvent[] = [];

    // 检查各类成就
    for (let i = 0; i < achievements.length; i++) {
      const achievement = achievements[i];
      if (achievement.unlocked) {
        continue; // 已解锁的跳过
      }

      let shouldUnlock = false;

      // 根据成就ID检查条件
      switch (achievement.id) {
        case 'first_lesson':
          // 完成任意一节课
          const allProgress = await appStorage.getAllLearningProgress();
          let totalCompleted = 0;
          for (let j = 0; j < allProgress.length; j++) {
            totalCompleted += allProgress[j].completedLessons;
          }
          achievement.progress = Math.min(totalCompleted, 1);
          shouldUnlock = totalCompleted >= 1;
          break;

        case 'pinyin_master':
          // 完成所有拼音课程
          const pinyinProgress = await appStorage.getLearningProgress('拼音');
          if (pinyinProgress) {
            achievement.progress = pinyinProgress.completedLessons;
            shouldUnlock = pinyinProgress.completedLessons >= 20;
          }
          break;

        case 'math_genius':
          // 完成所有数学课程
          const mathProgress = await appStorage.getLearningProgress('数学');
          if (mathProgress) {
            achievement.progress = mathProgress.completedLessons;
            shouldUnlock = mathProgress.completedLessons >= 30;
          }
          break;

        case 'drawing_artist':
          // 完成10幅绘画 - 需要从DrawingManager获取
          // 这里暂时用进度代替,实际需要读取绘画作品数量
          break;

        case 'streak_3':
        case 'streak_7':
        case 'streak_30':
          // 连续学习天数
          achievement.progress = currentUser.streakDays;
          shouldUnlock = currentUser.streakDays >= achievement.target;
          break;

        case 'stars_100':
        case 'stars_500':
          // 星星数量
          achievement.progress = currentUser.totalStars;
          shouldUnlock = currentUser.totalStars >= achievement.target;
          break;

        case 'level_10':
          // 等级
          achievement.progress = currentUser.level;
          shouldUnlock = currentUser.level >= achievement.target;
          break;
      }

      // 解锁成就
      if (shouldUnlock) {
        achievement.unlocked = true;
        achievement.unlockTime = Date.now();

        // 奖励星星
        await appStorage.addStars(achievement.reward);

        // 添加解锁事件
        unlockedEvents.push(new AchievementUnlockedEvent(
          achievement,
          `恭喜解锁成就「${achievement.name}」!获得${achievement.reward}颗星星⭐`
        ));
      }
    }

    // 保存更新后的成就
    await this.saveUserAchievements(achievements);

    return unlockedEvents;
  }

  /**
   * 手动更新特定成就进度(用于游戏等)
   */
  public async updateAchievementProgress(
    achievementId: string,
    progress: number
  ): Promise<AchievementUnlockedEvent | null> {
    const achievements = await this.getUserAchievements();
    let targetAchievement: Achievement | null = null;

    for (let i = 0; i < achievements.length; i++) {
      if (achievements[i].id === achievementId) {
        targetAchievement = achievements[i];
        break;
      }
    }

    if (targetAchievement === null || targetAchievement.unlocked) {
      return null;
    }

    targetAchievement.progress = progress;

    if (targetAchievement.progress >= targetAchievement.target) {
      targetAchievement.unlocked = true;
      targetAchievement.unlockTime = Date.now();

      // 奖励星星
      await appStorage.addStars(targetAchievement.reward);

      // 保存
      await this.saveUserAchievements(achievements);

      return new AchievementUnlockedEvent(
        targetAchievement,
        `恭喜解锁成就「${targetAchievement.name}」!获得${targetAchievement.reward}颗星星⭐`
      );
    }

    // 保存进度
    await this.saveUserAchievements(achievements);
    return null;
  }

  /**
   * 获取已解锁成就数量
   */
  public async getUnlockedCount(): Promise<number> {
    const achievements = await this.getUserAchievements();
    let count = 0;
    for (let i = 0; i < achievements.length; i++) {
      if (achievements[i].unlocked) {
        count++;
      }
    }
    return count;
  }
}

// 导出单例
export const achievementManager: AchievementManager = AchievementManager.getInstance();
