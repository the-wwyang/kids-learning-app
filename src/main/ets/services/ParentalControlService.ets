/**
 * 家长控制服务
 * 提供学习时长统计、使用时间限制、每日学习报告等家长控制功能
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { StorageKeys } from '../common/Constants';

/**
 * 使用时长记录
 */
export interface UsageRecord {
  date: string;              // 日期 YYYY-MM-DD
  totalMinutes: number;      // 总使用分钟数
  sessionCount: number;      // 使用次数
  lastSessionEnd: number;    // 最后一次使用结束时间戳
}

/**
 * 学习统计
 */
export interface LearningStats {
  date: string;
  moduleName: string;
  minutes: number;
  questionsAnswered: number;
  correctCount: number;
  starsEarned: number;
}

/**
 * 每日报告
 */
export interface DailyReport {
  date: string;
  totalMinutes: number;
  modulesStudied: string[];
  totalQuestions: number;
  totalCorrect: number;
  starsEarned: number;
  achievements: string[];
}

/**
 * 时间限制配置
 */
export interface TimeLimitConfig {
  enabled: boolean;
  dailyLimitMinutes: number;      // 每日限制分钟数
  sessionLimitMinutes: number;    // 单次限制分钟数
  restRequiredMinutes: number;    // 必须休息分钟数
  allowedTimeRanges: TimeRange[]; // 允许使用的时间段
}

/**
 * 时间段
 */
export interface TimeRange {
  startHour: number;
  startMinute: number;
  endHour: number;
  endMinute: number;
}

/**
 * 家长控制服务类
 */
export class ParentalControlService {
  private static instance: ParentalControlService | null = null;
  private dataPreferences: preferences.Preferences | null = null;
  private sessionStartTime: number = 0;
  private currentSessionMinutes: number = 0;

  private static readonly USAGE_RECORDS_KEY = 'usage_records';
  private static readonly LEARNING_STATS_KEY = 'learning_stats';
  private static readonly TIME_LIMIT_CONFIG_KEY = 'time_limit_config';

  private constructor() {}

  /**
   * 获取单例
   */
  public static getInstance(): ParentalControlService {
    if (ParentalControlService.instance === null) {
      ParentalControlService.instance = new ParentalControlService();
    }
    return ParentalControlService.instance;
  }

  /**
   * 初始化服务
   */
  public async init(context: common.UIAbilityContext): Promise<void> {
    try {
      this.dataPreferences = await preferences.getPreferences(context, StorageKeys.APP_STORAGE);
      console.info('ParentalControlService: 初始化成功');

      // 启动会话
      this.startSession();
    } catch (err) {
      console.error('ParentalControlService: 初始化失败', JSON.stringify(err));
    }
  }

  /**
   * 启动学习会话
   */
  public startSession(): void {
    this.sessionStartTime = Date.now();
    this.currentSessionMinutes = 0;
    console.info('ParentalControlService: 会话开始');
  }

  /**
   * 结束学习会话
   */
  public async endSession(): Promise<void> {
    if (this.sessionStartTime === 0) return;

    const duration = Math.floor((Date.now() - this.sessionStartTime) / 60000); // 分钟
    await this.recordUsage(duration);

    this.sessionStartTime = 0;
    this.currentSessionMinutes = 0;
    console.info('ParentalControlService: 会话结束', duration);
  }

  /**
   * 获取当前会话时长（分钟）
   */
  public getCurrentSessionMinutes(): number {
    if (this.sessionStartTime === 0) return 0;
    return Math.floor((Date.now() - this.sessionStartTime) / 60000);
  }

  /**
   * 记录使用时长
   */
  private async recordUsage(minutes: number): Promise<void> {
    if (!this.dataPreferences) return;

    try {
      const today = this.getTodayString();
      const records = await this.getUsageRecords();

      const existingRecord = records.find(r => r.date === today);

      if (existingRecord) {
        existingRecord.totalMinutes += minutes;
        existingRecord.sessionCount++;
        existingRecord.lastSessionEnd = Date.now();
      } else {
        records.push({
          date: today,
          totalMinutes: minutes,
          sessionCount: 1,
          lastSessionEnd: Date.now()
        });
      }

      // 只保留最近30天的记录
      const filteredRecords = records.slice(-30);

      await this.dataPreferences.put(
        ParentalControlService.USAGE_RECORDS_KEY,
        JSON.stringify(filteredRecords)
      );
      await this.dataPreferences.flush();
    } catch (err) {
      console.error('ParentalControlService: 记录使用时长失败', JSON.stringify(err));
    }
  }

  /**
   * 获取使用记录
   */
  private async getUsageRecords(): Promise<UsageRecord[]> {
    if (!this.dataPreferences) return [];

    try {
      const recordsJson = await this.dataPreferences.get(
        ParentalControlService.USAGE_RECORDS_KEY,
        '[]'
      ) as string;

      return JSON.parse(recordsJson) as UsageRecord[];
    } catch (err) {
      console.error('ParentalControlService: 获取使用记录失败', JSON.stringify(err));
      return [];
    }
  }

  /**
   * 获取今日使用时长（分钟）
   */
  public async getTodayUsageMinutes(): Promise<number> {
    const today = this.getTodayString();
    const records = await this.getUsageRecords();
    const todayRecord = records.find(r => r.date === today);

    const recordedMinutes = todayRecord?.totalMinutes || 0;
    const currentSessionMinutes = this.getCurrentSessionMinutes();

    return recordedMinutes + currentSessionMinutes;
  }

  /**
   * 获取本周使用时长（分钟）
   */
  public async getWeekUsageMinutes(): Promise<number> {
    const records = await this.getUsageRecords();
    const weekAgo = this.getDaysAgoString(7);

    return records
      .filter(r => r.date >= weekAgo)
      .reduce((sum, r) => sum + r.totalMinutes, 0);
  }

  /**
   * 记录学习统计
   */
  public async recordLearningStats(
    moduleName: string,
    minutes: number,
    questionsAnswered: number,
    correctCount: number,
    starsEarned: number
  ): Promise<void> {
    if (!this.dataPreferences) return;

    try {
      const today = this.getTodayString();
      const stats = await this.getLearningStats();

      stats.push({
        date: today,
        moduleName: moduleName,
        minutes: minutes,
        questionsAnswered: questionsAnswered,
        correctCount: correctCount,
        starsEarned: starsEarned
      });

      // 只保留最近30天
      const filteredStats = stats.slice(-100);

      await this.dataPreferences.put(
        ParentalControlService.LEARNING_STATS_KEY,
        JSON.stringify(filteredStats)
      );
      await this.dataPreferences.flush();
    } catch (err) {
      console.error('ParentalControlService: 记录学习统计失败', JSON.stringify(err));
    }
  }

  /**
   * 获取学习统计
   */
  private async getLearningStats(): Promise<LearningStats[]> {
    if (!this.dataPreferences) return [];

    try {
      const statsJson = await this.dataPreferences.get(
        ParentalControlService.LEARNING_STATS_KEY,
        '[]'
      ) as string;

      return JSON.parse(statsJson) as LearningStats[];
    } catch (err) {
      console.error('ParentalControlService: 获取学习统计失败', JSON.stringify(err));
      return [];
    }
  }

  /**
   * 生成每日报告
   */
  public async generateDailyReport(date?: string): Promise<DailyReport> {
    const targetDate = date || this.getTodayString();
    const stats = await this.getLearningStats();
    const usageRecords = await this.getUsageRecords();

    const dayStats = stats.filter(s => s.date === targetDate);
    const dayUsage = usageRecords.find(r => r.date === targetDate);

    const modulesStudied = Array.from(new Set(dayStats.map(s => s.moduleName)));
    const totalQuestions = dayStats.reduce((sum, s) => sum + s.questionsAnswered, 0);
    const totalCorrect = dayStats.reduce((sum, s) => sum + s.correctCount, 0);
    const starsEarned = dayStats.reduce((sum, s) => sum + s.starsEarned, 0);

    return {
      date: targetDate,
      totalMinutes: dayUsage?.totalMinutes || 0,
      modulesStudied: modulesStudied,
      totalQuestions: totalQuestions,
      totalCorrect: totalCorrect,
      starsEarned: starsEarned,
      achievements: [] // 可以从成就系统获取
    };
  }

  /**
   * 获取时间限制配置
   */
  public async getTimeLimitConfig(): Promise<TimeLimitConfig> {
    if (!this.dataPreferences) {
      return this.getDefaultTimeLimitConfig();
    }

    try {
      const configJson = await this.dataPreferences.get(
        ParentalControlService.TIME_LIMIT_CONFIG_KEY,
        ''
      ) as string;

      if (configJson) {
        return JSON.parse(configJson) as TimeLimitConfig;
      } else {
        return this.getDefaultTimeLimitConfig();
      }
    } catch (err) {
      console.error('ParentalControlService: 获取时间限制配置失败', JSON.stringify(err));
      return this.getDefaultTimeLimitConfig();
    }
  }

  /**
   * 设置时间限制配置
   */
  public async setTimeLimitConfig(config: TimeLimitConfig): Promise<boolean> {
    if (!this.dataPreferences) return false;

    try {
      await this.dataPreferences.put(
        ParentalControlService.TIME_LIMIT_CONFIG_KEY,
        JSON.stringify(config)
      );
      await this.dataPreferences.flush();
      return true;
    } catch (err) {
      console.error('ParentalControlService: 设置时间限制配置失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 检查是否超过时间限制
   */
  public async checkTimeLimit(): Promise<{
    exceeded: boolean,
    type: string,
    remaining: number
  }> {
    const config = await this.getTimeLimitConfig();

    if (!config.enabled) {
      return { exceeded: false, type: 'none', remaining: 999 };
    }

    // 检查每日限制
    const todayUsage = await this.getTodayUsageMinutes();
    if (todayUsage >= config.dailyLimitMinutes) {
      return {
        exceeded: true,
        type: 'daily',
        remaining: 0
      };
    }

    // 检查单次限制
    const currentSession = this.getCurrentSessionMinutes();
    if (currentSession >= config.sessionLimitMinutes) {
      return {
        exceeded: true,
        type: 'session',
        remaining: 0
      };
    }

    // 检查允许时间段
    if (!this.isWithinAllowedTime(config.allowedTimeRanges)) {
      return {
        exceeded: true,
        type: 'timerange',
        remaining: 0
      };
    }

    return {
      exceeded: false,
      type: 'none',
      remaining: Math.min(
        config.dailyLimitMinutes - todayUsage,
        config.sessionLimitMinutes - currentSession
      )
    };
  }

  /**
   * 检查是否在允许的时间段内
   */
  private isWithinAllowedTime(ranges: TimeRange[]): boolean {
    if (!ranges || ranges.length === 0) return true;

    const now = new Date();
    const currentMinutes = now.getHours() * 60 + now.getMinutes();

    return ranges.some(range => {
      const startMinutes = range.startHour * 60 + range.startMinute;
      const endMinutes = range.endHour * 60 + range.endMinute;
      return currentMinutes >= startMinutes && currentMinutes <= endMinutes;
    });
  }

  /**
   * 获取默认时间限制配置
   */
  private getDefaultTimeLimitConfig(): TimeLimitConfig {
    return {
      enabled: false,
      dailyLimitMinutes: 60,        // 默认每天60分钟
      sessionLimitMinutes: 30,      // 默认单次30分钟
      restRequiredMinutes: 10,      // 默认休息10分钟
      allowedTimeRanges: [
        { startHour: 8, startMinute: 0, endHour: 20, endMinute: 0 }
      ]
    };
  }

  /**
   * 获取今天的日期字符串
   */
  private getTodayString(): string {
    const date = new Date();
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  /**
   * 获取N天前的日期字符串
   */
  private getDaysAgoString(days: number): string {
    const date = new Date();
    date.setDate(date.getDate() - days);
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }
}

// 导出单例
export const parentalControlService: ParentalControlService = ParentalControlService.getInstance();
