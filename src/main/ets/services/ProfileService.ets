/**
 * 用户档案管理服务
 * 简化的单机版用户管理，无需登录注册
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { StorageKeys } from '../common/Constants';

/**
 * 用户档案模型
 */
export class UserProfile {
  id: string = '';              // 档案ID（使用UUID）
  nickname: string = '';         // 昵称
  avatar: string = '👧';         // 头像emoji
  createTime: number = 0;        // 创建时间戳

  constructor(id: string, nickname: string, avatar: string = '👧', createTime: number = Date.now()) {
    this.id = id;
    this.nickname = nickname;
    this.avatar = avatar;
    this.createTime = createTime;
  }
}

/**
 * 档案数据接口（用于序列化）
 */
interface ProfileData {
  id: string;
  nickname: string;
  avatar: string;
  createTime: number;
}

/**
 * 用户档案服务类
 */
export class ProfileService {
  private static instance: ProfileService | null = null;
  private dataPreferences: preferences.Preferences | null = null;
  private currentProfile: UserProfile | null = null;

  private constructor() {}

  /**
   * 获取单例
   */
  public static getInstance(): ProfileService {
    if (ProfileService.instance === null) {
      ProfileService.instance = new ProfileService();
    }
    return ProfileService.instance;
  }

  /**
   * 初始化服务
   */
  public async init(context: common.UIAbilityContext): Promise<void> {
    try {
      this.dataPreferences = await preferences.getPreferences(context, StorageKeys.USER_STORE);
      console.info('ProfileService: 初始化成功');

      // 自动加载或创建默认档案
      await this.loadOrCreateDefaultProfile();
    } catch (err) {
      console.error('ProfileService: 初始化失败', JSON.stringify(err));
    }
  }

  /**
   * 加载或创建默认档案
   */
  private async loadOrCreateDefaultProfile(): Promise<void> {
    // 尝试加载当前档案
    const currentProfileId = await this.getCurrentProfileId();

    if (currentProfileId) {
      // 加载现有档案
      const profile = await this.getProfileById(currentProfileId);
      if (profile) {
        this.currentProfile = profile;
        console.info('ProfileService: 加载现有档案', profile.nickname);
        return;
      }
    }

    // 没有档案，创建默认档案
    const defaultProfile = await this.createProfile('小朋友', '👧');
    if (defaultProfile) {
      this.currentProfile = defaultProfile;
      await this.setCurrentProfileId(defaultProfile.id);
      console.info('ProfileService: 创建默认档案', defaultProfile.nickname);
    }
  }

  /**
   * 生成UUID
   */
  private generateUUID(): string {
    return 'profile_' + Date.now() + '_' + Math.random().toString(36).substring(2, 9);
  }

  /**
   * 创建新档案
   */
  public async createProfile(nickname: string, avatar: string = '👧'): Promise<UserProfile | null> {
    if (this.dataPreferences === null) {
      return null;
    }

    try {
      const profileId = this.generateUUID();
      const profile = new UserProfile(profileId, nickname, avatar);

      // 保存档案
      const profiles = await this.getAllProfiles();
      profiles.push(profile);
      await this.saveAllProfiles(profiles);

      return profile;
    } catch (err) {
      console.error('ProfileService: 创建档案失败', JSON.stringify(err));
      return null;
    }
  }

  /**
   * 获取所有档案
   */
  public async getAllProfiles(): Promise<UserProfile[]> {
    if (this.dataPreferences === null) {
      return [];
    }

    try {
      const profilesJson = await this.dataPreferences.get(StorageKeys.PROFILES_LIST, '[]') as string;
      const profilesData = JSON.parse(profilesJson) as Array<Record<string, string | number>>;

      return profilesData.map(data => new UserProfile(
        data['id'] as string,
        data['nickname'] as string,
        data['avatar'] as string,
        data['createTime'] as number
      ));
    } catch (err) {
      console.error('ProfileService: 获取档案列表失败', JSON.stringify(err));
      return [];
    }
  }

  /**
   * 保存所有档案
   */
  private async saveAllProfiles(profiles: UserProfile[]): Promise<boolean> {
    if (this.dataPreferences === null) {
      return false;
    }

    try {
      const profilesData: ProfileData[] = profiles.map((profile: UserProfile): ProfileData => ({
        id: profile.id,
        nickname: profile.nickname,
        avatar: profile.avatar,
        createTime: profile.createTime
      }));

      await this.dataPreferences.put(StorageKeys.PROFILES_LIST, JSON.stringify(profilesData));
      await this.dataPreferences.flush();
      return true;
    } catch (err) {
      console.error('ProfileService: 保存档案列表失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 根据ID获取档案
   */
  public async getProfileById(profileId: string): Promise<UserProfile | null> {
    const profiles = await this.getAllProfiles();
    return profiles.find(p => p.id === profileId) || null;
  }

  /**
   * 切换当前档案
   */
  public async switchProfile(profileId: string): Promise<boolean> {
    const profile = await this.getProfileById(profileId);
    if (profile) {
      this.currentProfile = profile;
      await this.setCurrentProfileId(profileId);
      return true;
    }
    return false;
  }

  /**
   * 获取当前档案ID
   */
  private async getCurrentProfileId(): Promise<string | null> {
    if (this.dataPreferences === null) {
      return null;
    }

    try {
      const profileId = await this.dataPreferences.get(StorageKeys.CURRENT_PROFILE, '') as string;
      return profileId || null;
    } catch (err) {
      console.error('ProfileService: 获取当前档案ID失败', JSON.stringify(err));
      return null;
    }
  }

  /**
   * 设置当前档案ID
   */
  private async setCurrentProfileId(profileId: string): Promise<boolean> {
    if (this.dataPreferences === null) {
      return false;
    }

    try {
      await this.dataPreferences.put(StorageKeys.CURRENT_PROFILE, profileId);
      await this.dataPreferences.flush();
      return true;
    } catch (err) {
      console.error('ProfileService: 设置当前档案ID失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 获取当前档案
   */
  public getCurrentProfile(): UserProfile | null {
    return this.currentProfile;
  }

  /**
   * 更新当前档案信息
   */
  public async updateCurrentProfile(nickname?: string, avatar?: string): Promise<boolean> {
    if (this.currentProfile === null) {
      return false;
    }

    try {
      if (nickname) {
        this.currentProfile.nickname = nickname;
      }
      if (avatar) {
        this.currentProfile.avatar = avatar;
      }

      // 更新档案列表
      const profiles = await this.getAllProfiles();
      const index = profiles.findIndex(p => p.id === this.currentProfile!.id);
      if (index !== -1) {
        profiles[index] = this.currentProfile;
        return await this.saveAllProfiles(profiles);
      }
      return false;
    } catch (err) {
      console.error('ProfileService: 更新档案失败', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 删除档案
   */
  public async deleteProfile(profileId: string): Promise<boolean> {
    try {
      const profiles = await this.getAllProfiles();
      const filteredProfiles = profiles.filter(p => p.id !== profileId);

      if (filteredProfiles.length === profiles.length) {
        return false; // 档案不存在
      }

      // 如果删除的是当前档案，切换到第一个档案
      if (this.currentProfile && this.currentProfile.id === profileId) {
        if (filteredProfiles.length > 0) {
          await this.switchProfile(filteredProfiles[0].id);
        } else {
          // 如果没有其他档案，创建新的默认档案
          const newProfile = await this.createProfile('小朋友', '👧');
          if (newProfile) {
            await this.switchProfile(newProfile.id);
          }
        }
      }

      return await this.saveAllProfiles(filteredProfiles);
    } catch (err) {
      console.error('ProfileService: 删除档案失败', JSON.stringify(err));
      return false;
    }
  }
}

// 导出单例
export const profileService: ProfileService = ProfileService.getInstance();
