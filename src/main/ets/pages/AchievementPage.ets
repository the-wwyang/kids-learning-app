import { ColorConstants } from '../common/ColorConstants';
/**
 * 成就展示页面
 * 显示用户的成就进度、已解锁/未解锁成就列表
 */
import router from '@ohos.router';
import { Achievement, AchievementService, AchievementSummary } from '../services/AchievementService';
import { AchievementStorageService } from '../storage/AchievementStorageService';

@Entry
@Component
struct AchievementPage {
  @State achievements: Achievement[] = [];
  @State summary: AchievementSummary | null = null;
  @State filterType: 'all' | 'unlocked' | 'locked' = 'all';
  @State isLoading: boolean = true;

  async aboutToAppear(): Promise<void> {
    await this.loadAchievements();
  }

  /**
   * 加载成就数据
   */
  private async loadAchievements(): Promise<void> {
    try {
      this.isLoading = true;
      this.achievements = await AchievementStorageService.loadAchievements();
      this.summary = AchievementService.getAchievementSummary(this.achievements);
      this.isLoading = false;
    } catch (error) {
      console.error('[AchievementPage] Failed to load achievements:', error);
      this.isLoading = false;
    }
  }

  /**
   * 获取筛选后的成就列表
   */
  private getFilteredAchievements(): Achievement[] {
    if (this.filterType === 'all') {
      return this.achievements;
    } else if (this.filterType === 'unlocked') {
      return this.achievements.filter(a => a.isUnlocked);
    } else {
      return this.achievements.filter(a => !a.isUnlocked);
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

      if (this.isLoading) {
        // 加载中
        this.buildLoadingView()
      } else {
        // 内容区域
        Scroll() {
          Column() {
            // 成就概览卡片
            this.buildSummaryCard()

            // 筛选按钮组
            this.buildFilterButtons()

            // 成就列表
            this.buildAchievementList()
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
      Text('我的成就')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      // 占位（保持标题居中）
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
   * 构建成就概览卡片
   */
  @Builder
  buildSummaryCard() {
    if (this.summary) {
      Column() {
        // 标题
        Text('成就统计')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ bottom: 16 })

        // 统计数据
        Row() {
          // 总成就数
          Column() {
            Text(`${this.summary.total}`)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B4EFF')

            Text('总成就')
              .fontSize(12)
              .fontColor('#666666')
              .margin({ top: 4 })
          }
          .layoutWeight(1)

          // 已解锁
          Column() {
            Text(`${this.summary.unlocked}`)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4CAF50')

            Text('已解锁')
              .fontSize(12)
              .fontColor('#666666')
              .margin({ top: 4 })
          }
          .layoutWeight(1)

          // 完成度
          Column() {
            Text(`${this.summary.progress}%`)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF9800')

            Text('完成度')
              .fontSize(12)
              .fontColor('#666666')
              .margin({ top: 4 })
          }
          .layoutWeight(1)

          // 获得星星
          Column() {
            Text(`${this.summary.totalStarsEarned}`)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFC107')

            Text('总星星')
              .fontSize(12)
              .fontColor('#666666')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
        }
        .width('100%')

        // 进度条
        Column() {
          Row() {
            Text(`完成进度: ${this.summary.unlocked}/${this.summary.total}`)
              .fontSize(12)
              .fontColor('#666666')
          }
          .width('100%')
          .margin({ top: 16, bottom: 8 })

          Progress({ value: this.summary.unlocked, total: this.summary.total, type: ProgressType.Linear })
            .width('100%')
            .color('#FF6B4EFF')
            .height(8)
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ top: 16 })
    }
  }

  /**
   * 构建筛选按钮组
   */
  @Builder
  buildFilterButtons() {
    Row() {
      Button('全部')
        .fontSize(14)
        .fontColor(this.filterType === 'all' ? '#FFFFFF' : '#666666')
        .backgroundColor(this.filterType === 'all' ? '#FF6B4EFF' : '#F0F0F0')
        .borderRadius(20)
        .padding({ left: 20, right: 20, top: 8, bottom: 8 })
        .onClick(() => {
          this.filterType = 'all';
        })

      Button('已解锁')
        .fontSize(14)
        .fontColor(this.filterType === 'unlocked' ? '#FFFFFF' : '#666666')
        .backgroundColor(this.filterType === 'unlocked' ? '#4CAF50' : '#F0F0F0')
        .borderRadius(20)
        .padding({ left: 20, right: 20, top: 8, bottom: 8 })
        .margin({ left: 12 })
        .onClick(() => {
          this.filterType = 'unlocked';
        })

      Button('未解锁')
        .fontSize(14)
        .fontColor(this.filterType === 'locked' ? '#FFFFFF' : '#666666')
        .backgroundColor(this.filterType === 'locked' ? '#9E9E9E' : '#F0F0F0')
        .borderRadius(20)
        .padding({ left: 20, right: 20, top: 8, bottom: 8 })
        .margin({ left: 12 })
        .onClick(() => {
          this.filterType = 'locked';
        })
    }
    .width('100%')
    .margin({ top: 16 })
  }

  /**
   * 构建成就列表
   */
  @Builder
  buildAchievementList() {
    Column() {
      ForEach(this.getFilteredAchievements(), (achievement: Achievement) => {
        this.buildAchievementItem(achievement);
      }, (achievement: Achievement) => achievement.id)
    }
    .width('100%')
    .margin({ top: 16 })
  }

  /**
   * 构建单个成就项
   */
  @Builder
  buildAchievementItem(achievement: Achievement) {
    Column() {
      Row() {
        // 成就图标
        Text(achievement.icon)
          .fontSize(40)
          .margin({ right: 16 })

        // 成就信息
        Column() {
          // 成就名称
          Text(achievement.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(achievement.isUnlocked ? '#333333' : '#999999')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // 成就描述
          Text(achievement.description)
            .fontSize(12)
            .fontColor('#666666')
            .margin({ top: 4 })
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // 进度信息
          if (!achievement.isUnlocked) {
            Row() {
              Text(`进度: ${achievement.currentProgress}/${achievement.targetValue}`)
                .fontSize(11)
                .fontColor(ColorConstants.TEXT_TERTIARY)
                .margin({ top: 4 })

              Progress({
                value: achievement.currentProgress,
                total: achievement.targetValue,
                type: ProgressType.Linear
              })
                .width(80)
                .height(4)
                .color('#FF6B4EFF')
                .margin({ left: 8 })
            }
            .margin({ top: 6 })
          }

          // 解锁时间
          if (achievement.isUnlocked && achievement.unlockedAt) {
            Text(`解锁于: ${this.formatDate(achievement.unlockedAt)}`)
              .fontSize(11)
              .fontColor('#4CAF50')
              .margin({ top: 4 })
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        // 奖励星星
        Column() {
          Text('⭐')
            .fontSize(20)

          Text(`${achievement.rewardStars}`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFC107')
            .margin({ top: 2 })
        }
        .margin({ left: 12 })
      }
      .width('100%')
      .padding(16)

      // 等级标识
      Row() {
        Text(`Lv.${achievement.level}`)
          .fontSize(10)
          .fontColor('#FFFFFF')
          .backgroundColor(this.getLevelColor(achievement.level))
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(4)
      }
      .width('100%')
      .justifyContent(FlexAlign.End)
      .padding({ right: 16, bottom: 12 })
    }
    .width('100%')
    .backgroundColor(achievement.isUnlocked ? '#FFFFFF' : '#F9F9F9')
    .borderRadius(12)
    .margin({ bottom: 12 })
    .opacity(achievement.isUnlocked ? 1.0 : 0.6)
  }

  /**
   * 格式化日期
   */
  private formatDate(isoString: string): string {
    const date = new Date(isoString);
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  /**
   * 获取等级颜色
   */
  private getLevelColor(level: number): string {
    if (level === 1) return '#9E9E9E'; // 灰色
    if (level === 2) return '#4CAF50'; // 绿色
    if (level === 3) return '#2196F3'; // 蓝色
    if (level === 4) return '#9C27B0'; // 紫色
    if (level === 5) return '#FF9800'; // 橙色
    return '#9E9E9E';
  }
}
