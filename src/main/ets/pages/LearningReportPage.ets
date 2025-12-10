import { ColorConstants } from '../common/ColorConstants';
// 学习报告页面
import { appStorage, LearningProgress } from '../storage/AppStorageManager';
import { achievementManager } from '../storage/AchievementManager';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct LearningReportPage {
  @State userName: string = '';
  @State userLevel: number = 1;
  @State totalStars: number = 0;
  @State totalExp: number = 0;
  @State streakDays: number = 0;
  @State completedCourses: number = 0;
  @State totalStudyTime: number = 0; // 总学习时长(分钟)
  @State learningProgressList: LearningProgress[] = [];
  @State unlockedAchievements: number = 0;

  async aboutToAppear(): Promise<void> {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    await appStorage.init(context);
    await achievementManager.init(context);
    await this.loadData();
  }

  // 加载数据
  private async loadData(): Promise<void> {
    const userData = await appStorage.getCurrentUser();
    if (userData) {
      this.userName = userData.nickname;
      this.userLevel = userData.level;
      this.totalStars = userData.totalStars;
      this.totalExp = userData.totalExp;
      this.streakDays = userData.streakDays;
    }

    // 加载各模块学习进度
    const modules = ['拼音', '数学', '绘画'];
    for (let i = 0; i < modules.length; i++) {
      const progress = await appStorage.getLearningProgress(modules[i]);
      if (progress) {
        this.learningProgressList.push(progress);
        this.completedCourses += progress.completedLessons;
        // 估算学习时长(每节课约5分钟)
        this.totalStudyTime += progress.completedLessons * 5;
      }
    }

    // 获取解锁的成就数量
    const achievements = await achievementManager.getUserAchievements();
    this.unlockedAchievements = achievements.filter(a => a.unlocked).length;
  }

  build() {
    Scroll() {
      Column() {
        // 顶部导航栏
        Row() {
          Text('‹')
            .fontSize(28)
            .fontColor('#333333')
            .onClick(() => {
              this.getUIContext().getRouter().back();
            })

          Text('学习报告')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Text('')
            .width(28)
        }
        .width('100%')
        .padding({ left: 15, right: 15, top: 10, bottom: 10 })
        .backgroundColor(Color.White)

        // 用户信息卡片
        Column() {
          Row() {
            Text('👧')
              .fontSize(60)
            Column({ space: 5 }) {
              Text(this.userName)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
              Row({ space: 10 }) {
                Text(`Lv.${this.userLevel}`)
                  .fontSize(14)
                  .fontColor(Color.White)
                  .backgroundColor('#FF6B35')
                  .padding({ left: 10, right: 10, top: 3, bottom: 3 })
                  .borderRadius(12)
                Text(`⭐ ${this.totalStars}`)
                  .fontSize(14)
                  .fontColor('#FF6B35')
              }
            }
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 15 })
          }
        }
        .width('90%')
        .padding(20)
        .backgroundColor('#FFE5B4')
        .borderRadius(15)
        .margin({ top: 20, bottom: 20 })

        // 学习概览
        Text('📈 学习概览')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('90%')
          .margin({ bottom: 15 })

        // 统计卡片网格
        Grid() {
          GridItem() {
            this.StatCard(`${this.streakDays}`, '连续学习', '天', '🔥', '#FFE5E5')
          }
          GridItem() {
            this.StatCard(`${this.completedCourses}`, '完成课程', '节', '📚', '#E5F5FF')
          }
          GridItem() {
            this.StatCard(`${this.totalStudyTime}`, '学习时长', '分钟', '⏱️', '#E5FFE5')
          }
          GridItem() {
            this.StatCard(`${this.unlockedAchievements}`, '解锁成就', '个', '🏆', '#FFF5E5')
          }
        }
        .columnsTemplate('1fr 1fr')
        .rowsTemplate('1fr 1fr')
        .columnsGap(15)
        .rowsGap(15)
        .width('90%')
        .height(200)
        .margin({ bottom: 20 })

        // 各模块学习进度
        Text('📊 模块进度')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('90%')
          .margin({ bottom: 15 })

        Column({ space: 15 }) {
          ForEach(this.learningProgressList, (progress: LearningProgress) => {
            this.ModuleProgressCard(progress)
          })
        }
        .width('90%')
        .margin({ bottom: 20 })

        // 学习建议
        Text('💡 学习建议')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('90%')
          .margin({ bottom: 15 })

        Column({ space: 10 }) {
          this.SuggestionCard(
            '保持连续学习',
            `你已经连续学习${this.streakDays}天了！继续保持哦！`,
            '🎯'
          )
          this.SuggestionCard(
            '多样化学习',
            '尝试不同的学习模块，全面发展才是最棒的！',
            '🌈'
          )
          this.SuggestionCard(
            '劳逸结合',
            '学习30分钟后记得休息一下，保护好眼睛哦！',
            '👀'
          )
        }
        .width('90%')
        .margin({ bottom: 30 })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .scrollBar(BarState.Auto)
    .scrollBarColor('#999999')
    .scrollBarWidth(4)
    .edgeEffect(EdgeEffect.Spring)
    .friction(0.6)
  }

  @Builder
  StatCard(value: string, label: string, unit: string, icon: string, bgColor: string) {
    Column({ space: 5 }) {
      Text(icon)
        .fontSize(30)
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF6B35')
      Text(label)
        .fontSize(12)
        .fontColor('#666666')
      Text(unit)
        .fontSize(10)
        .fontColor(ColorConstants.TEXT_TERTIARY)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(bgColor)
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  ModuleProgressCard(progress: LearningProgress) {
    Column() {
      Row() {
        Text(this.getModuleIcon(progress.moduleName))
          .fontSize(24)
        Text(progress.moduleName)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ left: 10 })
        Blank()
        Text(`${progress.completedLessons}/${progress.totalLessons}`)
          .fontSize(14)
          .fontColor(ColorConstants.TEXT_TERTIARY)
      }
      .width('100%')

      Progress({
        value: progress.completedLessons,
        total: progress.totalLessons,
        type: ProgressType.Linear
      })
        .width('100%')
        .height(8)
        .color('#FF6B35')
        .backgroundColor('#E0E0E0')
        .margin({ top: 10 })

      Row() {
        Text(`已获得 ${progress.stars} 颗星星 ⭐`)
          .fontSize(12)
          .fontColor('#FF6B35')
        Blank()
        Text(`完成度 ${Math.floor(progress.completedLessons / progress.totalLessons * 100)}%`)
          .fontSize(12)
          .fontColor('#4CAF50')
      }
      .width('100%')
      .margin({ top: 8 })
    }
    .width('100%')
    .padding(15)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder
  SuggestionCard(title: string, content: string, icon: string) {
    Row() {
      Text(icon)
        .fontSize(30)
        .margin({ right: 15 })
      Column({ space: 5 }) {
        Text(title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        Text(content)
          .fontSize(12)
          .fontColor('#666666')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(15)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  private getModuleIcon(moduleName: string): string {
    const iconMap: Record<string, string> = {
      '拼音': '📝',
      '数学': '🔢',
      '绘画': '🎨',
      '英语': '🔤',
      '识字': '📚'
    };
    return iconMap[moduleName] || '📖';
  }
}
