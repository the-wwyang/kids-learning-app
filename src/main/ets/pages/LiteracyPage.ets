import { ColorConstants } from '../common/ColorConstants';

interface CharacterItem {
  character: string;
  pinyin: string;
  meaning: string;
  strokes: number;
  example: string;
}

@Entry
@Component
struct LiteracyPage {
  @State currentIndex: number = 0;
  @State score: number = 0;
  @State showDetails: boolean = false;
  @State currentLevel: string = 'level1';

  // 一年级常用字
  private level1: CharacterItem[] = [
    { character: '人', pinyin: 'rén', meaning: '人类', strokes: 2, example: '人民' },
    { character: '口', pinyin: 'kǒu', meaning: '嘴巴', strokes: 3, example: '人口' },
    { character: '手', pinyin: 'shǒu', meaning: '手掌', strokes: 4, example: '小手' },
    { character: '日', pinyin: 'rì', meaning: '太阳', strokes: 4, example: '日出' },
    { character: '月', pinyin: 'yuè', meaning: '月亮', strokes: 4, example: '月光' },
    { character: '水', pinyin: 'shuǐ', meaning: '液体', strokes: 4, example: '水果' },
    { character: '火', pinyin: 'huǒ', meaning: '燃烧', strokes: 4, example: '火车' },
    { character: '山', pinyin: 'shān', meaning: '高地', strokes: 3, example: '大山' }
  ];

  // 二年级常用字
  private level2: CharacterItem[] = [
    { character: '春', pinyin: 'chūn', meaning: '春天', strokes: 9, example: '春风' },
    { character: '夏', pinyin: 'xià', meaning: '夏天', strokes: 10, example: '夏日' },
    { character: '秋', pinyin: 'qiū', meaning: '秋天', strokes: 9, example: '秋叶' },
    { character: '冬', pinyin: 'dōng', meaning: '冬天', strokes: 5, example: '冬雪' },
    { character: '花', pinyin: 'huā', meaning: '植物', strokes: 7, example: '花朵' },
    { character: '草', pinyin: 'cǎo', meaning: '植物', strokes: 9, example: '小草' }
  ];

  @State currentList: CharacterItem[] = this.level1;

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

        Text('识字学习')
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

      // 级别选择
      Row() {
        Button('一年级')
          .fontSize(12)
          .fontColor(this.currentLevel === 'level1' ? Color.White : '#FF6B35')
          .backgroundColor(this.currentLevel === 'level1' ? '#FF6B35' : Color.White)
          .borderRadius(15)
          .borderWidth(1)
          .borderColor('#FF6B35')
          .height(32)
          .onClick(() => {
            this.currentLevel = 'level1';
            this.currentList = this.level1;
            this.currentIndex = 0;
            this.showDetails = false;
          })

        Button('二年级')
          .fontSize(12)
          .fontColor(this.currentLevel === 'level2' ? Color.White : '#4CAF50')
          .backgroundColor(this.currentLevel === 'level2' ? '#4CAF50' : Color.White)
          .borderRadius(15)
          .borderWidth(1)
          .borderColor('#4CAF50')
          .height(32)
          .margin({ left: 15 })
          .onClick(() => {
            this.currentLevel = 'level2';
            this.currentList = this.level2;
            this.currentIndex = 0;
            this.showDetails = false;
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding(15)

      // 汉字卡片
      Column() {
        Text(this.currentList[this.currentIndex].character)
          .fontSize(120)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text(this.currentList[this.currentIndex].pinyin)
          .fontSize(24)
          .fontColor('#FF6B35')
          .margin({ top: 10 })

        if (this.showDetails) {
          Column({ space: 8 }) {
            Row() {
              Text('释义：')
                .fontSize(14)
                .fontColor('#666666')
              Text(this.currentList[this.currentIndex].meaning)
                .fontSize(14)
                .fontColor('#333333')
            }

            Row() {
              Text('笔画：')
                .fontSize(14)
                .fontColor('#666666')
              Text(`${this.currentList[this.currentIndex].strokes} 画`)
                .fontSize(14)
                .fontColor('#333333')
            }

            Row() {
              Text('组词：')
                .fontSize(14)
                .fontColor('#666666')
              Text(this.currentList[this.currentIndex].example)
                .fontSize(14)
                .fontColor('#FF6B35')
            }
          }
          .margin({ top: 15 })
        }
      }
      .width('85%')
      .height(320)
      .backgroundColor(Color.White)
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .shadow({ radius: 15, color: '#00000015' })
      .margin({ top: 10 })
      .onClick(() => {
        this.showDetails = !this.showDetails;
      })

      // 提示文字
      Text(this.showDetails ? '点击收起详情' : '点击查看详情')
        .fontSize(12)
        .fontColor(ColorConstants.ICON_DISABLED)
        .margin({ top: 10 })

      // 功能按钮
      Row() {
        Button('🔊 发音')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#4CAF50')
          .borderRadius(20)
          .height(40)
          .layoutWeight(1)
          .onClick(() => {
            this.getUIContext().getPromptAction().showToast({
              message: `发音: ${this.currentList[this.currentIndex].pinyin}`,
              duration: 1000
            });
          })

        Button('✏️ 书写')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#2196F3')
          .borderRadius(20)
          .height(40)
          .layoutWeight(1)
          .margin({ left: 10 })
          .onClick(() => {
            this.getUIContext().getPromptAction().showToast({
              message: '书写练习功能开发中...',
              duration: 1500
            });
          })
      }
      .width('85%')
      .margin({ top: 20 })

      // 进度
      Text(`${this.currentIndex + 1} / ${this.currentList.length}`)
        .fontSize(14)
        .fontColor(ColorConstants.TEXT_TERTIARY)
        .margin({ top: 15 })

      Progress({ value: this.currentIndex + 1, total: this.currentList.length, type: ProgressType.Linear })
        .width('80%')
        .height(8)
        .color('#FF6B35')
        .backgroundColor('#E0E0E0')
        .margin({ top: 10 })

      Blank()

      // 底部导航
      Row() {
        Button('上一个')
          .fontSize(16)
          .fontColor('#FF6B35')
          .backgroundColor(Color.White)
          .borderRadius(25)
          .borderWidth(1)
          .borderColor('#FF6B35')
          .height(50)
          .layoutWeight(1)
          .enabled(this.currentIndex > 0)
          .opacity(this.currentIndex > 0 ? 1 : 0.5)
          .onClick(() => {
            if (this.currentIndex > 0) {
              this.currentIndex--;
              this.showDetails = false;
            }
          })

        Button('下一个')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .borderRadius(25)
          .height(50)
          .layoutWeight(1)
          .margin({ left: 15 })
          .onClick(() => {
            if (this.currentIndex < this.currentList.length - 1) {
              this.currentIndex++;
              this.showDetails = false;
              this.score += 5;
            } else {
              this.getUIContext().getPromptAction().showToast({
                message: '恭喜完成本组学习！+30分',
                duration: 2000
              });
              this.score += 30;
            }
          })
      }
      .width('90%')
      .padding({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
  pageTransition() {
    PageTransitionEnter({ duration: 300 })
      .slide(SlideEffect.Right)
      .opacity(0)

    PageTransitionExit({ duration: 300 })
      .slide(SlideEffect.Left)
      .opacity(1)
  }
}
