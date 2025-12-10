import display from '@ohos.display';
import { ColorConstants } from '../common/ColorConstants';

@Entry
@Component
struct MainPage {
  @State currentTab: number = 0;
  @State userName: string = '小朋友';
  @State totalStars: number = 156;
  @State streakDays: number = 7;
  @State screenWidth: number = 360;  // 默认屏幕宽度
  @State isWideScreen: boolean = false;  // 是否为宽屏（折叠屏展开或平板）

  private controller: TabsController = new TabsController();

  aboutToAppear() {
    // 获取屏幕宽度
    this.updateScreenWidth();
  }

  /**
   * 更新屏幕宽度和布局模式
   */
  private updateScreenWidth() {
    const displayInfo = display.getDefaultDisplaySync();
    if (displayInfo) {
      this.screenWidth = px2vp(displayInfo.width);
      // 宽度大于600vp视为宽屏（折叠屏展开或平板）
      this.isWideScreen = this.screenWidth > 600;
    }
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.controller }) {
        // 首页 - 学习模块
        TabContent() {
          this.HomePage()
        }.tabBar(this.TabBuilder('首页', 0, '🏠'))

        // 游戏
        TabContent() {
          this.GamePage()
        }.tabBar(this.TabBuilder('游戏', 1, '🎮'))

        // 成就
        TabContent() {
          this.AchievementPage()
        }.tabBar(this.TabBuilder('成就', 2, '🏆'))

        // 我的
        TabContent() {
          this.ProfilePage()
        }.tabBar(this.TabBuilder('我的', 3, '👤'))
      }
      .vertical(false)
      .barWidth('100%')
      .barHeight(70)
      .animationDuration(300)
      .barMode(BarMode.Fixed)  // 固定模式
      .scrollable(true)  // 可滑动
      .onChange((index: number) => {
        this.currentTab = index;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 自定义标签栏
  @Builder
  TabBuilder(title: string, index: number, icon: string) {
    Column() {
      Text(icon)
        .fontSize(24)
        .margin({ bottom: 4 })
      Text(title)
        .fontSize(12)
        .fontColor(this.currentTab === index ? '#FF6B35' : '#999999')
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  // 首页 - 学习模块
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
            .fontColor(ColorConstants.TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Column() {
          Text('🌟')
            .fontSize(30)
          Text(`${this.totalStars}`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')
        }
        .onClick(() => {
          this.getUIContext().getPromptAction().showToast({
            message: `你已获得 ${this.totalStars} 颗星星，继续加油！`,
            duration: 2000
          });
        })
      }
      .width('90%')
      .padding(20)
      .backgroundColor('#FFE5B4')
      .borderRadius(15)
      .margin({ top: 20, bottom: 10 })

      // 今日任务提示
      Row() {
        Text('🔥')
          .fontSize(20)
        Text(`连续学习 ${this.streakDays} 天`)
          .fontSize(14)
          .fontColor('#FF6B35')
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
        this.getUIContext().getPromptAction().showToast({
          message: '今日任务：完成1节拼音课程，获得10颗星星！',
          duration: 2000
        });
      })

      // 学习模块标题
      Text('学习模块')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('90%')
        .margin({ bottom: 10 })

      // 学习模块网格
      Grid() {
        GridItem() {
          this.LearningCard('拼音', '📝', '#FFB3BA', 12, 20)
        }
        GridItem() {
          this.LearningCard('数学', '🔢', '#BAFFC9', 8, 30)
        }
        GridItem() {
          this.LearningCard('英语', '🔤', '#BAE1FF', 15, 25)
        }
        GridItem() {
          this.LearningCard('识字', '📚', '#FFFFBA', 20, 50)
        }
        GridItem() {
          this.LearningCard('古诗', '📖', '#FFD9BA', 5, 15)
        }
        GridItem() {
          this.LearningCard('绘画', '🎨', '#E0BBE4', 3, 10)
        }
      }
      .columnsTemplate(this.isWideScreen ? '1fr 1fr 1fr' : '1fr 1fr')  // 宽屏3列，普通2列
      .rowsTemplate(this.isWideScreen ? '1fr 1fr' : '1fr 1fr 1fr')  // 相应调整行数
      .columnsGap(15)
      .rowsGap(15)
      .width('90%')
      .height(this.isWideScreen ? 400 : 'auto')  // 宽屏固定高度
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 学习卡片组件
  @Builder
  LearningCard(title: string, icon: string, color: string, progress: number, total: number) {
    Column() {
      Text(icon)
        .fontSize(this.isWideScreen ? 36 : 40)  // 宽屏稍小
        .margin({ bottom: 8 })
        .constraintSize({ maxWidth: '100%' })  // 限制最大宽度
      Text(title)
        .fontSize(this.isWideScreen ? 14 : 16)  // 宽屏稍小
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .maxLines(1)  // 限制一行
        .textOverflow({ overflow: TextOverflow.Ellipsis })  // 超出显示省略号

      // 进度条
      Column() {
        Progress({ value: progress, total: total, type: ProgressType.Linear })
          .width('80%')
          .height(6)
          .color('#FF6B35')
          .backgroundColor('#E0E0E0')
        Text(`${progress}/${total}`)
          .fontSize(10)
          .fontColor(ColorConstants.TEXT_TERTIARY)
          .margin({ top: 4 })
      }
      .margin({ top: 8 })
    }
    .width('100%')
    .height('100%')
    .padding(10)  // 添加内边距防止溢出
    .backgroundColor(color)
    .borderRadius(20)
    .justifyContent(FlexAlign.Center)
    .shadow({ radius: 10, color: '#00000010' })
    .onClick(() => {
      if (title === '拼音') {
        this.getUIContext().getRouter().pushUrl({ url: 'pages/PinyinPage' });
      } else if (title === '数学') {
        this.getUIContext().getRouter().pushUrl({ url: 'pages/MathPage' });
      } else if (title === '英语') {
        this.getUIContext().getRouter().pushUrl({ url: 'pages/EnglishPage' });
      } else if (title === '识字') {
        this.getUIContext().getRouter().pushUrl({ url: 'pages/LiteracyPage' });
      } else if (title === '古诗') {
        this.getUIContext().getRouter().pushUrl({ url: 'pages/PoetryPage' });
      } else if (title === '绘画') {
        this.getUIContext().getRouter().pushUrl({ url: 'pages/DrawingPage' });
      } else {
        this.getUIContext().getPromptAction().showToast({
          message: `${title}功能开发中...`,
          duration: 1500
        });
      }
      this.totalStars += 2;
    })
  }

  // 游戏页面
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
          this.GameCard('找不同', '🔍', '锻炼观察力', '#FFB3BA', 850)
          this.GameCard('拼图游戏', '🧩', '培养耐心和逻辑', '#BAFFC9', 1200)
          this.GameCard('数字连线', '🎯', '学习数字顺序', '#BAE1FF', 960)
          this.GameCard('记忆翻牌', '🃏', '提升记忆力', '#FFFFBA', 720)
          this.GameCard('颜色配对', '🎨', '认识颜色', '#FFD9BA', 1100)
        }
        .width('90%')
        .padding({ bottom: 20 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
      .scrollBarColor('#999999')
      .scrollBarWidth(4)
      .edgeEffect(EdgeEffect.Spring)
      .friction(0.6)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 游戏卡片
  @Builder
  GameCard(title: string, icon: string, description: string, color: string, highScore: number) {
    Row() {
      Text(icon)
        .fontSize(this.isWideScreen ? 36 : 40)  // 宽屏稍小
        .margin({ right: 15 })
        .constraintSize({ maxWidth: 50, maxHeight: 50 })  // 限制最大尺寸

      Column({ space: 5 }) {
        Text(title)
          .fontSize(this.isWideScreen ? 18 : 20)  // 宽屏稍小
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(description)
          .fontSize(14)
          .fontColor(ColorConstants.TEXT_SECONDARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row() {
          Text('🏆')
            .fontSize(12)
          Text(`最高分: ${highScore}`)
            .fontSize(12)
            .fontColor('#FF6B35')
            .margin({ left: 4 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)  // 自动占据剩余空间

      Blank()

      Button('开始')
        .fontSize(14)
        .fontColor(Color.White)
        .backgroundColor('#FF6B35')
        .borderRadius(20)
        .height(36)
        .padding({ left: 16, right: 16 })  // 添加左右内边距
        .constraintSize({ minWidth: 60 })  // 最小宽度
        .onClick(() => {
          if (title === '记忆翻牌') {
            this.getUIContext().getRouter().pushUrl({ url: 'pages/MemoryGamePage' });
          } else if (title === '找不同') {
            this.getUIContext().getRouter().pushUrl({ url: 'pages/SpotDiffPage' });
          } else if (title === '数字连线') {
            this.getUIContext().getRouter().pushUrl({ url: 'pages/NumberConnectPage' });
          } else {
            this.getUIContext().getPromptAction().showToast({
              message: `${title}游戏开发中...`,
              duration: 1500
            });
          }
          this.totalStars += 5;
        })
    }
    .width('100%')
    .padding(20)
    .backgroundColor(color)
    .borderRadius(15)
    .shadow({ radius: 8, color: '#00000010' })
  }

  // 成就页面
  @Builder
  AchievementPage() {
    Column() {
      Text('🏆 我的成就')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 30, bottom: 20 })
        .fontColor('#333333')

      Column() {
        Row() {
          this.StatCard('7', '连续学习天数', '🔥')
          this.StatCard('24', '完成课程数', '📚')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround)
        .margin({ bottom: 15 })

        Row() {
          this.StatCard(`${this.totalStars}`, '获得星星数', '⭐')
          this.StatCard('5', '解锁徽章数', '🏅')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround)
      }
      .width('90%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(15)
      .margin({ bottom: 20 })

      Row() {
        Text('徽章墙')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        Blank()
        Text('5/8')
          .fontSize(14)
          .fontColor(ColorConstants.TEXT_TERTIARY)
      }
      .width('90%')
      .margin({ bottom: 15 })

      Grid() {
        GridItem() {
          this.BadgeItem('🏅', '数学达人', true, '完成所有数学课程')
        }
        GridItem() {
          this.BadgeItem('📖', '阅读之星', true, '阅读100篇文章')
        }
        GridItem() {
          this.BadgeItem('🎨', '小画家', true, '完成10幅绘画作品')
        }
        GridItem() {
          this.BadgeItem('🌟', '全勤宝宝', true, '连续学习30天')
        }
        GridItem() {
          this.BadgeItem('🚀', '进步神速', true, '一周内提升3个等级')
        }
        GridItem() {
          this.BadgeItem('🎯', '神射手', false, '游戏得分超过2000')
        }
        GridItem() {
          this.BadgeItem('💎', '收藏家', false, '解锁所有徽章')
        }
        GridItem() {
          this.BadgeItem('👍', '小天才', false, '完成所有课程')
        }
      }
      .columnsTemplate(this.isWideScreen ? '1fr 1fr 1fr 1fr 1fr 1fr' : '1fr 1fr 1fr 1fr')  // 宽屏6列，普通4列
      .rowsTemplate(this.isWideScreen ? '1fr 1fr' : '1fr 1fr')
      .columnsGap(10)
      .rowsGap(10)
      .width('90%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 统计卡片
  @Builder
  StatCard(value: string, label: string, icon: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(this.isWideScreen ? 24 : 30)  // 宽屏稍小
        .constraintSize({ maxWidth: '100%', maxHeight: 40 })  // 限制最大尺寸
      Text(value)
        .fontSize(this.isWideScreen ? 24 : 28)  // 宽屏稍小
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF6B35')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(label)
        .fontSize(11)
        .fontColor(ColorConstants.TEXT_SECONDARY)
        .textAlign(TextAlign.Center)
        .maxLines(2)  // 最多两行
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
    }
    .width(this.isWideScreen ? 160 : 140)  // 宽屏稍宽
    .padding(15)
    .backgroundColor('#FFF4E6')
    .borderRadius(12)
    .onClick(() => {
      this.getUIContext().getPromptAction().showToast({
        message: `${label}: ${value}`,
        duration: 1500
      });
    })
  }

  // 徽章项
  @Builder
  BadgeItem(icon: string, name: string, unlocked: boolean, description: string) {
    Column({ space: 5 }) {
      Text(unlocked ? icon : '🔒')
        .fontSize(this.isWideScreen ? 24 : 30)  // 宽屏稍小
        .constraintSize({ maxWidth: '100%', maxHeight: 40 })  // 限制最大尺寸
      Text(name)
        .fontSize(10)
        .fontColor(unlocked ? ColorConstants.TEXT_SECONDARY : ColorConstants.TEXT_PLACEHOLDER)
        .textAlign(TextAlign.Center)
        .maxLines(1)  // 限制一行
        .textOverflow({ overflow: TextOverflow.Ellipsis })  // 超出显示省略号
        .width('100%')  // 占满宽度
    }
    .width('100%')
    .height('100%')
    .padding(this.isWideScreen ? 6 : 8)  // 宽屏减小内边距
    .backgroundColor(unlocked ? '#FFF9E6' : '#E8E8E8')
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      if (unlocked) {
        this.getUIContext().getPromptAction().showToast({
          message: `${name}：${description}`,
          duration: 2000
        });
      } else {
        this.getUIContext().getPromptAction().showToast({
          message: `未解锁 - ${description}`,
          duration: 2000
        });
      }
    })
  }

  // 个人中心页面
  @Builder
  ProfilePage() {
    Scroll() {
      Column() {
        Column({ space: 10 }) {
          Stack() {
            Text('👧')
              .fontSize(80)
            Text('✏️')
              .fontSize(20)
              .position({ x: 56, y: 56 })
          }
          .margin({ top: 30 })
          .onClick(() => {
            this.getUIContext().getPromptAction().showToast({
              message: '点击更换头像',
              duration: 1500
            });
          })

          Text(this.userName)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
          Text('一起快乐学习吧！')
            .fontSize(14)
            .fontColor(ColorConstants.TEXT_SECONDARY)

          Row({ space: 15 }) {
            Text('Lv.5')
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor('#FF6B35')
              .padding({ left: 12, right: 12, top: 5, bottom: 5 })
              .borderRadius(15)

            Row() {
              Text('⭐')
                .fontSize(14)
              Text(`${this.totalStars}`)
                .fontSize(14)
                .fontColor('#FF6B35')
                .margin({ left: 4 })
            }
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
            .backgroundColor('#FFF4E6')
            .borderRadius(15)
          }
          .margin({ top: 10 })

          Column() {
            Row() {
              Text('经验值')
                .fontSize(12)
                .fontColor(ColorConstants.TEXT_SECONDARY)
              Blank()
              Text('280/500')
                .fontSize(12)
                .fontColor('#FF6B35')
            }
            .width('80%')

            Progress({ value: 280, total: 500, type: ProgressType.Linear })
              .width('80%')
              .height(8)
              .color('#FF6B35')
              .backgroundColor('#E0E0E0')
              .margin({ top: 5 })
          }
          .margin({ top: 15 })
        }
        .width('100%')
        .padding({ bottom: 25 })
        .backgroundColor(Color.White)
        .margin({ bottom: 20 })

        Column() {
          this.SettingItem('学习报告', '📊', '查看学习进度和分析')
          Divider().margin({ left: 50 })
          this.SettingItem('家长中心', '👨‍👩‍👧', '家长监控和设置')
          Divider().margin({ left: 50 })
          this.SettingItem('主题皮肤', '🎨', '切换应用皮肤')
          Divider().margin({ left: 50 })
          this.SettingItem('帮助反馈', '💬', '常见问题和意见反馈')
          Divider().margin({ left: 50 })
          this.SettingItem('退出登录', '🚪', '返回登录页面')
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
      .scrollBar(BarState.Auto)
      .scrollBarColor('#999999')
      .scrollBarWidth(4)
      .edgeEffect(EdgeEffect.Spring)
      .friction(0.6)
  }

  // 设置项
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
      if (title === '退出登录') {
        this.getUIContext().getPromptAction().showDialog({
          title: '提示',
          message: '确定要退出登录吗？',
          buttons: [
            { text: '取消', color: '#999999' },
            { text: '确定', color: '#FF6B35' }
          ]
        }).then((result) => {
          if (result.index === 1) {
            this.getUIContext().getRouter().back();
          }
        });
      } else if (title === '学习报告') {
        this.getUIContext().getRouter().pushUrl({ url: 'pages/LearningReportPage' });
      } else if (title === '家长中心') {
        this.getUIContext().getRouter().pushUrl({ url: 'pages/ParentCenterPage' });
      } else {
        this.getUIContext().getPromptAction().showToast({
          message: `${title}功能开发中...`,
          duration: 1500
        });
      }
    })
  }
}
