/**
 * 音频播放服务
 * 用于播放拼音发音等音频资源
 */
import { media } from '@kit.MediaKit';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

/**
 * 音频播放器服务类
 */
export class AudioService {
  private static instance: AudioService | null = null;
  private context: common.UIAbilityContext | null = null;
  private avPlayer: media.AVPlayer | null = null;
  private isPlaying: boolean = false;

  private constructor() {}

  /**
   * 获取单例
   */
  public static getInstance(): AudioService {
    if (AudioService.instance === null) {
      AudioService.instance = new AudioService();
    }
    return AudioService.instance;
  }

  /**
   * 初始化服务
   */
  public async init(context: common.UIAbilityContext): Promise<void> {
    this.context = context;
    try {
      // 创建AVPlayer实例
      this.avPlayer = await media.createAVPlayer();
      console.info('AudioService: 初始化成功');

      // 设置状态变化回调
      this.setupStateCallbacks();
    } catch (err) {
      console.error('AudioService: 初始化失败', JSON.stringify(err));
    }
  }

  /**
   * 设置状态回调
   */
  private setupStateCallbacks(): void {
    if (this.avPlayer === null) {
      return;
    }

    // 播放完成回调
    this.avPlayer.on('stateChange', (state: string) => {
      console.info(`AudioService: 状态变化 - ${state}`);
      if (state === 'completed') {
        this.isPlaying = false;
      }
    });

    // 错误回调
    this.avPlayer.on('error', (err: BusinessError) => {
      console.error('AudioService: 播放错误', JSON.stringify(err));
      this.isPlaying = false;
    });
  }

  /**
   * 播放音频文件
   * @param audioFileName 音频文件名（不含路径，如 "bo.mp3"）
   * @returns Promise<boolean> 播放是否成功
   */
  public async playAudio(audioFileName: string): Promise<boolean> {
    if (this.avPlayer === null || this.context === null) {
      console.error('AudioService: 服务未初始化');
      return false;
    }

    // 如果正在播放,先停止
    if (this.isPlaying) {
      await this.stopAudio();
    }

    try {
      // 构建音频文件路径
      // 假设音频文件放在 entry/src/main/resources/rawfile/audio/ 目录下
      const audioPath = `entry/resources/rawfile/audio/${audioFileName}`;

      // 重置播放器
      await this.avPlayer.reset();

      // 设置音频源
      this.avPlayer.url = audioPath;

      // 准备播放
      await this.avPlayer.prepare();

      // 开始播放
      await this.avPlayer.play();
      this.isPlaying = true;

      console.info(`AudioService: 开始播放 ${audioFileName}`);
      return true;
    } catch (err) {
      console.error('AudioService: 播放失败', JSON.stringify(err));
      this.isPlaying = false;
      return false;
    }
  }

  /**
   * 停止播放
   */
  public async stopAudio(): Promise<void> {
    if (this.avPlayer === null || !this.isPlaying) {
      return;
    }

    try {
      await this.avPlayer.stop();
      this.isPlaying = false;
      console.info('AudioService: 停止播放');
    } catch (err) {
      console.error('AudioService: 停止失败', JSON.stringify(err));
    }
  }

  /**
   * 暂停播放
   */
  public async pauseAudio(): Promise<void> {
    if (this.avPlayer === null || !this.isPlaying) {
      return;
    }

    try {
      await this.avPlayer.pause();
      this.isPlaying = false;
      console.info('AudioService: 暂停播放');
    } catch (err) {
      console.error('AudioService: 暂停失败', JSON.stringify(err));
    }
  }

  /**
   * 获取播放状态
   */
  public getPlayingState(): boolean {
    return this.isPlaying;
  }

  /**
   * 释放资源
   */
  public async release(): Promise<void> {
    if (this.avPlayer === null) {
      return;
    }

    try {
      if (this.isPlaying) {
        await this.stopAudio();
      }
      await this.avPlayer.release();
      this.avPlayer = null;
      console.info('AudioService: 资源释放成功');
    } catch (err) {
      console.error('AudioService: 资源释放失败', JSON.stringify(err));
    }
  }
}

// 导出单例
export const audioService: AudioService = AudioService.getInstance();
