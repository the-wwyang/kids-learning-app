/**
 * 数据备份与恢复服务
 * 支持导出/导入学习数据，实现数据迁移和备份功能
 */
import { fileIo } from '@kit.CoreFileKit';
import { picker } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { appStorage } from '../storage/AppStorageManager';
import { achievementManager } from '../storage/AchievementManager';
import { profileService } from './ProfileService';

/**
 * 备份数据结构
 */
export interface BackupData {
  version: string;                    // 备份数据版本
  timestamp: number;                  // 备份时间戳
  userProfile: object;                // 用户档案
  learningProgress: object[];         // 学习进度
  achievements: object[];             // 成就数据
  totalStars: number;                 // 总星星数
  totalExp: number;                   // 总经验值
  level: number;                      // 等级
  streakDays: number;                 // 连续天数
}

/**
 * 备份结果
 */
export interface BackupResult {
  success: boolean;
  message: string;
  filePath?: string;
}

/**
 * 恢复结果
 */
export interface RestoreResult {
  success: boolean;
  message: string;
  itemsRestored?: number;
}

/**
 * 数据备份服务类
 */
export class DataBackupService {
  private static instance: DataBackupService | null = null;
  private context: common.UIAbilityContext | null = null;
  private static readonly BACKUP_VERSION = '1.0.0';
  private static readonly BACKUP_FILE_PREFIX = 'kids_learning_backup_';

  private constructor() {}

  /**
   * 获取单例
   */
  public static getInstance(): DataBackupService {
    if (DataBackupService.instance === null) {
      DataBackupService.instance = new DataBackupService();
    }
    return DataBackupService.instance;
  }

  /**
   * 初始化服务
   */
  public init(context: common.UIAbilityContext): void {
    this.context = context;
    console.info('DataBackupService: 初始化成功');
  }

  /**
   * 导出学习数据到文件
   */
  public async exportData(): Promise<BackupResult> {
    try {
      // 收集所有数据
      const backupData = await this.collectBackupData();

      // 生成文件名
      const fileName = this.generateBackupFileName();

      // 转换为JSON字符串
      const jsonData = JSON.stringify(backupData, null, 2);

      // 保存到文件
      const filePath = await this.saveToFile(fileName, jsonData);

      if (filePath) {
        console.info('DataBackupService: 数据导出成功', filePath);
        return {
          success: true,
          message: '数据导出成功！',
          filePath: filePath
        };
      } else {
        return {
          success: false,
          message: '文件保存失败'
        };
      }
    } catch (err) {
      console.error('DataBackupService: 导出数据失败', JSON.stringify(err));
      return {
        success: false,
        message: `导出失败: ${JSON.stringify(err)}`
      };
    }
  }

  /**
   * 从文件导入恢复数据
   */
  public async importData(): Promise<RestoreResult> {
    try {
      // 选择文件
      const fileContent = await this.selectAndReadFile();

      if (!fileContent) {
        return {
          success: false,
          message: '未选择文件或读取失败'
        };
      }

      // 解析JSON
      const backupData = JSON.parse(fileContent) as BackupData;

      // 验证数据格式
      if (!this.validateBackupData(backupData)) {
        return {
          success: false,
          message: '备份文件格式不正确'
        };
      }

      // 恢复数据
      const itemsRestored = await this.restoreBackupData(backupData);

      console.info('DataBackupService: 数据恢复成功', itemsRestored);
      return {
        success: true,
        message: `数据恢复成功！恢复了 ${itemsRestored} 项数据`,
        itemsRestored: itemsRestored
      };
    } catch (err) {
      console.error('DataBackupService: 导入数据失败', JSON.stringify(err));
      return {
        success: false,
        message: `导入失败: ${JSON.stringify(err)}`
      };
    }
  }

  /**
   * 收集备份数据
   */
  private async collectBackupData(): Promise<BackupData> {
    // 获取用户档案
    const profile = profileService.getCurrentProfile();

    // 获取用户数据
    const userData = appStorage.getCurrentUser();

    // 获取学习进度
    const learningProgress = await appStorage.getAllLearningProgress();

    // 获取成就数据
    const achievements = await achievementManager.getUserAchievements();

    return {
      version: DataBackupService.BACKUP_VERSION,
      timestamp: Date.now(),
      userProfile: profile || {},
      learningProgress: learningProgress.map(p => ({
        moduleName: p.moduleName,
        completedLessons: p.completedLessons,
        totalLessons: p.totalLessons,
        stars: p.stars,
        lastStudyTime: p.lastStudyTime
      })),
      achievements: achievements.map(a => ({
        id: a.id,
        name: a.name,
        description: a.description,
        icon: a.icon,
        unlocked: a.unlocked,
        unlockedTime: a.unlockedTime
      })),
      totalStars: userData?.totalStars || 0,
      totalExp: userData?.totalExp || 0,
      level: userData?.level || 1,
      streakDays: userData?.streakDays || 0
    };
  }

  /**
   * 生成备份文件名
   */
  private generateBackupFileName(): string {
    const date = new Date();
    const dateStr = `${date.getFullYear()}${(date.getMonth() + 1).toString().padStart(2, '0')}${date.getDate().toString().padStart(2, '0')}`;
    const timeStr = `${date.getHours().toString().padStart(2, '0')}${date.getMinutes().toString().padStart(2, '0')}`;
    return `${DataBackupService.BACKUP_FILE_PREFIX}${dateStr}_${timeStr}.json`;
  }

  /**
   * 保存到文件
   */
  private async saveToFile(fileName: string, content: string): Promise<string | null> {
    if (!this.context) {
      console.error('DataBackupService: Context未初始化');
      return null;
    }

    try {
      // 获取应用文件目录
      const filesDir = this.context.filesDir;
      const backupDir = `${filesDir}/backups`;

      // 创建备份目录
      try {
        await fileIo.mkdir(backupDir);
      } catch (err) {
        // 目录可能已存在，忽略错误
      }

      // 完整文件路径
      const filePath = `${backupDir}/${fileName}`;

      // 写入文件
      const file = fileIo.openSync(filePath, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY);
      fileIo.writeSync(file.fd, content);
      fileIo.closeSync(file);

      return filePath;
    } catch (err) {
      console.error('DataBackupService: 保存文件失败', JSON.stringify(err));
      return null;
    }
  }

  /**
   * 选择并读取文件
   */
  private async selectAndReadFile(): Promise<string | null> {
    try {
      // 使用文件选择器
      const documentSelectOptions = new picker.DocumentSelectOptions();
      const documentPicker = new picker.DocumentViewPicker();
      const result = await documentPicker.select(documentSelectOptions);

      if (!result || result.length === 0) {
        return null;
      }

      const uri = result[0];

      // 读取文件内容
      const file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
      const stat = fileIo.statSync(uri);
      const buffer = new ArrayBuffer(stat.size);
      fileIo.readSync(file.fd, buffer);
      fileIo.closeSync(file);

      // 转换为字符串
      const decoder = new util.TextDecoder('utf-8');
      return decoder.decodeWithStream(new Uint8Array(buffer));
    } catch (err) {
      console.error('DataBackupService: 读取文件失败', JSON.stringify(err));
      return null;
    }
  }

  /**
   * 验证备份数据格式
   */
  private validateBackupData(data: BackupData): boolean {
    return !!(
      data &&
      data.version &&
      data.timestamp &&
      data.userProfile &&
      Array.isArray(data.learningProgress) &&
      Array.isArray(data.achievements)
    );
  }

  /**
   * 恢复备份数据
   */
  private async restoreBackupData(backupData: BackupData): Promise<number> {
    let restoredCount = 0;

    try {
      // 恢复学习进度
      for (const progress of backupData.learningProgress) {
        const progressData = progress as Record<string, string | number>;
        await appStorage.updateLearningProgress({
          moduleName: progressData['moduleName'] as string,
          completedLessons: progressData['completedLessons'] as number,
          totalLessons: progressData['totalLessons'] as number,
          stars: progressData['stars'] as number,
          lastStudyTime: progressData['lastStudyTime'] as number
        });
        restoredCount++;
      }

      // 恢复成就数据
      for (const achievement of backupData.achievements) {
        const achievementData = achievement as Record<string, string | number | boolean>;
        if (achievementData['unlocked']) {
          await achievementManager.unlockAchievement(achievementData['id'] as string);
          restoredCount++;
        }
      }

      // 更新用户数据
      const userData = appStorage.getCurrentUser();
      if (userData) {
        userData.totalStars = backupData.totalStars;
        userData.totalExp = backupData.totalExp;
        userData.level = backupData.level;
        userData.streakDays = backupData.streakDays;
        restoredCount++;
      }

      console.info('DataBackupService: 恢复完成', restoredCount);
      return restoredCount;
    } catch (err) {
      console.error('DataBackupService: 恢复数据失败', JSON.stringify(err));
      throw err;
    }
  }

  /**
   * 获取备份文件列表
   */
  public async getBackupFiles(): Promise<string[]> {
    if (!this.context) {
      return [];
    }

    try {
      const backupDir = `${this.context.filesDir}/backups`;
      const files = fileIo.listFileSync(backupDir);
      return files.filter(f => f.startsWith(DataBackupService.BACKUP_FILE_PREFIX));
    } catch (err) {
      console.error('DataBackupService: 获取备份列表失败', JSON.stringify(err));
      return [];
    }
  }

  /**
   * 删除备份文件
   */
  public async deleteBackupFile(fileName: string): Promise<boolean> {
    if (!this.context) {
      return false;
    }

    try {
      const filePath = `${this.context.filesDir}/backups/${fileName}`;
      fileIo.unlinkSync(filePath);
      return true;
    } catch (err) {
      console.error('DataBackupService: 删除备份失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 自动备份（定期调用）
   */
  public async autoBackup(): Promise<void> {
    try {
      const result = await this.exportData();
      if (result.success) {
        console.info('DataBackupService: 自动备份成功');
      }
    } catch (err) {
      console.error('DataBackupService: 自动备份失败', JSON.stringify(err));
    }
  }
}

// 导出单例
export const dataBackupService: DataBackupService = DataBackupService.getInstance();
