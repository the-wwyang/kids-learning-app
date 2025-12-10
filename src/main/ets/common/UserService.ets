// 用户服务 - 管理用户注册、登录、数据持久化
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { http } from '@kit.NetworkKit';
import { SecurityUtils, PasswordStrength, UsernameValidationResult } from './SecurityUtils';

// 短信配置类
export class SmsConfig {
  // 是否使用真实短信（false为测试模式，验证码会显示在Toast中）
  static readonly USE_REAL_SMS: boolean = false;

  // 阿里云短信配置（示例）
  static readonly ALIYUN_ACCESS_KEY: string = 'your_access_key';
  static readonly ALIYUN_SECRET_KEY: string = 'your_secret_key';
  static readonly ALIYUN_SIGN_NAME: string = '儿童学习';
  static readonly ALIYUN_TEMPLATE_CODE: string = 'SMS_123456789';

  // 或者使用自己的后端服务器地址
  static readonly SMS_API_URL: string = 'https://your-server.com/api/sms/send';
}

// 用户信息类
export class UserInfo {
  username: string = '';
  password: string = '';
  nickname: string = '';
  phone: string = '';
  createTime: number = 0;

  constructor(username: string, password: string, nickname: string, createTime: number, phone: string = '') {
    this.username = username;
    this.password = password;
    this.nickname = nickname;
    this.createTime = createTime;
    this.phone = phone;
  }
}

// 登录状态类
export class LoginState {
  isLoggedIn: boolean = false;
  username: string = '';
  rememberPassword: boolean = false;
  savedPassword: string = '';
  phone: string = '';

  constructor(isLoggedIn: boolean, username: string, rememberPassword: boolean, savedPassword: string, phone: string = '') {
    this.isLoggedIn = isLoggedIn;
    this.username = username;
    this.rememberPassword = rememberPassword;
    this.savedPassword = savedPassword;
    this.phone = phone;
  }
}

// 操作结果类
export class OperationResult {
  success: boolean = false;
  message: string = '';

  constructor(success: boolean, message: string) {
    this.success = success;
    this.message = message;
  }
}

// 登录结果类
export class LoginResult {
  success: boolean = false;
  message: string = '';
  user: UserInfo | null = null;

  constructor(success: boolean, message: string, user: UserInfo | null = null) {
    this.success = success;
    this.message = message;
    this.user = user;
  }
}

// 验证码信息类
export class VerifyCodeInfo {
  phone: string = '';
  code: string = '';
  expireTime: number = 0;

  constructor(phone: string, code: string, expireTime: number) {
    this.phone = phone;
    this.code = code;
    this.expireTime = expireTime;
  }
}

// 用户服务类
export class UserService {
  private static instance: UserService | null = null;
  private dataPreferences: preferences.Preferences | null = null;
  private static readonly STORE_NAME: string = 'user_store';
  private static readonly USERS_KEY: string = 'registered_users';
  private static readonly PHONE_USERS_KEY: string = 'phone_users';
  private static readonly LOGIN_STATE_KEY: string = 'login_state';
  private static readonly VERIFY_CODE_KEY: string = 'verify_codes';

  private constructor() {}

  // 单例模式
  public static getInstance(): UserService {
    if (UserService.instance === null) {
      UserService.instance = new UserService();
    }
    return UserService.instance;
  }

  // 初始化 Preferences
  public async init(context: common.UIAbilityContext): Promise<void> {
    try {
      this.dataPreferences = await preferences.getPreferences(context, UserService.STORE_NAME);
      console.info('UserService: Preferences 初始化成功');
    } catch (err) {
      console.error('UserService: Preferences 初始化失败', JSON.stringify(err));
    }
  }

  // 获取所有注册用户
  private async getUsers(): Promise<Map<string, UserInfo>> {
    if (this.dataPreferences === null) {
      return new Map<string, UserInfo>();
    }
    try {
      const usersJson = await this.dataPreferences.get(UserService.USERS_KEY, '{}') as string;
      const usersObj: Record<string, object> = JSON.parse(usersJson) as Record<string, object>;
      const usersMap = new Map<string, UserInfo>();
      const keys = Object.keys(usersObj);
      for (let i = 0; i < keys.length; i++) {
        const key = keys[i];
        const userData = usersObj[key] as Record<string, string | number>;
        const user = new UserInfo(
          userData['username'] as string,
          userData['password'] as string,
          userData['nickname'] as string,
          userData['createTime'] as number,
          (userData['phone'] as string) || ''
        );
        usersMap.set(key, user);
      }
      return usersMap;
    } catch (err) {
      console.error('UserService: 获取用户数据失败', JSON.stringify(err));
      return new Map<string, UserInfo>();
    }
  }

  // 保存用户数据
  private async saveUsers(users: Map<string, UserInfo>): Promise<boolean> {
    if (this.dataPreferences === null) {
      return false;
    }
    try {
      const usersObj: Record<string, object> = {};
      users.forEach((value: UserInfo, key: string) => {
        const userRecord: Record<string, string | number> = {
          'username': value.username,
          'password': value.password,
          'nickname': value.nickname,
          'createTime': value.createTime,
          'phone': value.phone
        };
        usersObj[key] = userRecord;
      });
      await this.dataPreferences.put(UserService.USERS_KEY, JSON.stringify(usersObj));
      await this.dataPreferences.flush();
      return true;
    } catch (err) {
      console.error('UserService: 保存用户数据失败', JSON.stringify(err));
      return false;
    }
  }

  // 获取手机号用户映射
  private async getPhoneUsers(): Promise<Map<string, string>> {
    if (this.dataPreferences === null) {
      return new Map<string, string>();
    }
    try {
      const phoneUsersJson = await this.dataPreferences.get(UserService.PHONE_USERS_KEY, '{}') as string;
      const phoneUsersObj: Record<string, string> = JSON.parse(phoneUsersJson) as Record<string, string>;
      const phoneUsersMap = new Map<string, string>();
      const keys = Object.keys(phoneUsersObj);
      for (let i = 0; i < keys.length; i++) {
        const key = keys[i];
        phoneUsersMap.set(key, phoneUsersObj[key]);
      }
      return phoneUsersMap;
    } catch (err) {
      console.error('UserService: 获取手机号用户映射失败', JSON.stringify(err));
      return new Map<string, string>();
    }
  }

  // 保存手机号用户映射
  private async savePhoneUsers(phoneUsers: Map<string, string>): Promise<boolean> {
    if (this.dataPreferences === null) {
      return false;
    }
    try {
      const phoneUsersObj: Record<string, string> = {};
      phoneUsers.forEach((value: string, key: string) => {
        phoneUsersObj[key] = value;
      });
      await this.dataPreferences.put(UserService.PHONE_USERS_KEY, JSON.stringify(phoneUsersObj));
      await this.dataPreferences.flush();
      return true;
    } catch (err) {
      console.error('UserService: 保存手机号用户映射失败', JSON.stringify(err));
      return false;
    }
  }

  // 验证手机号格式
  public isValidPhone(phone: string): boolean {
    const phoneRegex = /^1[3-9]\d{9}$/;
    return phoneRegex.test(phone);
  }

  // 发送验证码
  public async sendVerifyCode(phone: string): Promise<OperationResult> {
    if (!this.isValidPhone(phone)) {
      return new OperationResult(false, '请输入正确的手机号');
    }

    // 生成6位随机验证码
    const code = Math.floor(100000 + Math.random() * 900000).toString();
    const expireTime = Date.now() + 5 * 60 * 1000; // 5分钟有效期

    // 保存验证码到本地
    if (this.dataPreferences !== null) {
      try {
        const codeInfo = new VerifyCodeInfo(phone, code, expireTime);
        const codeRecord: Record<string, string | number> = {
          'phone': codeInfo.phone,
          'code': codeInfo.code,
          'expireTime': codeInfo.expireTime
        };
        await this.dataPreferences.put(UserService.VERIFY_CODE_KEY + '_' + phone, JSON.stringify(codeRecord));
        await this.dataPreferences.flush();

        // 根据配置决定是否调用真实短信API
        if (SmsConfig.USE_REAL_SMS) {
          // 调用真实短信API
          const smsResult = await this.callSmsApi(phone, code);
          if (smsResult) {
            return new OperationResult(true, '验证码已发送到您的手机');
          } else {
            return new OperationResult(false, '短信发送失败，请稍后重试');
          }
        } else {
          // 测试模式：验证码显示在提示中
          console.info('验证码已发送: ' + code + ' (测试模式)');
          return new OperationResult(true, '验证码已发送，验证码是: ' + code);
        }
      } catch (err) {
        console.error('UserService: 保存验证码失败', JSON.stringify(err));
        return new OperationResult(false, '发送验证码失败');
      }
    }
    return new OperationResult(false, '服务未初始化');
  }

  // 调用短信API（通过自建后端服务器）
  private async callSmsApi(phone: string, code: string): Promise<boolean> {
    try {
      const httpRequest = http.createHttp();
      const response = await httpRequest.request(
        SmsConfig.SMS_API_URL,
        {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json'
          },
          extraData: JSON.stringify({
            'phone': phone,
            'code': code
          }),
          connectTimeout: 10000,
          readTimeout: 10000
        }
      );

      httpRequest.destroy();

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result as string) as Record<string, boolean>;
        return result['success'] === true;
      }
      return false;
    } catch (err) {
      console.error('短信API调用失败: ' + JSON.stringify(err));
      return false;
    }
  }

  // 验证验证码
  public async verifyCode(phone: string, code: string): Promise<boolean> {
    if (this.dataPreferences === null) {
      return false;
    }
    try {
      const codeJson = await this.dataPreferences.get(UserService.VERIFY_CODE_KEY + '_' + phone, '') as string;
      if (codeJson === '') {
        return false;
      }
      const codeObj = JSON.parse(codeJson) as Record<string, string | number>;
      const savedCode = codeObj['code'] as string;
      const expireTime = codeObj['expireTime'] as number;

      // 检查是否过期
      if (Date.now() > expireTime) {
        return false;
      }

      return savedCode === code;
    } catch (err) {
      console.error('UserService: 验证码验证失败', JSON.stringify(err));
      return false;
    }
  }

  // 手机号登录/注册
  public async loginByPhone(phone: string, code: string): Promise<LoginResult> {
    if (!this.isValidPhone(phone)) {
      return new LoginResult(false, '请输入正确的手机号');
    }

    if (code.length !== 6) {
      return new LoginResult(false, '请输入6位验证码');
    }

    // 验证验证码
    const isCodeValid = await this.verifyCode(phone, code);
    if (!isCodeValid) {
      return new LoginResult(false, '验证码错误或已过期');
    }

    // 检查手机号是否已注册
    const phoneUsers = await this.getPhoneUsers();
    const users = await this.getUsers();

    if (phoneUsers.has(phone)) {
      // 已注册，直接登录
      const username = phoneUsers.get(phone);
      if (username !== undefined) {
        const user = users.get(username);
        if (user !== undefined) {
          return new LoginResult(true, '登录成功', user);
        }
      }
      return new LoginResult(false, '用户数据异常');
    } else {
      // 未注册，自动注册
      const username = 'phone_' + phone;
      const nickname = '用户' + phone.substring(7);
      const newUser = new UserInfo(username, '', nickname, Date.now(), phone);

      users.set(username, newUser);
      phoneUsers.set(phone, username);

      const savedUsers = await this.saveUsers(users);
      const savedPhoneUsers = await this.savePhoneUsers(phoneUsers);

      if (savedUsers && savedPhoneUsers) {
        return new LoginResult(true, '注册并登录成功', newUser);
      } else {
        return new LoginResult(false, '注册失败，请重试');
      }
    }
  }

  // 绑定手机号到现有账户
  public async bindPhone(username: string, phone: string, code: string): Promise<OperationResult> {
    if (!this.isValidPhone(phone)) {
      return new OperationResult(false, '请输入正确的手机号');
    }

    // 验证验证码
    const isCodeValid = await this.verifyCode(phone, code);
    if (!isCodeValid) {
      return new OperationResult(false, '验证码错误或已过期');
    }

    // 检查手机号是否已被绑定
    const phoneUsers = await this.getPhoneUsers();
    if (phoneUsers.has(phone)) {
      return new OperationResult(false, '该手机号已被其他账户绑定');
    }

    // 更新用户信息
    const users = await this.getUsers();
    const user = users.get(username);
    if (user === undefined) {
      return new OperationResult(false, '用户不存在');
    }

    user.phone = phone;
    users.set(username, user);
    phoneUsers.set(phone, username);

    const savedUsers = await this.saveUsers(users);
    const savedPhoneUsers = await this.savePhoneUsers(phoneUsers);

    if (savedUsers && savedPhoneUsers) {
      return new OperationResult(true, '手机号绑定成功');
    } else {
      return new OperationResult(false, '绑定失败，请重试');
    }
  }

  // 注册用户
  public async register(username: string, password: string, nickname: string): Promise<OperationResult> {
    // 基本验证
    if (!username || !password) {
      return new OperationResult(false, '用户名和密码不能为空');
    }

    // 验证用户名格式
    const usernameValidation: UsernameValidationResult = SecurityUtils.validateUsername(username);
    if (!usernameValidation.valid) {
      return new OperationResult(false, usernameValidation.message);
    }

    // 验证密码强度
    const passwordStrength = SecurityUtils.checkPasswordStrength(password);
    if (!passwordStrength.passed) {
      return new OperationResult(false, passwordStrength.message);
    }

    // 检查用户名是否已存在
    const users = await this.getUsers();
    if (users.has(username)) {
      return new OperationResult(false, '用户名已存在');
    }

    // 加密密码
    const encryptedPassword = SecurityUtils.encryptPassword(password);

    // 清理昵称输入
    const sanitizedNickname = SecurityUtils.sanitizeInput(nickname || username);

    // 创建新用户
    const newUser = new UserInfo(username, encryptedPassword, sanitizedNickname, Date.now());
    users.set(username, newUser);
    const saved = await this.saveUsers(users);

    if (saved) {
      return new OperationResult(true, '注册成功');
    } else {
      return new OperationResult(false, '注册失败，请重试');
    }
  }

  // 登录验证
  public async login(username: string, password: string): Promise<LoginResult> {
    if (!username || !password) {
      return new LoginResult(false, '用户名和密码不能为空');
    }

    const users = await this.getUsers();
    const user = users.get(username);

    if (user === undefined) {
      return new LoginResult(false, '用户不存在');
    }

    // 使用加密密码验证
    const isPasswordCorrect = SecurityUtils.verifyPassword(password, user.password);
    if (!isPasswordCorrect) {
      return new LoginResult(false, '密码错误');
    }

    return new LoginResult(true, '登录成功', user);
  }

  // 保存登录状态
  public async saveLoginState(username: string, rememberPassword: boolean, password: string, phone: string = ''): Promise<void> {
    if (this.dataPreferences === null) {
      return;
    }
    try {
      // 如果记住密码,需要加密后保存
      const savedPassword = rememberPassword ? SecurityUtils.encryptPassword(password) : '';

      const loginState = new LoginState(
        true,
        username,
        rememberPassword,
        savedPassword,
        phone
      );
      const stateRecord: Record<string, boolean | string> = {
        'isLoggedIn': loginState.isLoggedIn,
        'username': loginState.username,
        'rememberPassword': loginState.rememberPassword,
        'savedPassword': loginState.savedPassword,
        'phone': loginState.phone
      };
      await this.dataPreferences.put(UserService.LOGIN_STATE_KEY, JSON.stringify(stateRecord));
      await this.dataPreferences.flush();
    } catch (err) {
      console.error('UserService: 保存登录状态失败', JSON.stringify(err));
    }
  }

  // 获取登录状态
  public async getLoginState(): Promise<LoginState | null> {
    if (this.dataPreferences === null) {
      return null;
    }
    try {
      const stateJson = await this.dataPreferences.get(UserService.LOGIN_STATE_KEY, '') as string;
      if (stateJson !== '') {
        const stateObj = JSON.parse(stateJson) as Record<string, boolean | string>;
        return new LoginState(
          stateObj['isLoggedIn'] as boolean,
          stateObj['username'] as string,
          stateObj['rememberPassword'] as boolean,
          stateObj['savedPassword'] as string,
          (stateObj['phone'] as string) || ''
        );
      }
      return null;
    } catch (err) {
      console.error('UserService: 获取登录状态失败', JSON.stringify(err));
      return null;
    }
  }

  // 清除登录状态
  public async clearLoginState(): Promise<void> {
    if (this.dataPreferences === null) {
      return;
    }
    try {
      await this.dataPreferences.delete(UserService.LOGIN_STATE_KEY);
      await this.dataPreferences.flush();
    } catch (err) {
      console.error('UserService: 清除登录状态失败', JSON.stringify(err));
    }
  }

  // 检查用户是否存在
  public async userExists(username: string): Promise<boolean> {
    const users = await this.getUsers();
    return users.has(username);
  }

  // 检查手机号是否已注册
  public async phoneExists(phone: string): Promise<boolean> {
    const phoneUsers = await this.getPhoneUsers();
    return phoneUsers.has(phone);
  }
}

// 导出单例
export const userService: UserService = UserService.getInstance();
