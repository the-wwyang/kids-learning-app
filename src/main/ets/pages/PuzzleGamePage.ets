import { ColorConstants } from '../common/ColorConstants';
// 拼图游戏页面
import { appStorage } from '../storage/AppStorageManager';
import { achievementManager } from '../storage/AchievementManager';

// 拼图块数据
interface PuzzlePiece {
  id: number;           // 原始位置ID(0-15)
  currentPos: number;   // 当前位置
  isCorrect: boolean;   // 是否在正确位置
}

@Entry
@Component
struct PuzzleGamePage {
  @State difficulty: string = 'easy'; // easy(4块), medium(9块), hard(16块)
  @State puzzlePieces: PuzzlePiece[] = [];
  @State gridSize: number = 2; // 2x2, 3x3, 4x4
  @State selectedPiece: number = -1;
  @State moves: number = 0;
  @State timeElapsed: number = 0;
  @State isPlaying: boolean = false;
  @State isCompleted: boolean = false;
  @State score: number = 0;
  @State showPreview: boolean = false;

  private timer: number = -1;

  // 预定义的拼图图案(使用emoji组合)
  private puzzleImages: string[][] = [
    ['🌸', '🌺', '🌻', '🌹'],
    ['🍎', '🍊', '🍋', '🍉'],
    ['🐶', '🐱', '🐭', '🐹'],
    ['⭐', '🌟', '✨', '💫']
  ];

  aboutToAppear(): void {
    this.initPuzzle();
  }

  aboutToDisappear(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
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
            this.getUIContext().getRouter().back();
          })

        Text('拼图游戏')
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

      // 难度选择
      Row() {
        Button('简单(2×2)')
          .fontSize(12)
          .fontColor(this.difficulty === 'easy' ? Color.White : '#4CAF50')
          .backgroundColor(this.difficulty === 'easy' ? '#4CAF50' : Color.White)
          .borderRadius(15)
          .borderWidth(1)
          .borderColor('#4CAF50')
          .height(30)
          .onClick(() => {
            this.changeDifficulty('easy', 2);
          })

        Button('中等(3×3)')
          .fontSize(12)
          .fontColor(this.difficulty === 'medium' ? Color.White : '#FF9800')
          .backgroundColor(this.difficulty === 'medium' ? '#FF9800' : Color.White)
          .borderRadius(15)
          .borderWidth(1)
          .borderColor('#FF9800')
          .height(30)
          .margin({ left: 10 })
          .onClick(() => {
            this.changeDifficulty('medium', 3);
          })

        Button('困难(4×4)')
          .fontSize(12)
          .fontColor(this.difficulty === 'hard' ? Color.White : '#F44336')
          .backgroundColor(this.difficulty === 'hard' ? '#F44336' : Color.White)
          .borderRadius(15)
          .borderWidth(1)
          .borderColor('#F44336')
          .height(30)
          .margin({ left: 10 })
          .onClick(() => {
            this.changeDifficulty('hard', 4);
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding(15)

      // 游戏信息
      Row() {
        Column() {
          Text(`${Math.floor(this.timeElapsed / 60)}:${(this.timeElapsed % 60).toString().padStart(2, '0')}`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')
          Text('时间')
            .fontSize(12)
            .fontColor('#666666')
        }
        .width(100)

        Column() {
          Text(`${this.moves}`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4CAF50')
          Text('步数')
            .fontSize(12)
            .fontColor('#666666')
        }
        .width(100)

        Button(this.isPlaying ? '暂停' : '开始')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .borderRadius(20)
          .height(40)
          .width(80)
          .onClick(() => {
            this.togglePlay();
          })
      }
      .width('90%')
      .justifyContent(FlexAlign.SpaceAround)
      .padding(15)
      .backgroundColor(Color.White)
      .borderRadius(10)
      .margin({ bottom: 15 })

      // 拼图区域
      Column() {
        if (this.isCompleted) {
          // 完成提示
          Column() {
            Text('🎉')
              .fontSize(80)
            Text('恭喜完成!')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4CAF50')
              .margin({ top: 10 })
            Text(`用时: ${Math.floor(this.timeElapsed / 60)}分${this.timeElapsed % 60}秒`)
              .fontSize(16)
              .fontColor('#666666')
              .margin({ top: 5 })
            Text(`步数: ${this.moves}`)
              .fontSize(16)
              .fontColor('#666666')
          }
          .width('100%')
          .height(300)
          .justifyContent(FlexAlign.Center)
        } else {
          // 拼图网格
          Grid() {
            ForEach(this.puzzlePieces, (piece: PuzzlePiece, index: number) => {
              GridItem() {
                this.PuzzlePieceCard(piece, index)
              }
            })
          }
          .columnsTemplate(this.getGridTemplate())
          .rowsTemplate(this.getGridTemplate())
          .columnsGap(5)
          .rowsGap(5)
          .width(300)
          .height(300)
        }
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)

      // 底部按钮
      Row() {
        Button('查看原图')
          .fontSize(14)
          .fontColor('#4CAF50')
          .backgroundColor(Color.White)
          .borderRadius(25)
          .borderWidth(1)
          .borderColor('#4CAF50')
          .height(45)
          .layoutWeight(1)
          .onClick(() => {
            this.showOriginalImage();
          })

        Button('重新开始')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .borderRadius(25)
          .height(45)
          .layoutWeight(1)
          .margin({ left: 15 })
          .onClick(() => {
            this.resetGame();
          })
      }
      .width('90%')
      .padding({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  PuzzlePieceCard(piece: PuzzlePiece, index: number) {
    Stack() {
      Text(this.getPieceEmoji(piece.id))
        .fontSize(this.getPieceSize())
        .width('100%')
        .height('100%')
        .textAlign(TextAlign.Center)
        .backgroundColor(this.selectedPiece === index ? '#FFE5B4' : Color.White)
        .borderRadius(8)
        .border({
          width: this.selectedPiece === index ? 3 : 1,
          color: this.selectedPiece === index ? '#FF6B35' : '#E0E0E0'
        })
        .onClick(() => {
          this.onPieceClick(index);
        })

      // 显示位置编号(调试用,可选)
      if (!this.isPlaying) {
        Text(`${piece.id + 1}`)
          .fontSize(10)
          .fontColor(ColorConstants.TEXT_TERTIARY)
          .position({ x: 2, y: 2 })
      }
    }
    .width('100%')
    .height('100%')
  }

  // 获取网格模板
  private getGridTemplate(): string {
    let template = '';
    for (let i = 0; i < this.gridSize; i++) {
      template += '1fr ';
    }
    return template.trim();
  }

  // 获取拼图块大小
  private getPieceSize(): number {
    if (this.gridSize === 2) return 50;
    if (this.gridSize === 3) return 35;
    return 25;
  }

  // 获取拼图块的emoji
  private getPieceEmoji(pieceId: number): string {
    const row = Math.floor(pieceId / this.gridSize);
    const col = pieceId % this.gridSize;

    // 使用预定义图案
    const imageIndex = Math.floor(pieceId / 4) % this.puzzleImages.length;
    const emojiIndex = pieceId % 4;
    return this.puzzleImages[imageIndex][emojiIndex];
  }

  // 初始化拼图
  private initPuzzle(): void {
    const totalPieces = this.gridSize * this.gridSize;
    this.puzzlePieces = [];

    // 创建拼图块
    for (let i = 0; i < totalPieces; i++) {
      const piece: PuzzlePiece = {
        id: i,
        currentPos: i,
        isCorrect: true
      };
      this.puzzlePieces.push(piece);
    }

    // 打乱拼图
    this.shufflePuzzle();
  }

  // 打乱拼图
  private shufflePuzzle(): void {
    const totalPieces = this.puzzlePieces.length;

    // Fisher-Yates 洗牌算法
    for (let i = totalPieces - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));

      // 交换位置
      const tempPos = this.puzzlePieces[i].currentPos;
      this.puzzlePieces[i].currentPos = this.puzzlePieces[j].currentPos;
      this.puzzlePieces[j].currentPos = tempPos;
    }

    // 更新isCorrect状态
    this.updateCorrectStatus();
  }

  // 更新正确状态
  private updateCorrectStatus(): void {
    for (let i = 0; i < this.puzzlePieces.length; i++) {
      this.puzzlePieces[i].isCorrect = this.puzzlePieces[i].currentPos === this.puzzlePieces[i].id;
    }
  }

  // 点击拼图块
  private onPieceClick(index: number): void {
    if (!this.isPlaying || this.isCompleted) {
      return;
    }

    if (this.selectedPiece === -1) {
      // 选中第一个拼图块
      this.selectedPiece = index;
    } else if (this.selectedPiece === index) {
      // 取消选中
      this.selectedPiece = -1;
    } else {
      // 交换两个拼图块
      this.swapPieces(this.selectedPiece, index);
      this.selectedPiece = -1;
      this.moves++;

      // 检查是否完成
      if (this.checkCompletion()) {
        this.onGameComplete();
      }
    }
  }

  // 交换拼图块
  private swapPieces(index1: number, index2: number): void {
    const tempPos = this.puzzlePieces[index1].currentPos;
    this.puzzlePieces[index1].currentPos = this.puzzlePieces[index2].currentPos;
    this.puzzlePieces[index2].currentPos = tempPos;

    // 更新正确状态
    this.updateCorrectStatus();
  }

  // 检查是否完成
  private checkCompletion(): boolean {
    for (let i = 0; i < this.puzzlePieces.length; i++) {
      if (!this.puzzlePieces[i].isCorrect) {
        return false;
      }
    }
    return true;
  }

  // 游戏完成
  private async onGameComplete(): Promise<void> {
    this.isCompleted = true;
    this.isPlaying = false;

    if (this.timer !== -1) {
      clearInterval(this.timer);
    }

    // 计算得分(时间越少、步数越少,得分越高)
    let baseScore = 100;
    if (this.difficulty === 'medium') {
      baseScore = 200;
    } else if (this.difficulty === 'hard') {
      baseScore = 300;
    }

    // 时间奖励(每少于基准时间1秒加1分)
    const baseTime = this.gridSize * this.gridSize * 10; // 基准时间
    const timeBonus = Math.max(0, (baseTime - this.timeElapsed) * 2);

    // 步数奖励
    const baseSteps = this.gridSize * this.gridSize * 5; // 基准步数
    const stepsBonus = Math.max(0, (baseSteps - this.moves) * 3);

    const finalScore = Math.floor(baseScore + timeBonus + stepsBonus);
    this.score += finalScore;

    // 保存进度
    await this.saveProgress(finalScore);

    // 显示完成对话框
    setTimeout(() => {
      this.showCompletionDialog(finalScore);
    }, 500);
  }

  // 保存游戏进度
  private async saveProgress(points: number): Promise<void> {
    try {
      // 保存到学习进度
      await appStorage.completeLesson('拼图游戏', Math.floor(points / 50));

      // 检查成就
      await achievementManager.checkAndUpdateAchievements();
    } catch (error) {
      console.error('保存进度失败:', JSON.stringify(error));
    }
  }

  // 显示完成对话框
  private showCompletionDialog(points: number): void {
    const difficulty = this.difficulty === 'easy' ? '简单' :
                      (this.difficulty === 'medium' ? '中等' : '困难');

    this.getUIContext().getPromptAction().showDialog({
      title: '🎉 完成拼图！',
      message: `难度: ${difficulty}\n用时: ${Math.floor(this.timeElapsed / 60)}分${this.timeElapsed % 60}秒\n步数: ${this.moves}\n获得 ${points} 分!`,
      buttons: [
        { text: '继续挑战', color: '#4CAF50' },
        { text: '返回', color: '#999999' }
      ]
    }).then((result) => {
      if (result.index === 0) {
        // 继续挑战,增加难度
        if (this.difficulty === 'easy') {
          this.changeDifficulty('medium', 3);
        } else if (this.difficulty === 'medium') {
          this.changeDifficulty('hard', 4);
        } else {
          this.resetGame();
        }
      } else {
        this.getUIContext().getRouter().back();
      }
    });
  }

  // 切换难度
  private changeDifficulty(difficulty: string, gridSize: number): void {
    this.difficulty = difficulty;
    this.gridSize = gridSize;
    this.resetGame();
  }

  // 开始/暂停游戏
  private togglePlay(): void {
    if (this.isCompleted) {
      return;
    }

    this.isPlaying = !this.isPlaying;

    if (this.isPlaying) {
      // 开始计时
      this.timer = setInterval(() => {
        this.timeElapsed++;
      }, 1000);
    } else {
      // 暂停计时
      if (this.timer !== -1) {
        clearInterval(this.timer);
      }
    }
  }

  // 重新开始游戏
  private resetGame(): void {
    // 停止计时
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }

    // 重置状态
    this.moves = 0;
    this.timeElapsed = 0;
    this.isPlaying = false;
    this.isCompleted = false;
    this.selectedPiece = -1;

    // 重新初始化拼图
    this.initPuzzle();
  }

  // 显示原图
  private showOriginalImage(): void {
    let imageText = '';
    for (let row = 0; row < this.gridSize; row++) {
      for (let col = 0; col < this.gridSize; col++) {
        const pieceId = row * this.gridSize + col;
        imageText += this.getPieceEmoji(pieceId) + ' ';
      }
      imageText += '\n';
    }

    this.getUIContext().getPromptAction().showDialog({
      title: '原图预览',
      message: imageText,
      buttons: [{ text: '关闭', color: '#4CAF50' }]
    });
  }
}
