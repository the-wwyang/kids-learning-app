/**
 * 错题本数据持久化服务
 * 负责错题记录的保存和加载
 */
import { dataStorage } from './DataStorageManager';
import { WrongQuestionRecord, WrongQuestionService } from '../services/WrongQuestionService';

/**
 * 错题本存储服务类
 */
export class WrongQuestionStorageService {
  private static readonly STORE_NAME = 'wrong_questions';
  private static readonly KEY_RECORDS = 'question_records';
  private static readonly KEY_LAST_SYNC = 'last_sync_time';
  private static readonly KEY_TOTAL_COUNT = 'total_count';

  /**
   * 保存错题记录列表
   * @param records 错题记录列表
   */
  static async saveWrongQuestions(records: WrongQuestionRecord[]): Promise<void> {
    try {
      await dataStorage.saveObject(
        WrongQuestionStorageService.STORE_NAME,
        WrongQuestionStorageService.KEY_RECORDS,
        records
      );

      // 保存统计信息
      await dataStorage.saveNumber(
        WrongQuestionStorageService.STORE_NAME,
        WrongQuestionStorageService.KEY_TOTAL_COUNT,
        records.length
      );

      // 记录同步时间
      await dataStorage.saveString(
        WrongQuestionStorageService.STORE_NAME,
        WrongQuestionStorageService.KEY_LAST_SYNC,
        new Date().toISOString()
      );

      console.log(`[WrongQuestionStorage] Saved ${records.length} wrong questions`);
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to save wrong questions:', error);
      throw error;
    }
  }

  /**
   * 加载错题记录列表
   * @returns 错题记录列表
   */
  static async loadWrongQuestions(): Promise<WrongQuestionRecord[]> {
    try {
      const hasData = await dataStorage.has(
        WrongQuestionStorageService.STORE_NAME,
        WrongQuestionStorageService.KEY_RECORDS
      );

      if (!hasData) {
        console.log('[WrongQuestionStorage] No saved data, returning empty list');
        return [];
      }

      const records = await dataStorage.getObject<WrongQuestionRecord[]>(
        WrongQuestionStorageService.STORE_NAME,
        WrongQuestionStorageService.KEY_RECORDS,
        []
      );

      console.log(`[WrongQuestionStorage] Loaded ${records.length} wrong questions`);
      return records;
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to load wrong questions:', error);
      return [];
    }
  }

  /**
   * 添加新错题记录
   * @param record 错题记录
   */
  static async addWrongQuestion(record: WrongQuestionRecord): Promise<void> {
    try {
      const records = await WrongQuestionStorageService.loadWrongQuestions();

      // 检查是否已存在
      const existingIndex = records.findIndex(r => r.id === record.id);
      if (existingIndex >= 0) {
        // 更新已存在的记录
        records[existingIndex] = record;
      } else {
        // 添加新记录
        records.push(record);
      }

      await WrongQuestionStorageService.saveWrongQuestions(records);
      console.log(`[WrongQuestionStorage] Added/Updated wrong question: ${record.id}`);
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to add wrong question:', error);
      throw error;
    }
  }

  /**
   * 更新错题记录
   * @param record 错题记录
   */
  static async updateWrongQuestion(record: WrongQuestionRecord): Promise<void> {
    try {
      const records = await WrongQuestionStorageService.loadWrongQuestions();
      const index = records.findIndex(r => r.id === record.id);

      if (index >= 0) {
        records[index] = record;
        await WrongQuestionStorageService.saveWrongQuestions(records);
        console.log(`[WrongQuestionStorage] Updated wrong question: ${record.id}`);
      } else {
        console.warn(`[WrongQuestionStorage] Record not found: ${record.id}`);
      }
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to update wrong question:', error);
      throw error;
    }
  }

  /**
   * 删除错题记录
   * @param recordId 记录ID
   */
  static async deleteWrongQuestion(recordId: string): Promise<void> {
    try {
      const records = await WrongQuestionStorageService.loadWrongQuestions();
      const filteredRecords = records.filter(r => r.id !== recordId);

      await WrongQuestionStorageService.saveWrongQuestions(filteredRecords);
      console.log(`[WrongQuestionStorage] Deleted wrong question: ${recordId}`);
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to delete wrong question:', error);
      throw error;
    }
  }

  /**
   * 标记错题为已掌握
   * @param recordId 记录ID
   */
  static async markAsMastered(recordId: string): Promise<void> {
    try {
      const records = await WrongQuestionStorageService.loadWrongQuestions();
      const record = records.find(r => r.id === recordId);

      if (record) {
        const masteredRecord = WrongQuestionService.markAsMastered(record);
        await WrongQuestionStorageService.updateWrongQuestion(masteredRecord);
        console.log(`[WrongQuestionStorage] Marked as mastered: ${recordId}`);
      }
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to mark as mastered:', error);
      throw error;
    }
  }

  /**
   * 记录复习
   * @param recordId 记录ID
   * @param isCorrect 本次是否答对
   */
  static async recordReview(recordId: string, isCorrect: boolean): Promise<void> {
    try {
      const records = await WrongQuestionStorageService.loadWrongQuestions();
      const record = records.find(r => r.id === recordId);

      if (record) {
        const updatedRecord = WrongQuestionService.recordReview(record, isCorrect);
        await WrongQuestionStorageService.updateWrongQuestion(updatedRecord);
        console.log(`[WrongQuestionStorage] Recorded review: ${recordId}, correct: ${isCorrect}`);
      }
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to record review:', error);
      throw error;
    }
  }

  /**
   * 清理已掌握的旧错题
   * @param daysAgo 多少天前掌握的可以清理
   */
  static async cleanupMasteredQuestions(daysAgo: number = 30): Promise<number> {
    try {
      const records = await WrongQuestionStorageService.loadWrongQuestions();
      const cleaned = WrongQuestionService.cleanupMasteredQuestions(records, daysAgo);

      const removedCount = records.length - cleaned.length;
      if (removedCount > 0) {
        await WrongQuestionStorageService.saveWrongQuestions(cleaned);
        console.log(`[WrongQuestionStorage] Cleaned up ${removedCount} mastered questions`);
      }

      return removedCount;
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to cleanup:', error);
      return 0;
    }
  }

  /**
   * 获取错题统计信息
   * @returns 统计对象
   */
  static async getStats(): Promise<{
    total: number;
    unmastered: number;
    mastered: number;
    lastSync: string;
  }> {
    try {
      const records = await WrongQuestionStorageService.loadWrongQuestions();
      const stats = WrongQuestionService.calculateStats(records);
      const lastSync = await WrongQuestionStorageService.getLastSyncTime();

      return {
        total: stats.totalCount,
        unmastered: stats.unmasteredCount,
        mastered: stats.masteredCount,
        lastSync: lastSync
      };
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to get stats:', error);
      return {
        total: 0,
        unmastered: 0,
        mastered: 0,
        lastSync: ''
      };
    }
  }

  /**
   * 重置所有错题（用于测试）
   */
  static async resetAllQuestions(): Promise<void> {
    try {
      await dataStorage.clear(WrongQuestionStorageService.STORE_NAME);
      console.log('[WrongQuestionStorage] All wrong questions reset');
    } catch (error) {
      console.error('[WrongQuestionStorage] Failed to reset:', error);
      throw error;
    }
  }

  /**
   * 获取最后同步时间
   */
  private static async getLastSyncTime(): Promise<string> {
    try {
      return await dataStorage.getString(
        WrongQuestionStorageService.STORE_NAME,
        WrongQuestionStorageService.KEY_LAST_SYNC,
        ''
      );
    } catch (error) {
      return '';
    }
  }
}
