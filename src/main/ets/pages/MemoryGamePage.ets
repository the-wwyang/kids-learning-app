import { ColorConstants } from '../common/ColorConstants';
// 记忆翻牌游戏页面
import { appStorage } from '../storage/AppStorageManager';
import { achievementManager } from '../storage/AchievementManager';

// 卡片数据接口
interface Card {
  id: number;
  icon: string;
  isFlipped: boolean;
  isMatched: boolean;
}

@Entry
@Component
struct MemoryGamePage {
  @State cards: Card[] = [];
  @State flippedCards: number[] = [];
  @State moves: number = 0;
  @State matches: number = 0;
  @State score: number = 0;
  @State gameStarted: boolean = false;
  @State gameFinished: boolean = false;
  @State isChecking: boolean = false;
  @State timeElapsed: number = 0;
  private timerInterval: number = -1;

  // 卡片图案
  private cardIcons: string[] = [
    '🍎', '🍌', '🍇', '🍊', '🍓', '🍉',
    '⚽', '🏀', '⚾', '🎾', '🏐', '🏈'
  ];

  aboutToAppear() {
    this.initializeGame();
  }

  aboutToDisappear() {
    if (this.timerInterval !== -1) {
      clearInterval(this.timerInterval);
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('‹')
          .fontSize(28)
          .fontColor('#333333')
          .onClick(() => {
            this.handleBack();
          })

        Text('🃏 记忆翻牌')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('') // 占位保持居中
          .width(28)
      }
      .width('100%')
      .padding({ left: 15, right: 15, top: 10, bottom: 10 })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          // 游戏状态信息
          Row({ space: 20 }) {
            this.StatusCard('⏱️', this.formatTime(this.timeElapsed), '时间')
            this.StatusCard('👆', this.moves.toString(), '步数')
            this.StatusCard('⭐', this.score.toString(), '得分')
          }
          .width('90%')
          .justifyContent(FlexAlign.SpaceAround)
          .margin({ top: 20, bottom: 20 })

          if (!this.gameStarted) {
            // 开始游戏按钮
            Column({ space: 15 }) {
              Text('😊')
                .fontSize(60)
              Text('记忆翻牌游戏')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
              Text('翻开所有相同的卡片配对')
                .fontSize(14)
                .fontColor('#666666')
              Button('开始游戏')
                .fontSize(18)
                .fontColor(Color.White)
                .backgroundColor('#4CAF50')
                .borderRadius(25)
                .height(50)
                .width(200)
                .onClick(() => {
                  this.startGame();
                })
            }
            .width('90%')
            .padding(40)
            .backgroundColor(Color.White)
            .borderRadius(20)
            .margin({ top: 20 })
          } else {
            // 游戏区域 - 卡片网格
            Grid() {
              ForEach(this.cards, (card: Card) => {
                GridItem() {
                  this.CardItem(card)
                }
              })
            }
            .columnsTemplate('1fr 1fr 1fr 1fr')
            .rowsTemplate('1fr 1fr 1fr')
            .columnsGap(10)
            .rowsGap(10)
            .width('90%')
            .height(400)
            .margin({ top: 20 })

            // 重新开始按钮
            Button('🔄 重新开始')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor('#FF9800')
              .borderRadius(25)
              .height(50)
              .width('80%')
              .margin({ top: 20 })
              .onClick(() => {
                this.restartGame();
              })
          }

          // 底部提示
          Text('快速记忆图案,找出所有配对!')
            .fontSize(12)
            .fontColor(ColorConstants.TEXT_TERTIARY)
            .margin({ top: 30, bottom: 30 })
        }
        .width('100%')
      }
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

  // 状态卡片
  @Builder
  StatusCard(icon: string, value: string, label: string) {
    Column({ space: 5 }) {
      Text(icon)
        .fontSize(24)
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF6B35')
      Text(label)
        .fontSize(12)
        .fontColor('#666666')
    }
    .width(100)
    .padding(15)
    .backgroundColor(Color.White)
    .borderRadius(15)
    .shadow({ radius: 5, color: '#00000010' })
  }

  // 卡片组件
  @Builder
  CardItem(card: Card) {
    Stack() {
      // 背面
      Column() {
        Text('?')
          .fontSize(40)
          .fontColor('#FFFFFF')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#4A90D9')
      .borderRadius(10)
      .justifyContent(FlexAlign.Center)
      .visibility(card.isFlipped || card.isMatched ? Visibility.None : Visibility.Visible)

      // 正面
      Column() {
        Text(card.icon)
          .fontSize(40)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(card.isMatched ? '#4CAF50' : '#FFFFFF')
      .borderRadius(10)
      .justifyContent(FlexAlign.Center)
      .border({ width: 2, color: card.isMatched ? '#4CAF50' : '#E0E0E0' })
      .visibility(card.isFlipped || card.isMatched ? Visibility.Visible : Visibility.None)
    }
    .width('100%')
    .height('100%')
    .onClick(() => {
      this.onCardClick(card);
    })
    .animation({ duration: 300, curve: Curve.EaseInOut, tempo: 1.0 })
  }

  // 初始化游戏
  private initializeGame() {
    // 选择6种图案,每种2张,共12张卡片
    const selectedIcons = this.cardIcons.slice(0, 6);
    const cardPairs: string[] = [...selectedIcons, ...selectedIcons];

    // 洗牌
    this.shuffleArray(cardPairs);

    // 创建卡片数据
    this.cards = [];
    for (let i = 0; i < cardPairs.length; i++) {
      this.cards.push({
        id: i,
        icon: cardPairs[i],
        isFlipped: false,
        isMatched: false
      });
    }

    this.moves = 0;
    this.matches = 0;
    this.score = 0;
    this.timeElapsed = 0;
    this.gameStarted = false;
    this.gameFinished = false;
    this.flippedCards = [];
  }

  // 洗牌算法
  private shuffleArray<T>(array: T[]): void {
    for (let i = array.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const temp = array[i];
      array[i] = array[j];
      array[j] = temp;
    }
  }

  // 开始游戏
  private startGame() {
    this.gameStarted = true;
    this.startTimer();
  }

  // 开始计时器
  private startTimer() {
    if (this.timerInterval !== -1) {
      clearInterval(this.timerInterval);
    }

    this.timerInterval = setInterval(() => {
      this.timeElapsed++;
    }, 1000);
  }

  // 停止计时器
  private stopTimer() {
    if (this.timerInterval !== -1) {
      clearInterval(this.timerInterval);
      this.timerInterval = -1;
    }
  }

  // 格式化时间
  private formatTime(seconds: number): string {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }

  // 卡片点击处理
  private onCardClick(card: Card) {
    // 游戏未开始或已结束
    if (!this.gameStarted || this.gameFinished) {
      return;
    }

    // 正在检查中
    if (this.isChecking) {
      return;
    }

    // 卡片已翻开或已配对
    if (card.isFlipped || card.isMatched) {
      return;
    }

    // 已经翻开了2张卡片
    if (this.flippedCards.length >= 2) {
      return;
    }

    // 翻开卡片
    card.isFlipped = true;
    this.flippedCards.push(card.id);

    // 如果翻开了2张卡片,检查是否匹配
    if (this.flippedCards.length === 2) {
      this.moves++;
      setTimeout(() => {
        this.checkMatch();
      }, 500);
    }
  }

  // 检查匹配
  private checkMatch() {
    this.isChecking = true;

    const card1 = this.cards[this.flippedCards[0]];
    const card2 = this.cards[this.flippedCards[1]];

    if (card1.icon === card2.icon) {
      // 匹配成功
      card1.isMatched = true;
      card2.isMatched = true;
      this.matches++;

      // 计算得分(基础分10分,时间奖励和步数奖励)
      const baseScore = 10;
      const timeBonus = Math.max(0, 60 - this.timeElapsed); // 60秒内完成有时间奖励
      const movesBonus = Math.max(0, 20 - this.moves); // 步数少有奖励
      this.score += baseScore + Math.floor(timeBonus / 10) + movesBonus;

      // 检查是否游戏结束
      if (this.matches === 6) {
        this.gameFinished = true;
        this.stopTimer();
        setTimeout(() => {
          this.showGameResult();
        }, 500);
      }
    } else {
      // 匹配失败,翻回去
      setTimeout(() => {
        card1.isFlipped = false;
        card2.isFlipped = false;
      }, 1000);
    }

    this.flippedCards = [];
    this.isChecking = false;
  }

  // 显示游戏结果
  private async showGameResult() {
    // 计算星星奖励
    let stars = 1;
    if (this.timeElapsed < 60 && this.moves < 20) {
      stars = 3; // 表现优秀
    } else if (this.timeElapsed < 90 && this.moves < 25) {
      stars = 2; // 表现良好
    }

    // 保存成就和进度
    await this.saveGameProgress(stars);

    // 显示结果对话框
    this.getUIContext().getPromptAction().showDialog({
      title: '🎉 恭喜过关!',
      message: `用时: ${this.formatTime(this.timeElapsed)}\n步数: ${this.moves}\n得分: ${this.score}\n获得 ${stars} 颗星星 ⭐`,
      buttons: [
        { text: '再玩一次', color: '#4CAF50' },
        { text: '返回', color: '#999999' }
      ]
    }).then((result) => {
      if (result.index === 0) {
        this.restartGame();
      } else {
        this.getUIContext().getRouter().back();
      }
    });
  }

  // 保存游戏进度
  private async saveGameProgress(stars: number) {
    // 增加星星
    await appStorage.addStars(stars);

    // 更新成就
    await achievementManager.updateAchievementProgress('game_first_win', 1);
    await achievementManager.updateAchievementProgress('memory_master', this.score);

    // 检查其他成就
    await achievementManager.checkAndUpdateAchievements();
  }

  // 重新开始游戏
  private restartGame() {
    this.stopTimer();
    this.initializeGame();
    this.startGame();
  }

  // 返回处理
  private handleBack() {
    if (this.gameStarted && !this.gameFinished) {
      this.getUIContext().getPromptAction().showDialog({
        title: '确认返回',
        message: '游戏正在进行中,确定要返回吗?',
        buttons: [
          { text: '取消', color: '#999999' },
          { text: '返回', color: '#FF6B35' }
        ]
      }).then((result) => {
        if (result.index === 1) {
          this.stopTimer();
          this.getUIContext().getRouter().back();
        }
      });
    } else {
      this.getUIContext().getRouter().back();
    }
  }
}
