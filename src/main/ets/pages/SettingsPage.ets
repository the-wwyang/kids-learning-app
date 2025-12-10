import { ColorConstants } from '../common/ColorConstants';
/**
 * 设置页面
 * 用户偏好设置和应用配置
 */
import router from '@ohos.router';
import { UserSettings, UserSettingsStorageService } from '../storage/UserSettingsStorageService';
import { Difficulty, QuestionType } from '../services/QuestionGenerator';
import { AudioManager } from '../utils/AudioManager';

@Entry
@Component
struct SettingsPage {
  @State settings: UserSettings | null = null;
  @State isLoading: boolean = true;

  async aboutToAppear(): Promise<void> {
    await this.loadSettings();
  }

  /**
   * 加载设置
   */
  private async loadSettings(): Promise<void> {
    try {
      this.isLoading = true;
      this.settings = await UserSettingsStorageService.loadSettings();

      // 应用音频设置
      const audioManager = AudioManager.getInstance();
      audioManager.setSoundEnabled(this.settings.audio.soundEnabled);
      audioManager.setMusicEnabled(this.settings.audio.musicEnabled);
      audioManager.setSoundVolume(this.settings.audio.soundVolume);
      audioManager.setMusicVolume(this.settings.audio.musicVolume);

      this.isLoading = false;
    } catch (error) {
      console.error('[SettingsPage] Failed to load settings:', error);
      this.isLoading = false;
    }
  }

  /**
   * 保存设置
   */
  private async saveSettings(): Promise<void> {
    if (this.settings) {
      try {
        await UserSettingsStorageService.saveSettings(this.settings);
        console.log('[SettingsPage] Settings saved');
      } catch (error) {
        console.error('[SettingsPage] Failed to save settings:', error);
      }
    }
  }

  /**
   * 切换音效
   */
  private async toggleSound(enabled: boolean): Promise<void> {
    if (this.settings) {
      this.settings.audio.soundEnabled = enabled;
      AudioManager.getInstance().setSoundEnabled(enabled);
      await this.saveSettings();
    }
  }

  /**
   * 切换音乐
   */
  private async toggleMusic(enabled: boolean): Promise<void> {
    if (this.settings) {
      this.settings.audio.musicEnabled = enabled;
      AudioManager.getInstance().setMusicEnabled(enabled);
      await this.saveSettings();
    }
  }

  /**
   * 设置音效音量
   */
  private async setSoundVolume(volume: number): Promise<void> {
    if (this.settings) {
      this.settings.audio.soundVolume = volume;
      AudioManager.getInstance().setSoundVolume(volume);
      await this.saveSettings();
    }
  }

  /**
   * 设置音乐音量
   */
  private async setMusicVolume(volume: number): Promise<void> {
    if (this.settings) {
      this.settings.audio.musicVolume = volume;
      AudioManager.getInstance().setMusicVolume(volume);
      await this.saveSettings();
    }
  }

  /**
   * 切换震动
   */
  private async toggleVibration(): Promise<void> {
    if (this.settings) {
      const newValue = await UserSettingsStorageService.toggleSetting('vibrationEnabled');
      this.settings.vibrationEnabled = newValue;
    }
  }

  /**
   * 切换答案解析
   */
  private async toggleExplanation(): Promise<void> {
    if (this.settings) {
      const newValue = await UserSettingsStorageService.toggleSetting('showExplanation');
      this.settings.showExplanation = newValue;
    }
  }

  /**
   * 切换自动保存
   */
  private async toggleAutoSave(): Promise<void> {
    if (this.settings) {
      const newValue = await UserSettingsStorageService.toggleSetting('autoSave');
      this.settings.autoSave = newValue;
    }
  }

  /**
   * 重置设置
   */
  private async resetSettings(): Promise<void> {
    try {
      await UserSettingsStorageService.resetToDefaults();
      await this.loadSettings();
      console.log('[SettingsPage] Reset to defaults');
    } catch (error) {
      console.error('[SettingsPage] Failed to reset settings:', error);
    }
  }

  /**
   * 返回上一页
   */
  private goBack(): void {
    router.back();
  }

  build() {
    Column() {
      // 顶部导航栏
      this.buildHeader()

      if (this.isLoading || !this.settings) {
        // 加载中
        this.buildLoadingView()
      } else {
        // 内容区域
        Scroll() {
          Column() {
            // 音频设置
            this.buildAudioSettings()

            // 学习偏好
            this.buildLearningPreferences()

            // 显示设置
            this.buildDisplaySettings()

            // 其他设置
            this.buildOtherSettings()

            // 重置按钮
            this.buildResetButton()
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 20 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
        .scrollBarColor('#999999')
        .scrollBarWidth(4)
        .edgeEffect(EdgeEffect.Spring)
        .friction(0.6)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  /**
   * 构建顶部导航栏
   */
  @Builder
  buildHeader() {
    Row() {
      // 返回按钮
      Button() {
        Text('←')
          .fontSize(24)
          .fontColor('#333333')
      }
      .width(40)
      .height(40)
      .backgroundColor(Color.Transparent)
      .onClick(() => this.goBack())

      // 标题
      Text('设置')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      // 占位
      Row()
        .width(40)
        .height(40)
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#FFFFFF')
  }

  /**
   * 构建加载视图
   */
  @Builder
  buildLoadingView() {
    Column() {
      LoadingProgress()
        .width(50)
        .height(50)
        .color('#FF6B4EFF')

      Text('加载中...')
        .fontSize(14)
        .fontColor(ColorConstants.TEXT_TERTIARY)
        .margin({ top: 12 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 构建音频设置
   */
  @Builder
  buildAudioSettings() {
    Column() {
      Text('🔊 音频设置')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      // 音效开关
      Row() {
        Text('音效')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.settings!.audio.soundEnabled })
          .selectedColor('#FF6B4EFF')
          .onChange((isOn: boolean) => {
            this.toggleSound(isOn);
          })
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      // 音效音量
      if (this.settings!.audio.soundEnabled) {
        Row() {
          Text('音效音量')
            .fontSize(14)
            .fontColor('#666666')
            .width(80)

          Slider({
            value: this.settings!.audio.soundVolume * 100,
            min: 0,
            max: 100,
            step: 10,
            style: SliderStyle.OutSet
          })
            .blockColor('#FF6B4EFF')
            .trackColor('#E0E0E0')
            .selectedColor('#FF6B4EFF')
            .layoutWeight(1)
            .onChange((value: number) => {
              this.setSoundVolume(value / 100);
            })

          Text(`${Math.round(this.settings!.audio.soundVolume * 100)}`)
            .fontSize(14)
            .fontColor('#666666')
            .width(40)
            .textAlign(TextAlign.End)
        }
        .width('100%')
        .padding({ top: 8, bottom: 8 })
      }

      Divider()
        .margin({ top: 8, bottom: 8 })

      // 音乐开关
      Row() {
        Text('背景音乐')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.settings!.audio.musicEnabled })
          .selectedColor('#FF6B4EFF')
          .onChange((isOn: boolean) => {
            this.toggleMusic(isOn);
          })
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      // 音乐音量
      if (this.settings!.audio.musicEnabled) {
        Row() {
          Text('音乐音量')
            .fontSize(14)
            .fontColor('#666666')
            .width(80)

          Slider({
            value: this.settings!.audio.musicVolume * 100,
            min: 0,
            max: 100,
            step: 10,
            style: SliderStyle.OutSet
          })
            .blockColor('#FF6B4EFF')
            .trackColor('#E0E0E0')
            .selectedColor('#FF6B4EFF')
            .layoutWeight(1)
            .onChange((value: number) => {
              this.setMusicVolume(value / 100);
            })

          Text(`${Math.round(this.settings!.audio.musicVolume * 100)}`)
            .fontSize(14)
            .fontColor('#666666')
            .width(40)
            .textAlign(TextAlign.End)
        }
        .width('100%')
        .padding({ top: 8, bottom: 8 })
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 16 })
  }

  /**
   * 构建学习偏好
   */
  @Builder
  buildLearningPreferences() {
    Column() {
      Text('📚 学习偏好')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      // 每日目标
      Row() {
        Text('每日目标')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Text(`${this.settings!.dailyGoal} 题`)
          .fontSize(14)
          .fontColor('#FF6B4EFF')
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      Divider()
        .margin({ top: 8, bottom: 8 })

      // 显示答案解析
      Row() {
        Text('显示答案解析')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.settings!.showExplanation })
          .selectedColor('#FF6B4EFF')
          .onChange(() => {
            this.toggleExplanation();
          })
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      Divider()
        .margin({ top: 8, bottom: 8 })

      // 震动反馈
      Row() {
        Text('震动反馈')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.settings!.vibrationEnabled })
          .selectedColor('#FF6B4EFF')
          .onChange(() => {
            this.toggleVibration();
          })
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 12 })
  }

  /**
   * 构建显示设置
   */
  @Builder
  buildDisplaySettings() {
    Column() {
      Text('🎨 显示设置')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      // 主题模式
      Row() {
        Text('主题模式')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Text(this.getThemeText(this.settings!.themeMode))
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      Divider()
        .margin({ top: 8, bottom: 8 })

      // 字体大小
      Row() {
        Text('字体大小')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Text(this.getFontSizeText(this.settings!.fontSize))
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 12 })
  }

  /**
   * 构建其他设置
   */
  @Builder
  buildOtherSettings() {
    Column() {
      Text('⚙️ 其他设置')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      // 自动保存
      Row() {
        Text('自动保存进度')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.settings!.autoSave })
          .selectedColor('#FF6B4EFF')
          .onChange(() => {
            this.toggleAutoSave();
          })
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      Divider()
        .margin({ top: 8, bottom: 8 })

      // 应用版本
      Row() {
        Text('应用版本')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)

        Text('1.0.0')
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 12 })
  }

  /**
   * 构建重置按钮
   */
  @Builder
  buildResetButton() {
    Button('恢复默认设置')
      .width('100%')
      .fontSize(16)
      .fontColor('#FF5252')
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .padding({ top: 16, bottom: 16 })
      .margin({ top: 12 })
      .onClick(() => {
        this.resetSettings();
      })
  }

  /**
   * 获取主题文本
   */
  private getThemeText(mode: 'light' | 'dark' | 'auto'): string {
    if (mode === 'light') return '浅色';
    if (mode === 'dark') return '深色';
    return '跟随系统';
  }

  /**
   * 获取字体大小文本
   */
  private getFontSizeText(size: 'small' | 'medium' | 'large'): string {
    if (size === 'small') return '小';
    if (size === 'large') return '大';
    return '中';
  }
}
