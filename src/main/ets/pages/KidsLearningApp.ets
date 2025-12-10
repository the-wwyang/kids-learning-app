import { ColorConstants } from '../common/ColorConstants';
// 全局状态管理
import { appStorage } from '../storage/AppStorageManager';
import { achievementManager, Achievement as AchievementData } from '../storage/AchievementManager';
import { themeManager, ThemeConfig } from '../common/ThemeManager';
import { profileService } from '../services/ProfileService';
import { Routes } from '../common/Routes';
import { common } from '@kit.AbilityKit';

// 学习模块数据接口
interface LearningModule {
  title: string;
  icon: string;
  color: string;
  progress: number;
  totalLessons: number;
}

// 游戏数据接口
interface GameItem {
  id: number;
  title: string;
  icon: string;
  description: string;
  color: string;
  highScore: number;
}

// 成就显示数据接口
interface AchievementDisplay {
  icon: string;
  name: string;
  unlocked: boolean;
  description: string;
}

@Entry
@Component
struct KidsLearningApp {
  @State currentTab: number = 0;
  @State userName: string = '加载中...';
  @State userLevel: number = 1;
  @State totalStars: number = 0;
  @State streakDays: number = 0;
  @State completedCourses: number = 0;
  @State unlockedBadges: number = 0;
  @State experiencePoints: number = 0;
  @State nextLevelExp: number = 500;
  @State primaryColor: string = '#FF6B35';
  @State secondaryColor: string = '#FFE5B4';

  // 学习模块数据 - 只保留已实现的功能
  @State learningModules: LearningModule[] = [
    { title: '拼音', icon: '📝', color: '#FFB3BA', progress: 0, totalLessons: 20 },
    { title: '数学', icon: '🔢', color: '#BAFFC9', progress: 0, totalLessons: 30 },
    { title: '绘画', icon: '🎨', color: '#E0BBE4', progress: 0, totalLessons: 10 }
  ];

  // 游戏数据 - 只保留已实现的功能
  @State games: GameItem[] = [
    { id: 1, title: '记忆翻牌', icon: '🃏', description: '提升记忆力', color: '#FFFFBA', highScore: 0 },
    { id: 2, title: '拼图游戏', icon: '🧩', description: '培养耐心和逻辑', color: '#BAFFC9', highScore: 0 }
  ];

  // 成就数据
  @State achievements: AchievementDisplay[] = [];

  private controller: TabsController = new TabsController();

  // 初始化方法
  async aboutToAppear(): Promise<void> {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;

    // 初始化ProfileService（必须第一个初始化）
    await profileService.init(context);

    // 获取当前用户档案
    const currentProfile = profileService.getCurrentProfile();
    if (currentProfile) {
      // 使用档案信息初始化AppStorageManager
      await appStorage.init(context);
      await appStorage.setCurrentUser(currentProfile.id, currentProfile.nickname);
    }

    // 初始化其他管理器
    await achievementManager.init(context);
    await themeManager.init(context);

    // 加载主题颜色
    this.loadThemeColors();
    // 加载用户数据
    await this.loadUserData();
    // 加载学习进度
    await this.loadLearningProgress();
    // 加载成就数据
    await this.loadAchievements();
  }

  // 加载主题颜色
  private loadThemeColors(): void {
    const theme: ThemeConfig = themeManager.getCurrentTheme();
    this.primaryColor = theme.primaryColor;
    this.secondaryColor = theme.secondaryColor;
  }

  // 加载用户数据
  private async loadUserData(): Promise<void> {
    const userData = await appStorage.getCurrentUser();
    if (userData) {
      this.userName = userData.nickname;
      this.userLevel = userData.level;
      this.totalStars = userData.totalStars;
      this.streakDays = userData.streakDays;
      this.experiencePoints = userData.totalExp;
      this.nextLevelExp = (userData.level + 1) * 500;
    }
  }

  // 加载学习进度
  private async loadLearningProgress(): Promise<void> {
    // 加载拼音进度
    const pinyinProgress = await appStorage.getLearningProgress('拼音');
    if (pinyinProgress) {
      this.learningModules[0].progress = pinyinProgress.completedLessons;
    }

    // 加载数学进度
    const mathProgress = await appStorage.getLearningProgress('数学');
    if (mathProgress) {
      this.learningModules[1].progress = mathProgress.completedLessons;
    }

    // 加载绘画进度
    const drawingProgress = await appStorage.getLearningProgress('绘画');
    if (drawingProgress) {
      this.learningModules[2].progress = drawingProgress.completedLessons;
    }

    // 计算完成课程总数
    this.completedCourses = (pinyinProgress?.completedLessons || 0) +
                            (mathProgress?.completedLessons || 0) +
                            (drawingProgress?.completedLessons || 0);
  }

  // 加载成就数据
  private async loadAchievements(): Promise<void> {
    const userAchievements = await achievementManager.getUserAchievements();

    this.achievements = userAchievements.map((achievement: AchievementData) => {
      const display: AchievementDisplay = {
        icon: achievement.icon,
        name: achievement.name,
        unlocked: achievement.unlocked,
        description: achievement.description
      };
      return display;
    });

    // 计算解锁徽章数
    this.unlockedBadges = this.getUnlockedCount();
  }

  // 获取已解锁徽章数量
  private getUnlockedCount(): number {
    let count = 0;
    for (let i = 0; i < this.achievements.length; i++) {
      if (this.achievements[i].unlocked) {
        count++;
      }
    }
    return count;
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.controller }) {
        TabContent() {
          this.HomePage()
        }.tabBar(this.TabBuilder('首页', 0, '🏠'))

        TabContent() {
          this.GamePage()
        }.tabBar(this.TabBuilder('游戏', 1, '🎮'))

        TabContent() {
          this.AchievementPage()
        }.tabBar(this.TabBuilder('成就', 2, '🏆'))

        TabContent() {
          this.ProfilePage()
        }.tabBar(this.TabBuilder('我的', 3, '👤'))
      }
      .vertical(false)
      .barWidth('100%')
      .barHeight(70)
      .animationDuration(300)
      .onChange((index: number) => {
        this.currentTab = index;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  TabBuilder(title: string, index: number, icon: string) {
    Column() {
      Text(icon)
        .fontSize(24)
        .margin({ bottom: 4 })
      Text(title)
        .fontSize(12)
        .fontColor(this.currentTab === index ? this.primaryColor : '#999999')
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .animation({ duration: 200, curve: Curve.EaseOut, tempo: 1.0 })
  }

  @Builder
  HomePage() {
    Column() {
      // 顶部欢迎区域
      Row() {
        Column({ space: 5 }) {
          Text(`你好，${this.userName}！`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
          Text('今天也要加油学习哦')
            .fontSize(14)
            .fontColor('#666666')
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Column() {
          Text('🌟')
            .fontSize(30)
          Text(`${this.totalStars}`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.primaryColor)
        }
      }
      .width('90%')
      .padding(20)
      .backgroundColor(this.secondaryColor)
      .borderRadius(15)
      .margin({ top: 20, bottom: 10 })

      // 今日任务提示
      Row() {
        Text('🔥')
          .fontSize(20)
        Text(`连续学习 ${this.streakDays} 天`)
          .fontSize(14)
          .fontColor(this.primaryColor)
          .margin({ left: 8 })
        Blank()
        Text('查看任务 →')
          .fontSize(12)
          .fontColor(ColorConstants.TEXT_TERTIARY)
      }
      .width('90%')
      .padding({ left: 15, right: 15, top: 10, bottom: 10 })
      .backgroundColor(Color.White)
      .borderRadius(10)
      .margin({ bottom: 15 })
      .onClick(() => {
        this.showDailyTasks();
      })

      // 学习模块网格
      Text('学习模块')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('90%')
        .margin({ bottom: 10 })

      Grid() {
        ForEach(this.learningModules, (module: LearningModule, index: number) => {
          GridItem() {
            this.LearningCard(module, index)
          }
        })
      }
      .columnsTemplate('1fr 1fr')
      .rowsTemplate('1fr 1fr')
      .columnsGap(15)
      .rowsGap(15)
      .width('90%')
      .height(300)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  LearningCard(module: LearningModule, index: number) {
    Column() {
      Text(module.icon)
        .fontSize(40)
        .margin({ bottom: 8 })
      Text(module.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      // 进度条
      Column() {
        Progress({ value: module.progress, total: module.totalLessons, type: ProgressType.Linear })
          .width('80%')
          .height(6)
          .color(this.primaryColor)
          .backgroundColor('#E0E0E0')
        Text(`${module.progress}/${module.totalLessons}`)
          .fontSize(10)
          .fontColor(ColorConstants.TEXT_TERTIARY)
          .margin({ top: 4 })
      }
      .margin({ top: 8 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(module.color)
    .borderRadius(20)
    .justifyContent(FlexAlign.Center)
    .shadow({ radius: 10, color: '#00000015' })
    .onClick(() => {
      this.onModuleClick(module);
    })
    .animation({ duration: 200, curve: Curve.EaseOut, tempo: 1.0 })
  }

  @Builder
  GamePage() {
    Column() {
      Text('🎮 趣味游戏')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 30, bottom: 20 })
        .fontColor('#333333')

      Scroll() {
        Column({ space: 15 }) {
          ForEach(this.games, (game: GameItem) => {
            this.GameCard(game)
          })
        }
        .width('90%')
        .padding({ bottom: 20 })
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  GameCard(game: GameItem) {
    Row() {
      Text(game.icon)
        .fontSize(40)
        .margin({ right: 15 })

      Column({ space: 5 }) {
        Text(game.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        Text(game.description)
          .fontSize(14)
          .fontColor('#666666')
        Row() {
          Text('🏆')
            .fontSize(12)
          Text(`最高分: ${game.highScore}`)
            .fontSize(12)
            .fontColor(this.primaryColor)
            .margin({ left: 4 })
        }
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Button('开始')
        .fontSize(14)
        .fontColor(Color.White)
        .backgroundColor(this.primaryColor)
        .borderRadius(20)
        .height(36)
        .onClick(() => {
          this.onGameStart(game);
        })
    }
    .width('100%')
    .padding(20)
    .backgroundColor(game.color)
    .borderRadius(15)
    .shadow({ radius: 8, color: '#00000010' })
  }

  @Builder
  AchievementPage() {
    Column() {
      Text('🏆 我的成就')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 30, bottom: 20 })
        .fontColor('#333333')

      // 学习统计
      Column() {
        Row() {
          this.StatCard(this.streakDays.toString(), '连续学习天数', '🔥')
          this.StatCard(this.completedCourses.toString(), '完成课程数', '📚')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround)
        .margin({ bottom: 15 })

        Row() {
          this.StatCard(this.totalStars.toString(), '获得星星数', '⭐')
          this.StatCard(this.unlockedBadges.toString(), '解锁徽章数', '🏅')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround)
      }
      .width('90%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(15)
      .margin({ bottom: 20 })

      // 徽章展示
      Row() {
        Text('徽章墙')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        Blank()
        Text(`${this.getUnlockedCount()}/${this.achievements.length}`)
          .fontSize(14)
          .fontColor(ColorConstants.TEXT_TERTIARY)
      }
      .width('90%')
      .margin({ bottom: 15 })

      Grid() {
        ForEach(this.achievements, (achievement: AchievementDisplay) => {
          GridItem() {
            this.BadgeItem(achievement)
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .rowsTemplate('1fr 1fr')
      .columnsGap(10)
      .rowsGap(10)
      .width('90%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  StatCard(value: string, label: string, icon: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(30)
      Text(value)
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.primaryColor)
      Text(label)
        .fontSize(11)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
    }
    .width(140)
    .padding(15)
    .backgroundColor('#FFF4E6')
    .borderRadius(12)
  }

  @Builder
  BadgeItem(achievement: AchievementDisplay) {
    Column({ space: 5 }) {
      Text(achievement.unlocked ? achievement.icon : '🔒')
        .fontSize(30)
      Text(achievement.name)
        .fontSize(10)
        .fontColor(achievement.unlocked ? '#666666' : '#AAAAAA')
        .textAlign(TextAlign.Center)
        .maxLines(1)
    }
    .width('100%')
    .height('100%')
    .padding(8)
    .backgroundColor(achievement.unlocked ? '#FFF9E6' : '#E8E8E8')
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.showAchievementDetail(achievement);
    })
  }

  @Builder
  ProfilePage() {
    Scroll() {
      Column() {
        // 头像和信息
        Column({ space: 10 }) {
          Stack() {
            Text('👧')
              .fontSize(80)
            Text('✏️')
              .fontSize(20)
              .position({ x: 56, y: 56 })
          }
          .margin({ top: 30 })

          Text(this.userName)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
          Text('一起快乐学习吧！')
            .fontSize(14)
            .fontColor('#666666')

          Row({ space: 15 }) {
            Text(`Lv.${this.userLevel}`)
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor(this.primaryColor)
              .padding({ left: 12, right: 12, top: 5, bottom: 5 })
              .borderRadius(15)

            Row() {
              Text('⭐')
                .fontSize(14)
              Text(`${this.totalStars}`)
                .fontSize(14)
                .fontColor(this.primaryColor)
                .margin({ left: 4 })
            }
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
            .backgroundColor(this.secondaryColor)
            .borderRadius(15)
          }
          .margin({ top: 10 })

          // 经验条
          Column() {
            Row() {
              Text('经验值')
                .fontSize(12)
                .fontColor('#666666')
              Blank()
              Text(`${this.experiencePoints}/${this.nextLevelExp}`)
                .fontSize(12)
                .fontColor(this.primaryColor)
            }
            .width('80%')

            Progress({ value: this.experiencePoints, total: this.nextLevelExp, type: ProgressType.Linear })
              .width('80%')
              .height(8)
              .color(this.primaryColor)
              .backgroundColor('#E0E0E0')
              .margin({ top: 5 })
          }
          .margin({ top: 15 })
        }
        .width('100%')
        .padding({ bottom: 25 })
        .backgroundColor(Color.White)
        .margin({ bottom: 20 })

        // 功能列表
        Column() {
          this.SettingItem('学习报告', '📊', '查看学习进度和分析')
          Divider().margin({ left: 50 })
          this.SettingItem('学习提醒', '⏰', '设置每日学习时间')
          Divider().margin({ left: 50 })
          this.SettingItem('家长中心', '👨‍👩‍👧', '家长监控和设置')
          Divider().margin({ left: 50 })
          this.SettingItem('主题皮肤', '🎨', '切换应用主题')
          Divider().margin({ left: 50 })
          this.SettingItem('帮助反馈', '💬', '常见问题和意见反馈')
          Divider().margin({ left: 50 })
          this.SettingItem('设置', '⚙️', '应用设置')
        }
        .width('90%')
        .backgroundColor(Color.White)
        .borderRadius(15)
        .padding(10)
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  SettingItem(title: string, icon: string, subtitle: string) {
    Row() {
      Text(icon)
        .fontSize(24)
        .margin({ right: 15 })

      Column({ space: 3 }) {
        Text(title)
          .fontSize(16)
          .fontColor('#333333')
        Text(subtitle)
          .fontSize(12)
          .fontColor(ColorConstants.TEXT_TERTIARY)
      }
      .alignItems(HorizontalAlign.Start)

      Blank()
      Text('→')
        .fontSize(24)
        .fontColor(ColorConstants.ICON_DISABLED)
    }
    .width('100%')
    .padding(15)
    .onClick(() => {
      this.onSettingClick(title);
    })
  }

  // 事件处理方法
  private showDailyTasks() {
    this.getUIContext().getPromptAction().showToast({
      message: '今日任务：完成1节拼音课程，获得10颗星星！',
      duration: 2000
    });
  }

  private onModuleClick(module: LearningModule) {
    // 根据模块标题跳转到对应页面
    if (module.title === '拼音') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.PINYIN });
    } else if (module.title === '数学') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.MATH });
    } else if (module.title === '绘画') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.DRAWING });
    } else {
      this.getUIContext().getPromptAction().showToast({
        message: `进入${module.title}学习！`,
        duration: 1500
      });
    }
  }

  private onGameStart(game: GameItem) {
    // 跳转到对应游戏页面
    if (game.title === '记忆翻牌') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.MEMORY_GAME });
    } else if (game.title === '拼图游戏') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.PUZZLE_GAME });
    } else {
      this.getUIContext().getPromptAction().showToast({
        message: `开始${game.title}游戏！`,
        duration: 1500
      });
    }
  }

  private showAchievementDetail(achievement: AchievementDisplay) {
    if (achievement.unlocked) {
      this.getUIContext().getPromptAction().showToast({
        message: `${achievement.name}：${achievement.description}`,
        duration: 2000
      });
    } else {
      this.getUIContext().getPromptAction().showToast({
        message: `未解锁 - ${achievement.description}`,
        duration: 2000
      });
    }
  }

  private onSettingClick(title: string) {
    // 根据标题跳转到对应页面
    if (title === '学习报告') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.LEARNING_REPORT });
    } else if (title === '学习提醒') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.LEARNING_REMINDER });
    } else if (title === '家长中心') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.PARENT_CENTER });
    } else if (title === '主题皮肤') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.THEME });
    } else if (title === '帮助反馈') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.HELP_FEEDBACK });
    } else if (title === '设置') {
      this.getUIContext().getRouter().pushUrl({ url: Routes.SETTINGS });
    } else {
      this.getUIContext().getPromptAction().showToast({
        message: `打开${title}`,
        duration: 1000
      });
    }
  }
}
