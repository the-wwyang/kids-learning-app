/**
 * 音效管理器
 * 负责管理应用中的音效播放
 * 注意：这是基础框架，实际音频播放需要集成 HarmonyOS 的 media API
 */

/**
 * 音效类型枚举
 */
export enum SoundType {
  // 按钮音效
  BUTTON_CLICK = 'button_click',
  BUTTON_HOVER = 'button_hover',

  // 答题音效
  ANSWER_CORRECT = 'answer_correct',
  ANSWER_WRONG = 'answer_wrong',
  ANSWER_SUBMIT = 'answer_submit',

  // 成就音效
  ACHIEVEMENT_UNLOCK = 'achievement_unlock',
  LEVEL_UP = 'level_up',
  STAR_EARN = 'star_earn',

  // 反馈音效
  SUCCESS = 'success',
  ERROR = 'error',
  WARNING = 'warning',
  INFO = 'info',

  // 背景音乐
  BGM_MAIN = 'bgm_main',
  BGM_GAME = 'bgm_game'
}

/**
 * 音效配置接口
 */
export interface SoundConfig {
  /** 音效类型 */
  type: SoundType;
  /** 音频文件路径 */
  path: string;
  /** 音量 (0-1) */
  volume: number;
  /** 是否循环播放 */
  loop: boolean;
  /** 是否预加载 */
  preload: boolean;
}

/**
 * 音频设置接口
 */
export interface AudioSettings {
  /** 是否启用音效 */
  soundEnabled: boolean;
  /** 是否启用音乐 */
  musicEnabled: boolean;
  /** 音效音量 (0-1) */
  soundVolume: number;
  /** 音乐音量 (0-1) */
  musicVolume: number;
}

/**
 * 音频播放器实例接口（预留用于实际音频API）
 */
interface AudioPlayerInstance {
  /** 音频源路径 */
  src?: string;
  /** 音量 */
  volume?: number;
  /** 是否循环 */
  loop?: boolean;
  /** 播放方法（预留） */
  play?: () => void;
  /** 停止方法（预留） */
  stop?: () => void;
  /** 暂停方法（预留） */
  pause?: () => void;
  /** 释放方法（预留） */
  release?: () => void;
}

/**
 * 音效管理器类
 */
export class AudioManager {
  /** 单例实例 */
  private static readonly instance: AudioManager = new AudioManager();

  /** 音效配置映射 */
  private soundConfigs: Map<SoundType, SoundConfig>;

  /** 音频设置 */
  private settings: AudioSettings;

  /** 已加载的音频实例（预留） */
  private loadedSounds: Map<SoundType, AudioPlayerInstance>;

  /**
   * 私有构造函数
   */
  private constructor() {
    this.soundConfigs = new Map();
    this.loadedSounds = new Map();
    this.settings = {
      soundEnabled: true,
      musicEnabled: true,
      soundVolume: 0.7,
      musicVolume: 0.5
    };

    // 初始化音效配置
    this.initializeSoundConfigs();
  }

  /**
   * 获取单例实例
   */
  static getInstance(): AudioManager {
    return AudioManager.instance;
  }

  /**
   * 初始化音效配置
   */
  private initializeSoundConfigs(): void {
    // 按钮音效
    this.registerSound({
      type: SoundType.BUTTON_CLICK,
      path: 'sounds/button_click.mp3',
      volume: 0.6,
      loop: false,
      preload: true
    });

    this.registerSound({
      type: SoundType.BUTTON_HOVER,
      path: 'sounds/button_hover.mp3',
      volume: 0.3,
      loop: false,
      preload: true
    });

    // 答题音效
    this.registerSound({
      type: SoundType.ANSWER_CORRECT,
      path: 'sounds/correct.mp3',
      volume: 0.8,
      loop: false,
      preload: true
    });

    this.registerSound({
      type: SoundType.ANSWER_WRONG,
      path: 'sounds/wrong.mp3',
      volume: 0.6,
      loop: false,
      preload: true
    });

    this.registerSound({
      type: SoundType.ANSWER_SUBMIT,
      path: 'sounds/submit.mp3',
      volume: 0.5,
      loop: false,
      preload: true
    });

    // 成就音效
    this.registerSound({
      type: SoundType.ACHIEVEMENT_UNLOCK,
      path: 'sounds/achievement.mp3',
      volume: 0.9,
      loop: false,
      preload: true
    });

    this.registerSound({
      type: SoundType.LEVEL_UP,
      path: 'sounds/level_up.mp3',
      volume: 0.9,
      loop: false,
      preload: true
    });

    this.registerSound({
      type: SoundType.STAR_EARN,
      path: 'sounds/star.mp3',
      volume: 0.7,
      loop: false,
      preload: true
    });

    // 反馈音效
    this.registerSound({
      type: SoundType.SUCCESS,
      path: 'sounds/success.mp3',
      volume: 0.7,
      loop: false,
      preload: true
    });

    this.registerSound({
      type: SoundType.ERROR,
      path: 'sounds/error.mp3',
      volume: 0.6,
      loop: false,
      preload: true
    });

    // 背景音乐
    this.registerSound({
      type: SoundType.BGM_MAIN,
      path: 'music/main_bgm.mp3',
      volume: 0.3,
      loop: true,
      preload: false
    });

    this.registerSound({
      type: SoundType.BGM_GAME,
      path: 'music/game_bgm.mp3',
      volume: 0.3,
      loop: true,
      preload: false
    });
  }

  /**
   * 注册音效配置
   */
  private registerSound(config: SoundConfig): void {
    this.soundConfigs.set(config.type, config);
  }

  /**
   * 播放音效
   * @param type 音效类型
   * @param volumeOverride 覆盖音量（可选）
   */
  playSound(type: SoundType, volumeOverride?: number): void {
    // 检查音效是否启用
    if (!this.settings.soundEnabled && !this.isBackgroundMusic(type)) {
      return;
    }

    if (!this.settings.musicEnabled && this.isBackgroundMusic(type)) {
      return;
    }

    const config = this.soundConfigs.get(type);
    if (!config) {
      console.warn(`Sound config not found for type: ${type}`);
      return;
    }

    // 计算实际音量
    const baseVolume = this.isBackgroundMusic(type)
      ? this.settings.musicVolume
      : this.settings.soundVolume;
    const actualVolume = volumeOverride !== undefined
      ? volumeOverride
      : config.volume * baseVolume;

    // TODO: 实际播放音频
    // 这里需要集成 HarmonyOS 的 media.createAudioPlayer() API
    console.log(`Playing sound: ${type}, volume: ${actualVolume}`);

    /*
    实际实现示例：
    import media from '@ohos.multimedia.media';

    const audioPlayer = await media.createAudioPlayer();
    audioPlayer.src = config.path;
    audioPlayer.volume = actualVolume;
    audioPlayer.loop = config.loop;
    await audioPlayer.play();

    this.loadedSounds.set(type, audioPlayer);
    */
  }

  /**
   * 停止音效
   * @param type 音效类型
   */
  stopSound(type: SoundType): void {
    const audioPlayer = this.loadedSounds.get(type);
    if (audioPlayer) {
      // TODO: 停止播放
      // audioPlayer.stop();
      console.log(`Stopping sound: ${type}`);
    }
  }

  /**
   * 暂停音效
   * @param type 音效类型
   */
  pauseSound(type: SoundType): void {
    const audioPlayer = this.loadedSounds.get(type);
    if (audioPlayer) {
      // TODO: 暂停播放
      // audioPlayer.pause();
      console.log(`Pausing sound: ${type}`);
    }
  }

  /**
   * 恢复音效
   * @param type 音效类型
   */
  resumeSound(type: SoundType): void {
    const audioPlayer = this.loadedSounds.get(type);
    if (audioPlayer) {
      // TODO: 恢复播放
      // audioPlayer.play();
      console.log(`Resuming sound: ${type}`);
    }
  }

  /**
   * 判断是否为背景音乐
   */
  private isBackgroundMusic(type: SoundType): boolean {
    return type === SoundType.BGM_MAIN || type === SoundType.BGM_GAME;
  }

  /**
   * 设置音效开关
   */
  setSoundEnabled(enabled: boolean): void {
    this.settings.soundEnabled = enabled;
    if (!enabled) {
      // 停止所有非音乐音效
      for (const type of this.soundConfigs.keys()) {
        if (!this.isBackgroundMusic(type)) {
          this.stopSound(type);
        }
      }
    }
  }

  /**
   * 设置音乐开关
   */
  setMusicEnabled(enabled: boolean): void {
    this.settings.musicEnabled = enabled;
    if (!enabled) {
      // 停止所有背景音乐
      this.stopSound(SoundType.BGM_MAIN);
      this.stopSound(SoundType.BGM_GAME);
    }
  }

  /**
   * 设置音效音量
   */
  setSoundVolume(volume: number): void {
    this.settings.soundVolume = Math.max(0, Math.min(1, volume));
  }

  /**
   * 设置音乐音量
   */
  setMusicVolume(volume: number): void {
    this.settings.musicVolume = Math.max(0, Math.min(1, volume));

    // 更新正在播放的背景音乐音量
    // TODO: 更新音量
  }

  /**
   * 获取当前设置
   */
  getSettings(): AudioSettings {
    return {
      soundEnabled: this.settings.soundEnabled,
      musicEnabled: this.settings.musicEnabled,
      soundVolume: this.settings.soundVolume,
      musicVolume: this.settings.musicVolume
    };
  }

  /**
   * 预加载音效
   */
  async preloadSounds(): Promise<void> {
    const preloadList = Array.from(this.soundConfigs.values())
      .filter(config => config.preload);

    console.log(`Preloading ${preloadList.length} sounds...`);

    // TODO: 实际预加载音频文件
    /*
    for (const config of preloadList) {
      const audioPlayer = await media.createAudioPlayer();
      audioPlayer.src = config.path;
      this.loadedSounds.set(config.type, audioPlayer);
    }
    */
  }

  /**
   * 释放资源
   */
  release(): void {
    // TODO: 释放所有音频资源
    const soundEntries = Array.from(this.loadedSounds.entries());
    for (let i = 0; i < soundEntries.length; i++) {
      const entry = soundEntries[i];
      const type = entry[0];
      const audioPlayer = entry[1];
      // audioPlayer.release();
      console.log(`Releasing sound: ${type}`);
    }
    this.loadedSounds.clear();
  }
}

/**
 * 音效辅助函数
 */
export class SoundHelper {
  /**
   * 播放按钮点击音效
   */
  static playButtonClick(): void {
    AudioManager.getInstance().playSound(SoundType.BUTTON_CLICK);
  }

  /**
   * 播放答对音效
   */
  static playCorrect(): void {
    AudioManager.getInstance().playSound(SoundType.ANSWER_CORRECT);
  }

  /**
   * 播放答错音效
   */
  static playWrong(): void {
    AudioManager.getInstance().playSound(SoundType.ANSWER_WRONG);
  }

  /**
   * 播放成就解锁音效
   */
  static playAchievementUnlock(): void {
    AudioManager.getInstance().playSound(SoundType.ACHIEVEMENT_UNLOCK);
  }

  /**
   * 播放星星获得音效
   */
  static playStarEarn(): void {
    AudioManager.getInstance().playSound(SoundType.STAR_EARN);
  }

  /**
   * 播放升级音效
   */
  static playLevelUp(): void {
    AudioManager.getInstance().playSound(SoundType.LEVEL_UP);
  }

  /**
   * 开始播放背景音乐
   */
  static playMainBGM(): void {
    AudioManager.getInstance().playSound(SoundType.BGM_MAIN);
  }

  /**
   * 停止背景音乐
   */
  static stopMainBGM(): void {
    AudioManager.getInstance().stopSound(SoundType.BGM_MAIN);
  }
}
