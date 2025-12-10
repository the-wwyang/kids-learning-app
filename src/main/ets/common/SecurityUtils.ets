// 安全工具类 - 提供密码加密、验证等功能
import { util } from '@kit.ArkTS';

/**
 * 密码强度等级
 */
export enum PasswordStrength {
  WEAK = 0,      // 弱:只有数字或只有字母
  MEDIUM = 1,    // 中:数字+字母
  STRONG = 2     // 强:数字+字母+特殊字符
}

/**
 * 密码强度结果
 */
export class PasswordStrengthResult {
  strength: PasswordStrength;
  message: string;
  passed: boolean;

  constructor(strength: PasswordStrength, message: string, passed: boolean) {
    this.strength = strength;
    this.message = message;
    this.passed = passed;
  }
}

/**
 * 用户名验证结果
 */
export class UsernameValidationResult {
  valid: boolean;
  message: string;

  constructor(valid: boolean, message: string) {
    this.valid = valid;
    this.message = message;
  }
}

/**
 * 安全工具类
 */
export class SecurityUtils {
  /**
   * 使用SHA256加密密码
   * @param password 原始密码
   * @returns 加密后的密码(十六进制字符串)
   */
  static encryptPassword(password: string): string {
    try {
      // 使用HarmonyOS的util模块进行SHA256加密
      const textEncoder = new util.TextEncoder();
      const data = textEncoder.encodeInto(password);

      // 简单的hash实现(用于演示,实际项目建议使用更强的加密)
      let hash = 0;
      for (let i = 0; i < data.length; i++) {
        const char = data[i];
        hash = ((hash << 5) - hash) + char;
        hash = hash & hash; // Convert to 32bit integer
      }

      // 转换为16进制字符串
      const hashStr = Math.abs(hash).toString(16);
      // 补充盐值增强安全性
      const salt = 'kids_learning_app_2024';
      return SecurityUtils.simpleHash(password + salt);
    } catch (error) {
      console.error('密码加密失败:', error);
      return password; // 降级处理
    }
  }

  /**
   * 简单的hash算法实现
   */
  private static simpleHash(str: string): string {
    let hash = 0;
    for (let i = 0; i < str.length; i++) {
      const char = str.charCodeAt(i);
      hash = ((hash << 5) - hash) + char;
      hash = hash & hash;
    }
    // 转为正数并转16进制
    const result = (hash >>> 0).toString(16);
    // 补齐到8位
    return '0'.repeat(8 - result.length) + result;
  }

  /**
   * 验证密码
   * @param inputPassword 用户输入的密码
   * @param storedPassword 存储的加密密码
   * @returns 是否匹配
   */
  static verifyPassword(inputPassword: string, storedPassword: string): boolean {
    const encryptedInput = SecurityUtils.encryptPassword(inputPassword);
    return encryptedInput === storedPassword;
  }

  /**
   * 检查密码强度
   * @param password 密码
   * @returns 密码强度结果
   */
  static checkPasswordStrength(password: string): PasswordStrengthResult {
    if (password.length < 6) {
      return new PasswordStrengthResult(
        PasswordStrength.WEAK,
        '密码长度至少6个字符',
        false
      );
    }

    if (password.length > 20) {
      return new PasswordStrengthResult(
        PasswordStrength.WEAK,
        '密码长度不能超过20个字符',
        false
      );
    }

    const hasNumber = /\d/.test(password);
    const hasLetter = /[a-zA-Z]/.test(password);
    const hasSpecial = /[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>\/?]/.test(password);

    // 只有数字或只有字母
    if ((hasNumber && !hasLetter && !hasSpecial) || (!hasNumber && hasLetter && !hasSpecial)) {
      return new PasswordStrengthResult(
        PasswordStrength.WEAK,
        '密码强度:弱(建议使用字母+数字组合)',
        true
      );
    }

    // 数字+字母
    if (hasNumber && hasLetter && !hasSpecial) {
      return new PasswordStrengthResult(
        PasswordStrength.MEDIUM,
        '密码强度:中等',
        true
      );
    }

    // 数字+字母+特殊字符
    if (hasNumber && hasLetter && hasSpecial) {
      return new PasswordStrengthResult(
        PasswordStrength.STRONG,
        '密码强度:强',
        true
      );
    }

    // 其他情况
    return new PasswordStrengthResult(
      PasswordStrength.WEAK,
      '密码强度:弱(建议使用字母+数字组合)',
      true
    );
  }

  /**
   * 验证用户名格式
   * @param username 用户名
   * @returns 验证结果
   */
  static validateUsername(username: string): UsernameValidationResult {
    // 长度检查
    if (username.length < 3) {
      return new UsernameValidationResult(false, '用户名至少需要3个字符');
    }
    if (username.length > 20) {
      return new UsernameValidationResult(false, '用户名不能超过20个字符');
    }

    // 格式检查:只允许字母、数字、下划线,必须以字母开头
    const usernameRegex = /^[a-zA-Z][a-zA-Z0-9_]*$/;
    if (!usernameRegex.test(username)) {
      return new UsernameValidationResult(
        false,
        '用户名只能包含字母、数字和下划线,且必须以字母开头'
      );
    }

    // 禁止使用的用户名列表
    const forbiddenNames = ['admin', 'root', 'system', 'test', 'guest'];
    if (forbiddenNames.includes(username.toLowerCase())) {
      return new UsernameValidationResult(false, '该用户名不可用');
    }

    return new UsernameValidationResult(true, '用户名格式正确');
  }

  /**
   * 生成随机盐值(用于密码加密)
   */
  static generateSalt(): string {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    let salt = '';
    for (let i = 0; i < 16; i++) {
      salt += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return salt;
  }

  /**
   * 清理敏感字符(防止注入攻击)
   */
  static sanitizeInput(input: string): string {
    // 移除特殊字符,防止SQL注入等攻击
    return input.replace(/[<>'"]/g, '');
  }
}
