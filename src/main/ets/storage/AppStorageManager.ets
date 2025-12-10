// 全局状态管理器 - 管理用户数据、学习进度、成就等
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

/**
 * 用户数据类
 */
export class UserData {
  username: string = '';
  nickname: string = '';
  avatar: string = '👧'; // 默认头像emoji
  level: number = 1;
  totalStars: number = 0;
  totalExp: number = 0;
  streakDays: number = 0;
  lastLoginDate: string = '';
  createDate: string = '';

  constructor(
    username: string,
    nickname: string,
    avatar: string = '👧',
    level: number = 1,
    totalStars: number = 0,
    totalExp: number = 0,
    streakDays: number = 0,
    lastLoginDate: string = '',
    createDate: string = ''
  ) {
    this.username = username;
    this.nickname = nickname;
    this.avatar = avatar;
    this.level = level;
    this.totalStars = totalStars;
    this.totalExp = totalExp;
    this.streakDays = streakDays;
    this.lastLoginDate = lastLoginDate;
    this.createDate = createDate;
  }
}

/**
 * 学习进度数据
 */
export class LearningProgress {
  moduleName: string = '';     // 模块名称(拼音/数学/英语等)
  completedLessons: number = 0; // 完成课程数
  totalLessons: number = 0;     // 总课程数
  stars: number = 0;            // 本模块获得星星数
  lastStudyTime: number = 0;    // 最后学习时间戳

  constructor(
    moduleName: string,
    completedLessons: number = 0,
    totalLessons: number = 0,
    stars: number = 0,
    lastStudyTime: number = 0
  ) {
    this.moduleName = moduleName;
    this.completedLessons = completedLessons;
    this.totalLessons = totalLessons;
    this.stars = stars;
    this.lastStudyTime = lastStudyTime;
  }
}

/**
 * 全局状态管理器
 */
export class AppStorageManager {
  private static instance: AppStorageManager | null = null;
  private dataPreferences: preferences.Preferences | null = null;
  private static readonly STORE_NAME: string = 'app_storage';
  private static readonly USER_DATA_KEY: string = 'current_user_data';
  private static readonly LEARNING_PROGRESS_KEY: string = 'learning_progress';
  private static readonly ACHIEVEMENTS_KEY: string = 'achievements';

  // 缓存的当前用户数据
  private currentUserData: UserData | null = null;

  private constructor() {}

  /**
   * 获取单例
   */
  public static getInstance(): AppStorageManager {
    if (AppStorageManager.instance === null) {
      AppStorageManager.instance = new AppStorageManager();
    }
    return AppStorageManager.instance;
  }

  /**
   * 初始化
   */
  public async init(context: common.UIAbilityContext): Promise<void> {
    try {
      this.dataPreferences = await preferences.getPreferences(context, AppStorageManager.STORE_NAME);
      console.info('AppStorageManager: 初始化成功');
    } catch (err) {
      console.error('AppStorageManager: 初始化失败', JSON.stringify(err));
    }
  }

  /**
   * 设置当前用户
   */
  public async setCurrentUser(username: string, nickname: string): Promise<boolean> {
    if (this.dataPreferences === null) {
      return false;
    }

    try {
      // 尝试加载现有用户数据
      const existingData = await this.loadUserData(username);

      if (existingData) {
        // 更新最后登录日期和连续天数
        const today = this.getTodayString();
        const yesterday = this.getYesterdayString();

        if (existingData.lastLoginDate === yesterday) {
          // 连续登录
          existingData.streakDays++;
        } else if (existingData.lastLoginDate !== today) {
          // 中断了连续登录
          existingData.streakDays = 1;
        }
        // 如果是今天已经登录过,不改变streakDays

        existingData.lastLoginDate = today;
        this.currentUserData = existingData;
      } else {
        // 创建新用户数据
        const today = this.getTodayString();
        this.currentUserData = new UserData(
          username,
          nickname,
          '👧',
          1,
          0,
          0,
          1,
          today,
          today
        );
      }

      // 保存用户数据
      return await this.saveCurrentUserData();
    } catch (err) {
      console.error('AppStorageManager: 设置当前用户失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 获取今天的日期字符串 YYYY-MM-DD
   */
  private getTodayString(): string {
    const date = new Date();
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  /**
   * 获取昨天的日期字符串
   */
  private getYesterdayString(): string {
    const date = new Date();
    date.setDate(date.getDate() - 1);
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  /**
   * 加载用户数据
   */
  private async loadUserData(username: string): Promise<UserData | null> {
    if (this.dataPreferences === null) {
      return null;
    }

    try {
      const dataJson = await this.dataPreferences.get(
        `${AppStorageManager.USER_DATA_KEY}_${username}`,
        ''
      ) as string;

      if (dataJson === '') {
        return null;
      }

      const dataObj = JSON.parse(dataJson) as Record<string, string | number>;
      return new UserData(
        dataObj['username'] as string,
        dataObj['nickname'] as string,
        dataObj['avatar'] as string,
        dataObj['level'] as number,
        dataObj['totalStars'] as number,
        dataObj['totalExp'] as number,
        dataObj['streakDays'] as number,
        dataObj['lastLoginDate'] as string,
        dataObj['createDate'] as string
      );
    } catch (err) {
      console.error('AppStorageManager: 加载用户数据失败', JSON.stringify(err));
      return null;
    }
  }

  /**
   * 保存当前用户数据
   */
  private async saveCurrentUserData(): Promise<boolean> {
    if (this.dataPreferences === null || this.currentUserData === null) {
      return false;
    }

    try {
      const dataRecord: Record<string, string | number> = {
        'username': this.currentUserData.username,
        'nickname': this.currentUserData.nickname,
        'avatar': this.currentUserData.avatar,
        'level': this.currentUserData.level,
        'totalStars': this.currentUserData.totalStars,
        'totalExp': this.currentUserData.totalExp,
        'streakDays': this.currentUserData.streakDays,
        'lastLoginDate': this.currentUserData.lastLoginDate,
        'createDate': this.currentUserData.createDate
      };

      await this.dataPreferences.put(
        `${AppStorageManager.USER_DATA_KEY}_${this.currentUserData.username}`,
        JSON.stringify(dataRecord)
      );
      await this.dataPreferences.flush();
      return true;
    } catch (err) {
      console.error('AppStorageManager: 保存用户数据失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 获取当前用户数据
   */
  public getCurrentUser(): UserData | null {
    return this.currentUserData;
  }

  /**
   * 增加星星
   */
  public async addStars(count: number): Promise<boolean> {
    if (this.currentUserData === null) {
      return false;
    }

    this.currentUserData.totalStars += count;

    // 增加经验值(1星星=10经验)
    this.currentUserData.totalExp += count * 10;

    // 检查是否升级(每500经验升1级)
    const newLevel = Math.floor(this.currentUserData.totalExp / 500) + 1;
    if (newLevel > this.currentUserData.level) {
      this.currentUserData.level = newLevel;
    }

    return await this.saveCurrentUserData();
  }

  /**
   * 更新学习进度
   */
  public async updateLearningProgress(progress: LearningProgress): Promise<boolean> {
    if (this.dataPreferences === null || this.currentUserData === null) {
      return false;
    }

    try {
      const username = this.currentUserData.username;
      const key = `${AppStorageManager.LEARNING_PROGRESS_KEY}_${username}`;

      // 加载现有进度
      const progressJson = await this.dataPreferences.get(key, '{}') as string;
      const progressObj: Record<string, object> = JSON.parse(progressJson) as Record<string, object>;

      // 更新进度
      const progressRecord: Record<string, string | number> = {
        'moduleName': progress.moduleName,
        'completedLessons': progress.completedLessons,
        'totalLessons': progress.totalLessons,
        'stars': progress.stars,
        'lastStudyTime': progress.lastStudyTime
      };
      progressObj[progress.moduleName] = progressRecord;

      // 保存
      await this.dataPreferences.put(key, JSON.stringify(progressObj));
      await this.dataPreferences.flush();
      return true;
    } catch (err) {
      console.error('AppStorageManager: 更新学习进度失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 获取学习进度
   */
  public async getLearningProgress(moduleName: string): Promise<LearningProgress | null> {
    if (this.dataPreferences === null || this.currentUserData === null) {
      return null;
    }

    try {
      const username = this.currentUserData.username;
      const key = `${AppStorageManager.LEARNING_PROGRESS_KEY}_${username}`;

      const progressJson = await this.dataPreferences.get(key, '{}') as string;
      const progressObj: Record<string, object> = JSON.parse(progressJson) as Record<string, object>;

      if (progressObj[moduleName]) {
        const data = progressObj[moduleName] as Record<string, string | number>;
        return new LearningProgress(
          data['moduleName'] as string,
          data['completedLessons'] as number,
          data['totalLessons'] as number,
          data['stars'] as number,
          data['lastStudyTime'] as number
        );
      }

      return null;
    } catch (err) {
      console.error('AppStorageManager: 获取学习进度失败', JSON.stringify(err));
      return null;
    }
  }

  /**
   * 获取所有学习进度
   */
  public async getAllLearningProgress(): Promise<LearningProgress[]> {
    if (this.dataPreferences === null || this.currentUserData === null) {
      return [];
    }

    try {
      const username = this.currentUserData.username;
      const key = `${AppStorageManager.LEARNING_PROGRESS_KEY}_${username}`;

      const progressJson = await this.dataPreferences.get(key, '{}') as string;
      const progressObj: Record<string, object> = JSON.parse(progressJson) as Record<string, object>;

      const result: LearningProgress[] = [];
      const keys = Object.keys(progressObj);
      for (let i = 0; i < keys.length; i++) {
        const moduleName = keys[i];
        const data = progressObj[moduleName] as Record<string, string | number>;
        result.push(new LearningProgress(
          data['moduleName'] as string,
          data['completedLessons'] as number,
          data['totalLessons'] as number,
          data['stars'] as number,
          data['lastStudyTime'] as number
        ));
      }

      return result;
    } catch (err) {
      console.error('AppStorageManager: 获取所有学习进度失败', JSON.stringify(err));
      return [];
    }
  }

  /**
   * 完成一节课
   */
  public async completeLesson(moduleName: string, starsEarned: number): Promise<boolean> {
    // 获取当前进度
    let progress = await this.getLearningProgress(moduleName);

    if (progress === null) {
      // 创建新进度
      progress = new LearningProgress(moduleName, 0, 0, 0, 0);
    }

    // 更新进度
    progress.completedLessons++;
    progress.stars += starsEarned;
    progress.lastStudyTime = Date.now();

    // 保存进度
    const progressSaved = await this.updateLearningProgress(progress);

    // 增加总星星数
    const starsSaved = await this.addStars(starsEarned);

    return progressSaved && starsSaved;
  }

  /**
   * 清除当前用户(登出)
   */
  public clearCurrentUser(): void {
    this.currentUserData = null;
  }
}

// 导出单例
export const appStorage: AppStorageManager = AppStorageManager.getInstance();
