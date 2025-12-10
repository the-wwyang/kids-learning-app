/**
 * 学习记录数据持久化服务
 * 负责答题记录和学习会话的保存和加载
 */
import { dataStorage } from './DataStorageManager';
import {
  AnswerRecord,
  LearningSession,
  LearningRecordService
} from '../services/LearningRecordService';

/**
 * 学习记录存储服务类
 */
export class LearningRecordStorageService {
  private static readonly STORE_NAME = 'learning_records';
  private static readonly KEY_RECORDS = 'answer_records';
  private static readonly KEY_SESSIONS = 'learning_sessions';
  private static readonly KEY_CURRENT_SESSION = 'current_session';
  private static readonly KEY_LAST_SYNC = 'last_sync_time';

  // 限制保存的记录数量，避免数据过大
  private static readonly MAX_RECORDS = 1000;
  private static readonly MAX_SESSIONS = 50;

  /**
   * 保存答题记录列表
   * @param records 答题记录列表
   */
  static async saveAnswerRecords(records: AnswerRecord[]): Promise<void> {
    try {
      // 限制数量，只保留最新的记录
      const trimmedRecords = records.length > LearningRecordStorageService.MAX_RECORDS
        ? records.slice(records.length - LearningRecordStorageService.MAX_RECORDS)
        : records;

      await dataStorage.saveObject(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_RECORDS,
        trimmedRecords
      );

      // 更新同步时间
      await dataStorage.saveString(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_LAST_SYNC,
        new Date().toISOString()
      );

      console.log(`[LearningRecordStorage] Saved ${trimmedRecords.length} answer records`);
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to save answer records:', error);
      throw error;
    }
  }

  /**
   * 加载答题记录列表
   * @returns 答题记录列表
   */
  static async loadAnswerRecords(): Promise<AnswerRecord[]> {
    try {
      const hasData = await dataStorage.has(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_RECORDS
      );

      if (!hasData) {
        console.log('[LearningRecordStorage] No saved records');
        return [];
      }

      const records = await dataStorage.getObject<AnswerRecord[]>(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_RECORDS,
        []
      );

      console.log(`[LearningRecordStorage] Loaded ${records.length} answer records`);
      return records;
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to load answer records:', error);
      return [];
    }
  }

  /**
   * 添加单条答题记录
   * @param record 答题记录
   */
  static async addAnswerRecord(record: AnswerRecord): Promise<void> {
    try {
      const records = await LearningRecordStorageService.loadAnswerRecords();
      records.push(record);
      await LearningRecordStorageService.saveAnswerRecords(records);
      console.log(`[LearningRecordStorage] Added answer record: ${record.id}`);
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to add answer record:', error);
      throw error;
    }
  }

  /**
   * 保存学习会话列表
   * @param sessions 会话列表
   */
  static async saveSessions(sessions: LearningSession[]): Promise<void> {
    try {
      // 限制数量，只保留最新的会话
      const trimmedSessions = sessions.length > LearningRecordStorageService.MAX_SESSIONS
        ? sessions.slice(sessions.length - LearningRecordStorageService.MAX_SESSIONS)
        : sessions;

      await dataStorage.saveObject(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_SESSIONS,
        trimmedSessions
      );

      console.log(`[LearningRecordStorage] Saved ${trimmedSessions.length} sessions`);
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to save sessions:', error);
      throw error;
    }
  }

  /**
   * 加载学习会话列表
   * @returns 会话列表
   */
  static async loadSessions(): Promise<LearningSession[]> {
    try {
      const hasData = await dataStorage.has(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_SESSIONS
      );

      if (!hasData) {
        console.log('[LearningRecordStorage] No saved sessions');
        return [];
      }

      const sessions = await dataStorage.getObject<LearningSession[]>(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_SESSIONS,
        []
      );

      console.log(`[LearningRecordStorage] Loaded ${sessions.length} sessions`);
      return sessions;
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to load sessions:', error);
      return [];
    }
  }

  /**
   * 保存当前学习会话
   * @param session 当前会话
   */
  static async saveCurrentSession(session: LearningSession | null): Promise<void> {
    try {
      if (session === null) {
        await dataStorage.remove(
          LearningRecordStorageService.STORE_NAME,
          LearningRecordStorageService.KEY_CURRENT_SESSION
        );
        console.log('[LearningRecordStorage] Cleared current session');
      } else {
        await dataStorage.saveObject(
          LearningRecordStorageService.STORE_NAME,
          LearningRecordStorageService.KEY_CURRENT_SESSION,
          session
        );
        console.log(`[LearningRecordStorage] Saved current session: ${session.id}`);
      }
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to save current session:', error);
      throw error;
    }
  }

  /**
   * 加载当前学习会话
   * @returns 当前会话或null
   */
  static async loadCurrentSession(): Promise<LearningSession | null> {
    try {
      const hasData = await dataStorage.has(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_CURRENT_SESSION
      );

      if (!hasData) {
        return null;
      }

      const session = await dataStorage.getObject<LearningSession | null>(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_CURRENT_SESSION,
        null
      );

      console.log('[LearningRecordStorage] Loaded current session');
      return session;
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to load current session:', error);
      return null;
    }
  }

  /**
   * 结束当前会话并保存到历史
   * @param session 要结束的会话
   */
  static async endCurrentSession(session: LearningSession): Promise<void> {
    try {
      // 结束会话
      const endedSession = LearningRecordService.endSession(session);

      // 添加到会话历史
      const sessions = await LearningRecordStorageService.loadSessions();
      sessions.push(endedSession);
      await LearningRecordStorageService.saveSessions(sessions);

      // 清除当前会话
      await LearningRecordStorageService.saveCurrentSession(null);

      console.log(`[LearningRecordStorage] Ended and saved session: ${endedSession.id}`);
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to end session:', error);
      throw error;
    }
  }

  /**
   * 获取学习统计信息
   * @returns 统计对象
   */
  static async getStatistics(): Promise<{
    totalRecords: number;
    totalSessions: number;
    totalQuestions: number;
    correctCount: number;
    accuracy: number;
    lastSync: string;
  }> {
    try {
      const records = await LearningRecordStorageService.loadAnswerRecords();
      const sessions = await LearningRecordStorageService.loadSessions();
      const lastSync = await LearningRecordStorageService.getLastSyncTime();

      const totalQuestions = records.length;
      const correctCount = records.filter(r => r.isCorrect).length;
      const accuracy = totalQuestions > 0 ? (correctCount / totalQuestions) * 100 : 0;

      return {
        totalRecords: records.length,
        totalSessions: sessions.length,
        totalQuestions: totalQuestions,
        correctCount: correctCount,
        accuracy: Math.round(accuracy * 10) / 10,
        lastSync: lastSync
      };
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to get statistics:', error);
      return {
        totalRecords: 0,
        totalSessions: 0,
        totalQuestions: 0,
        correctCount: 0,
        accuracy: 0,
        lastSync: ''
      };
    }
  }

  /**
   * 清理旧记录（保留最近N天的记录）
   * @param days 保留天数
   * @returns 删除的记录数
   */
  static async cleanupOldRecords(days: number = 30): Promise<number> {
    try {
      const records = await LearningRecordStorageService.loadAnswerRecords();
      const cutoffDate = new Date();
      cutoffDate.setDate(cutoffDate.getDate() - days);
      const cutoffTime = cutoffDate.toISOString();

      const filteredRecords = records.filter(r => r.timestamp >= cutoffTime);
      const removedCount = records.length - filteredRecords.length;

      if (removedCount > 0) {
        await LearningRecordStorageService.saveAnswerRecords(filteredRecords);
        console.log(`[LearningRecordStorage] Cleaned up ${removedCount} old records`);
      }

      return removedCount;
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to cleanup:', error);
      return 0;
    }
  }

  /**
   * 重置所有学习记录（用于测试）
   */
  static async resetAllRecords(): Promise<void> {
    try {
      await dataStorage.clear(LearningRecordStorageService.STORE_NAME);
      console.log('[LearningRecordStorage] All records reset');
    } catch (error) {
      console.error('[LearningRecordStorage] Failed to reset:', error);
      throw error;
    }
  }

  /**
   * 获取最后同步时间
   */
  private static async getLastSyncTime(): Promise<string> {
    try {
      return await dataStorage.getString(
        LearningRecordStorageService.STORE_NAME,
        LearningRecordStorageService.KEY_LAST_SYNC,
        ''
      );
    } catch (error) {
      return '';
    }
  }
}
