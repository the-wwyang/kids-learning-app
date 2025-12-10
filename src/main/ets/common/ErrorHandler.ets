/**
 * 统一错误处理工具
 * 提供标准化的错误处理、日志记录和用户提示
 */
import { promptAction } from '@kit.ArkUI';

/**
 * 错误级别
 */
export enum ErrorLevel {
  INFO = 'info',
  WARNING = 'warning',
  ERROR = 'error',
  FATAL = 'fatal'
}

/**
 * 错误类型
 */
export enum ErrorType {
  NETWORK = 'network',           // 网络错误
  STORAGE = 'storage',           // 存储错误
  AUDIO = 'audio',               // 音频播放错误
  FILE_IO = 'file_io',           // 文件读写错误
  VALIDATION = 'validation',     // 数据验证错误
  BUSINESS = 'business',         // 业务逻辑错误
  UNKNOWN = 'unknown'            // 未知错误
}

/**
 * 错误信息接口
 */
export interface ErrorInfo {
  type: ErrorType;
  level: ErrorLevel;
  code?: string;
  message: string;
  context?: string;
  originalError?: Error | unknown;
  timestamp: number;
}

/**
 * 错误处理结果
 */
export interface ErrorResult<T> {
  success: boolean;
  data?: T;
  error?: ErrorInfo;
}

/**
 * 统一错误处理类
 */
export class ErrorHandler {
  private static instance: ErrorHandler | null = null;
  private static errorLog: ErrorInfo[] = [];
  private static readonly MAX_LOG_SIZE = 100;

  private constructor() {}

  /**
   * 获取单例
   */
  public static getInstance(): ErrorHandler {
    if (ErrorHandler.instance === null) {
      ErrorHandler.instance = new ErrorHandler();
    }
    return ErrorHandler.instance;
  }

  /**
   * 处理错误 - 主要方法
   */
  public static handleError(
    error: Error | unknown,
    context: string,
    type: ErrorType = ErrorType.UNKNOWN,
    level: ErrorLevel = ErrorLevel.ERROR,
    showToUser: boolean = true
  ): ErrorInfo {
    const errorInfo: ErrorInfo = {
      type: type,
      level: level,
      message: error instanceof Error ? error.message : String(error),
      context: context,
      originalError: error,
      timestamp: Date.now()
    };

    // 记录日志
    this.logError(errorInfo);

    // 显示给用户
    if (showToUser) {
      this.showUserError(errorInfo);
    }

    return errorInfo;
  }

  /**
   * 处理异步操作的错误
   */
  public static async handleAsync<T>(
    promise: Promise<T>,
    context: string,
    type: ErrorType = ErrorType.UNKNOWN,
    showToUser: boolean = true
  ): Promise<ErrorResult<T>> {
    try {
      const data = await promise;
      return {
        success: true,
        data: data
      };
    } catch (error) {
      const errorInfo = this.handleError(error, context, type, ErrorLevel.ERROR, showToUser);
      return {
        success: false,
        error: errorInfo
      };
    }
  }

  /**
   * 处理同步操作的错误
   */
  public static handleSync<T>(
    operation: () => T,
    context: string,
    type: ErrorType = ErrorType.UNKNOWN,
    showToUser: boolean = true
  ): ErrorResult<T> {
    try {
      const data = operation();
      return {
        success: true,
        data: data
      };
    } catch (error) {
      const errorInfo = this.handleError(error, context, type, ErrorLevel.ERROR, showToUser);
      return {
        success: false,
        error: errorInfo
      };
    }
  }

  /**
   * 显示错误给用户
   */
  private static showUserError(errorInfo: ErrorInfo): void {
    const userMessage = this.getUserFriendlyMessage(errorInfo);

    try {
      switch (errorInfo.level) {
        case ErrorLevel.INFO:
          promptAction.showToast({
            message: userMessage,
            duration: 2000
          });
          break;

        case ErrorLevel.WARNING:
          promptAction.showToast({
            message: `⚠️ ${userMessage}`,
            duration: 3000
          });
          break;

        case ErrorLevel.ERROR:
        case ErrorLevel.FATAL:
          promptAction.showDialog({
            title: '提示',
            message: userMessage,
            buttons: [{ text: '知道了', color: '#FF6B35' }]
          });
          break;
      }
    } catch (err) {
      console.error('ErrorHandler: 显示错误提示失败', JSON.stringify(err));
    }
  }

  /**
   * 获取用户友好的错误消息
   */
  private static getUserFriendlyMessage(errorInfo: ErrorInfo): string {
    switch (errorInfo.type) {
      case ErrorType.NETWORK:
        return '网络连接失败,请检查网络设置';

      case ErrorType.STORAGE:
        return '数据保存失败,请稍后重试';

      case ErrorType.AUDIO:
        return '音频播放失败,可能缺少音频文件';

      case ErrorType.FILE_IO:
        return '文件操作失败,请检查存储权限';

      case ErrorType.VALIDATION:
        return errorInfo.message || '输入数据格式不正确';

      case ErrorType.BUSINESS:
        return errorInfo.message || '操作失败,请重试';

      default:
        return errorInfo.message || '操作失败,请重试';
    }
  }

  /**
   * 记录错误日志
   */
  private static logError(errorInfo: ErrorInfo): void {
    // 添加到内存日志
    this.errorLog.push(errorInfo);

    // 限制日志大小
    if (this.errorLog.length > this.MAX_LOG_SIZE) {
      this.errorLog.shift();
    }

    // 控制台输出
    const logLevel = errorInfo.level === ErrorLevel.ERROR || errorInfo.level === ErrorLevel.FATAL
      ? 'error'
      : 'warn';

    const logMessage = `[${errorInfo.level.toUpperCase()}] ${errorInfo.context}: ${errorInfo.message}`;

    if (logLevel === 'error') {
      console.error(logMessage, errorInfo.originalError ? JSON.stringify(errorInfo.originalError) : '');
    } else {
      console.warn(logMessage);
    }
  }

  /**
   * 获取错误日志
   */
  public static getErrorLog(limit?: number): ErrorInfo[] {
    if (limit) {
      return this.errorLog.slice(-limit);
    }
    return [...this.errorLog];
  }

  /**
   * 清空错误日志
   */
  public static clearErrorLog(): void {
    this.errorLog = [];
  }

  /**
   * 验证数据并返回结果
   */
  public static validate<T>(
    data: T,
    validator: (data: T) => boolean,
    errorMessage: string,
    context: string
  ): ErrorResult<T> {
    try {
      if (validator(data)) {
        return {
          success: true,
          data: data
        };
      } else {
        const errorInfo = this.handleError(
          new Error(errorMessage),
          context,
          ErrorType.VALIDATION,
          ErrorLevel.WARNING,
          true
        );
        return {
          success: false,
          error: errorInfo
        };
      }
    } catch (error) {
      const errorInfo = this.handleError(
        error,
        context,
        ErrorType.VALIDATION,
        ErrorLevel.ERROR,
        true
      );
      return {
        success: false,
        error: errorInfo
      };
    }
  }

  /**
   * 重试机制
   */
  public static async retry<T>(
    operation: () => Promise<T>,
    context: string,
    maxRetries: number = 3,
    delayMs: number = 1000
  ): Promise<ErrorResult<T>> {
    let lastError: unknown = null;

    for (let i = 0; i < maxRetries; i++) {
      try {
        const data = await operation();
        return {
          success: true,
          data: data
        };
      } catch (error) {
        lastError = error;
        console.warn(`${context}: 重试 ${i + 1}/${maxRetries}`);

        if (i < maxRetries - 1) {
          await new Promise(resolve => setTimeout(resolve, delayMs));
        }
      }
    }

    // 所有重试都失败
    const errorInfo = this.handleError(
      lastError,
      `${context} (重试${maxRetries}次后失败)`,
      ErrorType.UNKNOWN,
      ErrorLevel.ERROR,
      true
    );

    return {
      success: false,
      error: errorInfo
    };
  }
}

/**
 * 便捷的全局错误处理函数
 */

/**
 * 处理存储错误
 */
export function handleStorageError(error: unknown, context: string): ErrorInfo {
  return ErrorHandler.handleError(error, context, ErrorType.STORAGE, ErrorLevel.ERROR, true);
}

/**
 * 处理音频错误
 */
export function handleAudioError(error: unknown, context: string, showToUser: boolean = false): ErrorInfo {
  return ErrorHandler.handleError(error, context, ErrorType.AUDIO, ErrorLevel.WARNING, showToUser);
}

/**
 * 处理文件IO错误
 */
export function handleFileError(error: unknown, context: string): ErrorInfo {
  return ErrorHandler.handleError(error, context, ErrorType.FILE_IO, ErrorLevel.ERROR, true);
}

/**
 * 处理业务逻辑错误
 */
export function handleBusinessError(message: string, context: string): ErrorInfo {
  return ErrorHandler.handleError(new Error(message), context, ErrorType.BUSINESS, ErrorLevel.WARNING, true);
}

// 导出错误处理单例
export const errorHandler: ErrorHandler = ErrorHandler.getInstance();
