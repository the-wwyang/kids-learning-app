import { ColorConstants } from '../common/ColorConstants';

interface DiffItem {
  row: number;
  col: number;
  found: boolean;
}

@Entry
@Component
struct SpotDiffPage {
  @State score: number = 0;
  @State level: number = 1;
  @State foundCount: number = 0;
  @State totalDiffs: number = 3;
  @State timeLeft: number = 60;
  @State gameOver: boolean = false;
  @State timerId: number = -1;

  // 表情网格 - 左边的标准图
  @State leftGrid: string[][] = [
    ['🍎', '🍊', '🍋', '🍇'],
    ['🍓', '🍑', '🥝', '🍒'],
    ['🥭', '🍍', '🥥', '🍌'],
    ['🫐', '🍈', '🍐', '🥑']
  ];

  // 表情网格 - 右边有不同的图
  @State rightGrid: string[][] = [
    ['🍎', '🍊', '🍋', '🍇'],
    ['🍓', '🍑', '🥝', '🍒'],
    ['🥭', '🍍', '🥥', '🍌'],
    ['🫐', '🍈', '🍐', '🥑']
  ];

  // 不同的位置
  @State differences: DiffItem[] = [];

  aboutToAppear() {
    this.startNewLevel();
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('‹')
          .fontSize(28)
          .fontColor('#333333')
          .onClick(() => {
            clearInterval(this.timerId);
            this.getUIContext().getRouter().back();
          })

        Text('找不同')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text(`⭐ ${this.score}`)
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
          Text('找到')
            .fontSize(12)
            .fontColor(ColorConstants.TEXT_TERTIARY)
          Text(`${this.foundCount}/${this.totalDiffs}`)
            .fontSize(20)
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

      // 提示文字
      Text('找出右图中不同的水果')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ top: 15 })

      // 游戏区域
      Row() {
        // 左图
        Column() {
          Text('原图')
            .fontSize(12)
            .fontColor(ColorConstants.TEXT_TERTIARY)
            .margin({ bottom: 8 })

          Grid() {
            ForEach(this.leftGrid, (row: string[], rowIndex: number) => {
              ForEach(row, (emoji: string, colIndex: number) => {
                GridItem() {
                  Text(emoji)
                    .fontSize(28)
                }
                .backgroundColor('#F5F5F5')
                .borderRadius(8)
              })
            })
          }
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .rowsTemplate('1fr 1fr 1fr 1fr')
          .columnsGap(4)
          .rowsGap(4)
          .width('100%')
          .height(160)
        }
        .layoutWeight(1)
        .padding(10)
        .backgroundColor(Color.White)
        .borderRadius(15)

        // 右图
        Column() {
          Text('找不同')
            .fontSize(12)
            .fontColor('#FF6B35')
            .margin({ bottom: 8 })

          Grid() {
            ForEach(this.rightGrid, (row: string[], rowIndex: number) => {
              ForEach(row, (emoji: string, colIndex: number) => {
                GridItem() {
                  Text(emoji)
                    .fontSize(28)
                }
                .backgroundColor(this.isFound(rowIndex, colIndex) ? '#E8F5E9' : '#FFF4E6')
                .borderRadius(8)
                .onClick(() => {
                  this.checkDifference(rowIndex, colIndex);
                })
              })
            })
          }
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .rowsTemplate('1fr 1fr 1fr 1fr')
          .columnsGap(4)
          .rowsGap(4)
          .width('100%')
          .height(160)
        }
        .layoutWeight(1)
        .padding(10)
        .backgroundColor(Color.White)
        .borderRadius(15)
        .margin({ left: 10 })
      }
      .width('95%')
      .margin({ top: 15 })

      // 提示按钮
      Button('💡 提示 (-10分)')
        .fontSize(14)
        .fontColor('#FF9800')
        .backgroundColor(Color.White)
        .borderRadius(20)
        .borderWidth(1)
        .borderColor('#FF9800')
        .height(40)
        .margin({ top: 20 })
        .onClick(() => {
          this.showHint();
        })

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
    this.foundCount = 0;
    this.gameOver = false;
    this.timeLeft = 60;
    this.totalDiffs = Math.min(3 + this.level - 1, 6);

    // 重置网格
    const fruits = ['🍎', '🍊', '🍋', '🍇', '🍓', '🍑', '🥝', '🍒', '🥭', '🍍', '🥥', '🍌', '🫐', '🍈', '🍐', '🥑'];
    const altFruits = ['🍏', '🍅', '🥒', '🫒', '🌽', '🥕', '🧅', '🥔', '🍆', '🌶️', '🥦', '🧄', '🫑', '🥬', '🥜', '🫘'];

    // 生成左侧网格
    let shuffled = this.shuffleArray(fruits.slice());
    this.leftGrid = [];
    for (let i = 0; i < 4; i++) {
      this.leftGrid.push(shuffled.slice(i * 4, (i + 1) * 4));
    }

    // 复制到右侧
    this.rightGrid = [];
    for (let i = 0; i < 4; i++) {
      this.rightGrid.push([...this.leftGrid[i]]);
    }

    // 随机选择不同位置
    this.differences = [];
    let positions: number[] = [];
    for (let i = 0; i < 16; i++) {
      positions.push(i);
    }
    positions = this.shuffleArray(positions);

    for (let i = 0; i < this.totalDiffs; i++) {
      const pos = positions[i];
      const row = Math.floor(pos / 4);
      const col = pos % 4;
      this.differences.push({ row, col, found: false });

      // 替换为不同的水果
      const altIndex = Math.floor(Math.random() * altFruits.length);
      this.rightGrid[row][col] = altFruits[altIndex];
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

  private shuffleArray<T>(array: T[]): T[] {
    let shuffled = array.slice();
    for (let i = shuffled.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }
    return shuffled;
  }

  private isFound(row: number, col: number): boolean {
    for (let diff of this.differences) {
      if (diff.row === row && diff.col === col && diff.found) {
        return true;
      }
    }
    return false;
  }

  private checkDifference(row: number, col: number) {
    if (this.gameOver) return;

    for (let i = 0; i < this.differences.length; i++) {
      if (this.differences[i].row === row && this.differences[i].col === col && !this.differences[i].found) {
        this.differences[i].found = true;
        this.foundCount++;
        this.score += 20;

        this.getUIContext().getPromptAction().showToast({
          message: '找到了！+20分',
          duration: 800
        });

        if (this.foundCount === this.totalDiffs) {
          this.endGame(true);
        }
        return;
      }
    }

    // 点错了
    this.score = Math.max(0, this.score - 5);
    this.getUIContext().getPromptAction().showToast({
      message: '没有不同，-5分',
      duration: 800
    });
  }

  private showHint() {
    for (let diff of this.differences) {
      if (!diff.found) {
        this.getUIContext().getPromptAction().showToast({
          message: `提示：第${diff.row + 1}行第${diff.col + 1}列`,
          duration: 2000
        });
        this.score = Math.max(0, this.score - 10);
        return;
      }
    }
  }

  private endGame(won: boolean) {
    clearInterval(this.timerId);
    this.gameOver = true;

    if (won) {
      const bonus = this.timeLeft * 2;
      this.score += bonus;
      this.level++;

      this.getUIContext().getPromptAction().showDialog({
        title: '🎉 恭喜过关！',
        message: `剩余时间奖励：+${bonus}分\n总分：${this.score}`,
        buttons: [
          { text: '下一关', color: '#FF6B35' }
        ]
      }).then(() => {
        this.startNewLevel();
      });
    } else {
      this.getUIContext().getPromptAction().showDialog({
        title: '⏰ 时间到！',
        message: `本次得分：${this.score}`,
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
