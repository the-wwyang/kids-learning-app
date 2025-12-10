import { ColorConstants } from '../common/ColorConstants';

interface PoemItem {
  title: string;
  author: string;
  dynasty: string;
  content: string[];
  translation: string;
}

@Entry
@Component
struct PoetryPage {
  @State currentIndex: number = 0;
  @State score: number = 0;
  @State showTranslation: boolean = false;
  @State isReciting: boolean = false;

  private poems: PoemItem[] = [
    {
      title: '静夜思',
      author: '李白',
      dynasty: '唐',
      content: ['床前明月光，', '疑是地上霜。', '举头望明月，', '低头思故乡。'],
      translation: '床前洒满明亮的月光，好像地上铺了一层霜。抬头望着天上的明月，低头思念远方的故乡。'
    },
    {
      title: '春晓',
      author: '孟浩然',
      dynasty: '唐',
      content: ['春眠不觉晓，', '处处闻啼鸟。', '夜来风雨声，', '花落知多少。'],
      translation: '春天睡眠香甜不知不觉天就亮了，醒来时到处听到鸟儿的啼叫声。夜里迷迷糊糊听到风雨声，不知花儿被打落了多少。'
    },
    {
      title: '咏鹅',
      author: '骆宾王',
      dynasty: '唐',
      content: ['鹅鹅鹅，', '曲项向天歌。', '白毛浮绿水，', '红掌拨清波。'],
      translation: '鹅呀鹅，弯着脖子向天高歌。白色的羽毛漂浮在绿水上，红色的脚掌拨动着清波。'
    },
    {
      title: '登鹳雀楼',
      author: '王之涣',
      dynasty: '唐',
      content: ['白日依山尽，', '黄河入海流。', '欲穷千里目，', '更上一层楼。'],
      translation: '太阳依傍山峦渐渐落下，黄河向大海奔流不息。想要看到更远的地方，就要再登上一层楼。'
    },
    {
      title: '悯农',
      author: '李绅',
      dynasty: '唐',
      content: ['锄禾日当午，', '汗滴禾下土。', '谁知盘中餐，', '粒粒皆辛苦。'],
      translation: '农民在正午时分顶着烈日锄地，汗水滴落在禾苗下的泥土里。有谁知道碗里的饭，每一粒都是农民辛苦劳动得来的。'
    }
  ];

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

        Text('古诗学习')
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

      Scroll() {
        Column() {
          // 古诗卡片
          Column() {
            // 标题和作者
            Text(this.poems[this.currentIndex].title)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')

            Text(`【${this.poems[this.currentIndex].dynasty}】${this.poems[this.currentIndex].author}`)
              .fontSize(14)
              .fontColor(ColorConstants.TEXT_TERTIARY)
              .margin({ top: 8 })

            // 诗句内容
            Column() {
              ForEach(this.poems[this.currentIndex].content, (line: string) => {
                Text(line)
                  .fontSize(22)
                  .fontColor('#333333')
                  .margin({ top: 12 })
                  .fontFamily('serif')
              })
            }
            .margin({ top: 20 })

            // 译文
            if (this.showTranslation) {
              Column() {
                Text('【译文】')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FF6B35')
                  .margin({ top: 20 })

                Text(this.poems[this.currentIndex].translation)
                  .fontSize(14)
                  .fontColor('#666666')
                  .margin({ top: 8 })
                  .lineHeight(22)
              }
              .width('100%')
              .padding(15)
              .backgroundColor('#FFF4E6')
              .borderRadius(10)
              .margin({ top: 15 })
            }
          }
          .width('90%')
          .padding(25)
          .backgroundColor(Color.White)
          .borderRadius(20)
          .shadow({ radius: 15, color: '#00000015' })
          .margin({ top: 15 })

          // 功能按钮
          Row() {
            Button(this.showTranslation ? '隐藏译文' : '查看译文')
              .fontSize(14)
              .fontColor('#FF6B35')
              .backgroundColor(Color.White)
              .borderRadius(20)
              .borderWidth(1)
              .borderColor('#FF6B35')
              .height(40)
              .layoutWeight(1)
              .onClick(() => {
                this.showTranslation = !this.showTranslation;
              })

            Button('🔊 朗读')
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor('#4CAF50')
              .borderRadius(20)
              .height(40)
              .layoutWeight(1)
              .margin({ left: 10 })
              .onClick(() => {
                this.isReciting = true;
                this.getUIContext().getPromptAction().showToast({
                  message: '正在朗读古诗...',
                  duration: 2000
                });
                setTimeout(() => {
                  this.isReciting = false;
                }, 2000);
              })
          }
          .width('90%')
          .margin({ top: 20 })

          // 背诵模式按钮
          Button('📝 背诵模式')
            .fontSize(14)
            .fontColor(Color.White)
            .backgroundColor('#2196F3')
            .borderRadius(20)
            .height(40)
            .width('90%')
            .margin({ top: 10 })
            .onClick(() => {
              this.getUIContext().getPromptAction().showToast({
                message: '背诵模式开发中...',
                duration: 1500
              });
            })

          // 进度
          Text(`${this.currentIndex + 1} / ${this.poems.length}`)
            .fontSize(14)
            .fontColor(ColorConstants.TEXT_TERTIARY)
            .margin({ top: 20 })

          Progress({ value: this.currentIndex + 1, total: this.poems.length, type: ProgressType.Linear })
            .width('80%')
            .height(8)
            .color('#FF6B35')
            .backgroundColor('#E0E0E0')
            .margin({ top: 10 })

          // 底部导航
          Row() {
            Button('上一首')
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
                  this.showTranslation = false;
                }
              })

            Button('下一首')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor('#FF6B35')
              .borderRadius(25)
              .height(50)
              .layoutWeight(1)
              .margin({ left: 15 })
              .onClick(() => {
                if (this.currentIndex < this.poems.length - 1) {
                  this.currentIndex++;
                  this.showTranslation = false;
                  this.score += 10;
                } else {
                  this.getUIContext().getPromptAction().showToast({
                    message: '恭喜完成全部古诗学习！+50分',
                    duration: 2000
                  });
                  this.score += 50;
                }
              })
          }
          .width('90%')
          .padding({ top: 20, bottom: 30 })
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
  pageTransition() {
    PageTransitionEnter({ duration: 300 })
      .slide(SlideEffect.Right)
      .opacity(0)

    PageTransitionExit({ duration: 300 })
      .slide(SlideEffect.Left)
      .opacity(1)
  }
}
