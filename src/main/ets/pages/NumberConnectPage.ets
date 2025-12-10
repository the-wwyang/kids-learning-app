import { ColorConstants } from '../common/ColorConstants';

interface NumberItem {
  value: number;
  x: number;
  y: number;
  connected: boolean;
}

interface PointPosition {
  x: number;
  y: number;
}

@Entry
@Component
struct NumberConnectPage {
  @State score: number = 0;
  @State level: number = 1;
  @State currentNumber: number = 1;
  @State maxNumber: number = 10;
  @State numbers: NumberItem[] = [];
  @State connectedCount: number = 0;
  @State timeLeft: number = 30;
  @State timerId: number = -1;
  @State gameOver: boolean = false;

  aboutToAppear() {
    this.startNewLevel();
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('←')
          .fontSize(28)
          .fontColor('#333333')
          .onClick(() => {
            clearInterval(this.timerId);
            this.getUIContext().getRouter().back();
          })

        Text('数字连线')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text(`⭐${this.score}`)
          .fontSize(16)
          .fontColor('#FF6B35')
      }
      .width('100%')
      .padding({ left: 15, right: 15, top: 10, bottom: 10 })
      .backgroundColor(Color.White)

      // 游戏信息
      Row() {
        Column() {
          Text('关卡')
            .fontSize(12)
            .fontColor(ColorConstants.TEXT_TERTIARY)
          Text(`${this.level}`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')
        }
        .layoutWeight(1)

        Column() {
          Text('下一个')
            .fontSize(12)
            .fontColor(ColorConstants.TEXT_TERTIARY)
          Text(`${this.currentNumber}`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4CAF50')
        }
        .layoutWeight(1)

        Column() {
          Text('时间')
            .fontSize(12)
            .fontColor(ColorConstants.TEXT_TERTIARY)
          Text(`${this.timeLeft}s`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.timeLeft <= 10 ? '#F44336' : '#2196F3')
        }
        .layoutWeight(1)
      }
      .width('90%')
      .padding(15)
      .backgroundColor(Color.White)
      .borderRadius(15)
      .margin({ top: 15 })

      // 提示
      Text(`按顺序点击数字 1 到 ${this.maxNumber}`)
        .fontSize(14)
        .fontColor('#666666')
        .margin({ top: 15 })

      // 游戏区域
      Stack() {
        ForEach(this.numbers, (item: NumberItem) => {
          Text(`${item.value}`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(item.connected ? Color.White : '#333333')
            .width(50)
            .height(50)
            .textAlign(TextAlign.Center)
            .backgroundColor(item.connected ? '#4CAF50' : (item.value === this.currentNumber ? '#FFF4E6' : Color.White))
            .borderRadius(25)
            .borderWidth(2)
            .borderColor(item.value === this.currentNumber ? '#FF6B35' : '#E0E0E0')
            .shadow({ radius: 5, color: '#00000010' })
            .position({ x: item.x, y: item.y })
            .onClick(() => {
              this.connectNumber(item.value);
            })
        })
      }
      .width('90%')
      .height('50%')
      .backgroundColor(Color.White)
      .borderRadius(20)
      .margin({ top: 15 })

      // 进度条
      Column() {
        Text(`进度: ${this.connectedCount}/${this.maxNumber}`)
          .fontSize(12)
          .fontColor(ColorConstants.TEXT_TERTIARY)

        Progress({ value: this.connectedCount, total: this.maxNumber, type: ProgressType.Linear })
          .width('80%')
          .height(8)
          .color('#4CAF50')
          .backgroundColor('#E0E0E0')
          .margin({ top: 8 })
      }
      .margin({ top: 15 })

      Blank()

      // 重新开始按钮
      Button(this.gameOver ? '再玩一次' : '重新开始')
        .fontSize(16)
        .fontColor(Color.White)
        .backgroundColor('#FF6B35')
        .borderRadius(25)
        .height(50)
        .width(200)
        .margin({ bottom: 30 })
        .onClick(() => {
          this.startNewLevel();
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  private startNewLevel() {
    // 重置状态
    this.currentNumber = 1;
    this.connectedCount = 0;
    this.gameOver = false;
    this.maxNumber = 10 + (this.level - 1) * 2;
    if (this.maxNumber > 20) this.maxNumber = 20;
    this.timeLeft = 30 + (this.level - 1) * 5;

    // 生成随机位置的数字
    this.numbers = [];
    const usedPositions: PointPosition[] = [];

    for (let i = 1; i <= this.maxNumber; i++) {
      let x: number;
      let y: number;
      let validPosition = false;

      // 确保数字不重叠
      while (!validPosition) {
        x = 20 + Math.random() * 220;
        y = 20 + Math.random() * 280;

        validPosition = true;
        for (let pos of usedPositions) {
          const distance = Math.sqrt(Math.pow(x - pos.x, 2) + Math.pow(y - pos.y, 2));
          if (distance < 60) {
            validPosition = false;
            break;
          }
        }
      }

      usedPositions.push({ x: x!, y: y! });
      this.numbers.push({
        value: i,
        x: x!,
        y: y!,
        connected: false
      });
    }

    // 开始计时
    clearInterval(this.timerId);
    this.timerId = setInterval(() => {
      if (this.timeLeft > 0 && !this.gameOver) {
        this.timeLeft--;
      } else if (this.timeLeft === 0) {
        this.endGame(false);
      }
    }, 1000);
  }

  private connectNumber(value: number) {
    if (this.gameOver) return;

    if (value === this.currentNumber) {
      // 正确连接
      for (let i = 0; i < this.numbers.length; i++) {
        if (this.numbers[i].value === value) {
          this.numbers[i].connected = true;
          break;
        }
      }

      this.connectedCount++;
      this.currentNumber++;
      this.score += 10;

      if (this.connectedCount === this.maxNumber) {
        this.endGame(true);
      }
    } else {
      // 错误点击
      this.score = Math.max(0, this.score - 5);
      this.getUIContext().getPromptAction().showToast({
        message: `请点击数字 ${this.currentNumber}`,
        duration: 800
      });
    }

    // 触发更新
    this.numbers = this.numbers.slice();
  }

  private endGame(won: boolean) {
    clearInterval(this.timerId);
    this.gameOver = true;

    if (won) {
      const bonus = this.timeLeft * 3;
      this.score += bonus;
      this.level++;

      this.getUIContext().getPromptAction().showDialog({
        title: '🎉 赢了！',
        message: `剩余时间奖励：${bonus}分\n总分：${this.score}`,
        buttons: [
          { text: '下一关', color: '#FF6B35' }
        ]
      }).then(() => {
        this.startNewLevel();
      });
    } else {
      this.getUIContext().getPromptAction().showDialog({
        title: '⏰ 时间到！',
        message: `已连接：${this.connectedCount}/${this.maxNumber}\n最终得分：${this.score}`,
        buttons: [
          { text: '再试一次', color: '#FF6B35' }
        ]
      }).then(() => {
        this.level = 1;
        this.score = 0;
        this.startNewLevel();
      });
    }
  }
}
