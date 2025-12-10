import { ColorConstants } from '../common/ColorConstants';

interface WordItem {
  english: string;
  chinese: string;
  phonetic: string;
}

@Entry
@Component
struct EnglishPage {
  @State currentIndex: number = 0;
  @State score: number = 0;
  @State showMeaning: boolean = false;
  @State currentCategory: string = 'animals';

  // 动物单词
  private animals: WordItem[] = [
    { english: 'Cat', chinese: '猫', phonetic: '/kæt/' },
    { english: 'Dog', chinese: '狗', phonetic: '/dɒɡ/' },
    { english: 'Bird', chinese: '鸟', phonetic: '/bɜːd/' },
    { english: 'Fish', chinese: '鱼', phonetic: '/fɪʃ/' },
    { english: 'Lion', chinese: '狮子', phonetic: '/ˈlaɪən/' },
    { english: 'Tiger', chinese: '老虎', phonetic: '/ˈtaɪɡər/' },
    { english: 'Elephant', chinese: '大象', phonetic: '/ˈelɪfənt/' },
    { english: 'Rabbit', chinese: '兔子', phonetic: '/ˈræbɪt/' }
  ];

  // 水果单词
  private fruits: WordItem[] = [
    { english: 'Apple', chinese: '苹果', phonetic: '/ˈæpl/' },
    { english: 'Banana', chinese: '香蕉', phonetic: '/bəˈnɑːnə/' },
    { english: 'Orange', chinese: '橙子', phonetic: '/ˈɒrɪndʒ/' },
    { english: 'Grape', chinese: '葡萄', phonetic: '/ɡreɪp/' },
    { english: 'Strawberry', chinese: '草莓', phonetic: '/ˈstrɔːbəri/' },
    { english: 'Watermelon', chinese: '西瓜', phonetic: '/ˈwɔːtəmelən/' }
  ];

  // 颜色单词
  private colors: WordItem[] = [
    { english: 'Red', chinese: '红色', phonetic: '/red/' },
    { english: 'Blue', chinese: '蓝色', phonetic: '/bluː/' },
    { english: 'Green', chinese: '绿色', phonetic: '/ɡriːn/' },
    { english: 'Yellow', chinese: '黄色', phonetic: '/ˈjeləʊ/' },
    { english: 'Purple', chinese: '紫色', phonetic: '/ˈpɜːpl/' },
    { english: 'Pink', chinese: '粉色', phonetic: '/pɪŋk/' }
  ];

  @State currentList: WordItem[] = this.animals;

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

        Text('英语单词')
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

      // 分类选择
      Row() {
        Button('动物')
          .fontSize(12)
          .fontColor(this.currentCategory === 'animals' ? Color.White : '#FF6B35')
          .backgroundColor(this.currentCategory === 'animals' ? '#FF6B35' : Color.White)
          .borderRadius(15)
          .borderWidth(1)
          .borderColor('#FF6B35')
          .height(32)
          .onClick(() => {
            this.currentCategory = 'animals';
            this.currentList = this.animals;
            this.currentIndex = 0;
            this.showMeaning = false;
          })

        Button('水果')
          .fontSize(12)
          .fontColor(this.currentCategory === 'fruits' ? Color.White : '#4CAF50')
          .backgroundColor(this.currentCategory === 'fruits' ? '#4CAF50' : Color.White)
          .borderRadius(15)
          .borderWidth(1)
          .borderColor('#4CAF50')
          .height(32)
          .margin({ left: 10 })
          .onClick(() => {
            this.currentCategory = 'fruits';
            this.currentList = this.fruits;
            this.currentIndex = 0;
            this.showMeaning = false;
          })

        Button('颜色')
          .fontSize(12)
          .fontColor(this.currentCategory === 'colors' ? Color.White : '#2196F3')
          .backgroundColor(this.currentCategory === 'colors' ? '#2196F3' : Color.White)
          .borderRadius(15)
          .borderWidth(1)
          .borderColor('#2196F3')
          .height(32)
          .margin({ left: 10 })
          .onClick(() => {
            this.currentCategory = 'colors';
            this.currentList = this.colors;
            this.currentIndex = 0;
            this.showMeaning = false;
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding(15)

      // 单词卡片
      Column() {
        Text(this.currentList[this.currentIndex].english)
          .fontSize(50)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text(this.currentList[this.currentIndex].phonetic)
          .fontSize(18)
          .fontColor(ColorConstants.TEXT_TERTIARY)
          .margin({ top: 10 })

        if (this.showMeaning) {
          Text(this.currentList[this.currentIndex].chinese)
            .fontSize(30)
            .fontColor('#FF6B35')
            .margin({ top: 20 })
        } else {
          Text('点击查看中文')
            .fontSize(14)
            .fontColor(ColorConstants.ICON_DISABLED)
            .margin({ top: 20 })
        }
      }
      .width('85%')
      .height(250)
      .backgroundColor(Color.White)
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .shadow({ radius: 15, color: '#00000015' })
      .margin({ top: 20 })
      .onClick(() => {
        this.showMeaning = !this.showMeaning;
      })

      // 播放发音按钮
      Button('🔊 播放发音')
        .fontSize(16)
        .fontColor(Color.White)
        .backgroundColor('#4CAF50')
        .borderRadius(25)
        .height(50)
        .width(200)
        .margin({ top: 30 })
        .onClick(() => {
          this.getUIContext().getPromptAction().showToast({
            message: `发音: ${this.currentList[this.currentIndex].english}`,
            duration: 1000
          });
        })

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
              this.showMeaning = false;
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
              this.showMeaning = false;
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
