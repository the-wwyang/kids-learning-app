import { ColorConstants } from '../common/ColorConstants';
// 增强版拼音学习页面 - 包含声调和整体认读音节
import { appStorage } from '../storage/AppStorageManager';
import { achievementManager } from '../storage/AchievementManager';
import { ScoreConfig } from '../common/Constants';
import { audioService } from '../services/AudioService';
import { learningService } from '../services/LearningService';
import { common } from '@kit.AbilityKit';

interface PinyinItem {
  pinyin: string;
  character: string;
  audio: string;
  tone?: number;  // 声调 1-4
}

@Entry
@Component
struct PinyinPage {
  @State currentIndex: number = 0;
  @State isPlaying: boolean = false;
  @State score: number = 0;
  @State showAnswer: boolean = false;

  // 声母 (23个)
  private shengmu: PinyinItem[] = [
    { pinyin: 'b', character: '玻', audio: 'bo' },
    { pinyin: 'p', character: '坡', audio: 'po' },
    { pinyin: 'm', character: '摸', audio: 'mo' },
    { pinyin: 'f', character: '佛', audio: 'fo' },
    { pinyin: 'd', character: '得', audio: 'de' },
    { pinyin: 't', character: '特', audio: 'te' },
    { pinyin: 'n', character: '讷', audio: 'ne' },
    { pinyin: 'l', character: '勒', audio: 'le' },
    { pinyin: 'g', character: '哥', audio: 'ge' },
    { pinyin: 'k', character: '科', audio: 'ke' },
    { pinyin: 'h', character: '喝', audio: 'he' },
    { pinyin: 'j', character: '鸡', audio: 'ji' },
    { pinyin: 'q', character: '七', audio: 'qi' },
    { pinyin: 'x', character: '西', audio: 'xi' },
    { pinyin: 'zh', character: '知', audio: 'zhi' },
    { pinyin: 'ch', character: '吃', audio: 'chi' },
    { pinyin: 'sh', character: '狮', audio: 'shi' },
    { pinyin: 'r', character: '日', audio: 'ri' },
    { pinyin: 'z', character: '资', audio: 'zi' },
    { pinyin: 'c', character: '次', audio: 'ci' },
    { pinyin: 's', character: '丝', audio: 'si' },
    { pinyin: 'y', character: '医', audio: 'yi' },
    { pinyin: 'w', character: '屋', audio: 'wu' }
  ];

  // 韵母 (24个单韵母+复韵母)
  private yunmu: PinyinItem[] = [
    // 单韵母
    { pinyin: 'a', character: '啊', audio: 'a' },
    { pinyin: 'o', character: '哦', audio: 'o' },
    { pinyin: 'e', character: '鹅', audio: 'e' },
    { pinyin: 'i', character: '衣', audio: 'yi' },
    { pinyin: 'u', character: '乌', audio: 'wu' },
    { pinyin: 'ü', character: '鱼', audio: 'yu' },
    // 复韵母
    { pinyin: 'ai', character: '爱', audio: 'ai' },
    { pinyin: 'ei', character: '欸', audio: 'ei' },
    { pinyin: 'ui', character: '威', audio: 'ui' },
    { pinyin: 'ao', character: '熬', audio: 'ao' },
    { pinyin: 'ou', character: '欧', audio: 'ou' },
    { pinyin: 'iu', character: '优', audio: 'iu' },
    { pinyin: 'ie', character: '耶', audio: 'ie' },
    { pinyin: 'üe', character: '约', audio: 'yue' },
    { pinyin: 'er', character: '儿', audio: 'er' },
    // 前鼻韵母
    { pinyin: 'an', character: '安', audio: 'an' },
    { pinyin: 'en', character: '恩', audio: 'en' },
    { pinyin: 'in', character: '因', audio: 'yin' },
    { pinyin: 'un', character: '温', audio: 'wen' },
    { pinyin: 'ün', character: '晕', audio: 'yun' },
    // 后鼻韵母
    { pinyin: 'ang', character: '昂', audio: 'ang' },
    { pinyin: 'eng', character: '亨', audio: 'heng' },
    { pinyin: 'ing', character: '英', audio: 'ying' },
    { pinyin: 'ong', character: '轰', audio: 'hong' }
  ];

  // 整体认读音节 (16个)
  private zhengti: PinyinItem[] = [
    { pinyin: 'zhi', character: '知', audio: 'zhi' },
    { pinyin: 'chi', character: '吃', audio: 'chi' },
    { pinyin: 'shi', character: '狮', audio: 'shi' },
    { pinyin: 'ri', character: '日', audio: 'ri' },
    { pinyin: 'zi', character: '资', audio: 'zi' },
    { pinyin: 'ci', character: '次', audio: 'ci' },
    { pinyin: 'si', character: '丝', audio: 'si' },
    { pinyin: 'yi', character: '衣', audio: 'yi' },
    { pinyin: 'wu', character: '乌', audio: 'wu' },
    { pinyin: 'yu', character: '鱼', audio: 'yu' },
    { pinyin: 'ye', character: '耶', audio: 'ye' },
    { pinyin: 'yue', character: '月', audio: 'yue' },
    { pinyin: 'yuan', character: '圆', audio: 'yuan' },
    { pinyin: 'yin', character: '因', audio: 'yin' },
    { pinyin: 'yun', character: '云', audio: 'yun' },
    { pinyin: 'ying', character: '英', audio: 'ying' }
  ];

  // 声调练习（以a为例）
  private shengdiao: PinyinItem[] = [
    { pinyin: 'ā', character: '阿', audio: 'a1', tone: 1 },
    { pinyin: 'á', character: '啊', audio: 'a2', tone: 2 },
    { pinyin: 'ǎ', character: '啊', audio: 'a3', tone: 3 },
    { pinyin: 'à', character: '啊', audio: 'a4', tone: 4 }
  ];

  @State currentType: string = 'shengmu';
  @State currentList: PinyinItem[] = this.shengmu;

  // 初始化音频服务
  async aboutToAppear() {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    await audioService.init(context);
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

        Text('拼音学习')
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

      // 类型切换（4个选项）
      Scroll() {
        Row({ space: 10 }) {
          Button('声母')
            .fontSize(12)
            .fontColor(this.currentType === 'shengmu' ? Color.White : '#FF6B35')
            .backgroundColor(this.currentType === 'shengmu' ? '#FF6B35' : Color.White)
            .borderRadius(15)
            .borderWidth(1)
            .borderColor('#FF6B35')
            .height(32)
            .onClick(() => {
              this.switchType('shengmu', this.shengmu);
            })

          Button('韵母')
            .fontSize(12)
            .fontColor(this.currentType === 'yunmu' ? Color.White : '#FF6B35')
            .backgroundColor(this.currentType === 'yunmu' ? '#FF6B35' : Color.White)
            .borderRadius(15)
            .borderWidth(1)
            .borderColor('#FF6B35')
            .height(32)
            .onClick(() => {
              this.switchType('yunmu', this.yunmu);
            })

          Button('整体认读')
            .fontSize(12)
            .fontColor(this.currentType === 'zhengti' ? Color.White : '#4CAF50')
            .backgroundColor(this.currentType === 'zhengti' ? '#4CAF50' : Color.White)
            .borderRadius(15)
            .borderWidth(1)
            .borderColor('#4CAF50')
            .height(32)
            .onClick(() => {
              this.switchType('zhengti', this.zhengti);
            })

          Button('声调')
            .fontSize(12)
            .fontColor(this.currentType === 'shengdiao' ? Color.White : '#9C27B0')
            .backgroundColor(this.currentType === 'shengdiao' ? '#9C27B0' : Color.White)
            .borderRadius(15)
            .borderWidth(1)
            .borderColor('#9C27B0')
            .height(32)
            .onClick(() => {
              this.switchType('shengdiao', this.shengdiao);
            })
        }
        .padding({ left: 15, right: 15 })
      }
      .width('100%')
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .padding({ top: 15, bottom: 15 })

      // 主要学习区域
      Column() {
        // Swiper 拼音卡片滑动组件
        Swiper() {
          ForEach(this.currentList, (item: PinyinItem, index: number) => {
            // 拼音显示卡片
            Column() {
              Text(item.pinyin)
                .fontSize(this.currentType === 'shengdiao' ? 100 : 120)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.getTypeColor())

              if (this.showAnswer && index === this.currentIndex) {
                Text(item.character)
                  .fontSize(40)
                  .fontColor('#666666')
                  .margin({ top: 20 })

                // 如果是声调，显示声调说明
                if (this.currentType === 'shengdiao' && item.tone) {
                  Text(this.getToneDescription(item.tone))
                    .fontSize(14)
                    .fontColor(ColorConstants.TEXT_TERTIARY)
                    .margin({ top: 10 })
                }
              }
            }
            .width('100%')
            .height(280)
            .backgroundColor(Color.White)
            .borderRadius(20)
            .justifyContent(FlexAlign.Center)
            .shadow({ radius: 15, color: '#00000015' })
            .onClick(() => {
              if (index === this.currentIndex) {
                this.showAnswer = !this.showAnswer;
              }
            })
          }, (item: PinyinItem, index: number) => `${this.currentType}_${index}`)
        }
        .width('80%')
        .height(280)
        .index(this.currentIndex)
        .onChange((index: number) => {
          this.currentIndex = index;
          this.showAnswer = false;
        })
        .indicator(true)
        .indicatorStyle({
          selectedColor: this.getTypeColor(),
          color: '#E0E0E0',
          size: 8
        })
        .curve(Curve.EaseInOut)
        .duration(300)
        .loop(false)
        .effectMode(EdgeEffect.Spring)  // 添加边界回弹动效

        // 播放按钮
        Button(this.isPlaying ? '播放中...' : '🔊 播放发音')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#4CAF50')
          .borderRadius(25)
          .height(50)
          .width(200)
          .margin({ top: 30 })
          .onClick(() => {
            this.playSound();
          })

        // 进度指示
        Text(`${this.currentIndex + 1} / ${this.currentList.length}`)
          .fontSize(14)
          .fontColor(ColorConstants.TEXT_TERTIARY)
          .margin({ top: 20 })

        // 进度条
        Progress({ value: this.currentIndex + 1, total: this.currentList.length, type: ProgressType.Linear })
          .width('80%')
          .height(8)
          .color(this.getTypeColor())
          .backgroundColor('#E0E0E0')
          .margin({ top: 10 })
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)

      // 底部导航按钮
      Row() {
        Button('上一个')
          .fontSize(16)
          .fontColor(this.getTypeColor())
          .backgroundColor(Color.White)
          .borderRadius(25)
          .borderWidth(1)
          .borderColor(this.getTypeColor())
          .height(50)
          .layoutWeight(1)
          .enabled(this.currentIndex > 0)
          .opacity(this.currentIndex > 0 ? 1 : 0.5)
          .onClick(() => {
            if (this.currentIndex > 0) {
              this.currentIndex--;
              this.showAnswer = false;
            }
          })

        Button('下一个')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor(this.getTypeColor())
          .borderRadius(25)
          .height(50)
          .layoutWeight(1)
          .margin({ left: 15 })
          .onClick(() => {
            if (this.currentIndex < this.currentList.length - 1) {
              this.currentIndex++;
              this.showAnswer = false;
              this.score += ScoreConfig.PINYIN_NEXT_REWARD;
            } else {
              // 完成本组学习,保存进度
              this.completeCurrentSection();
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

  // 切换类型
  private switchType(type: string, list: PinyinItem[]) {
    this.currentType = type;
    this.currentList = list;
    this.currentIndex = 0;
    this.showAnswer = false;
  }

  // 获取类型颜色
  private getTypeColor(): string {
    switch (this.currentType) {
      case 'shengmu':
        return '#FF6B35';
      case 'yunmu':
        return '#FF6B35';
      case 'zhengti':
        return '#4CAF50';
      case 'shengdiao':
        return '#9C27B0';
      default:
        return '#FF6B35';
    }
  }

  // 获取声调描述
  private getToneDescription(tone: number): string {
    switch (tone) {
      case 1:
        return '第一声：阴平，高而平';
      case 2:
        return '第二声：阳平，由低到高';
      case 3:
        return '第三声：上声，先降后升';
      case 4:
        return '第四声：去声，由高到低';
      default:
        return '';
    }
  }

  private async playSound() {
    // 使用AudioService播放音频
    this.isPlaying = true;
    const audioFileName = `${this.currentList[this.currentIndex].audio}.mp3`;

    try {
      const success = await audioService.playAudio(audioFileName);

      if (!success) {
        // 播放失败，显示提示（可能是音频文件不存在）
        this.getUIContext().getPromptAction().showToast({
          message: `音频文件不存在，可稍后添加: ${audioFileName}`,
          duration: 2000
        });
      }
    } catch (err) {
      console.error('播放音频时出错', JSON.stringify(err));
    }

    // 1秒后重置播放状态
    setTimeout(() => {
      this.isPlaying = false;
    }, 1000);
  }

  // 完成当前部分学习
  private async completeCurrentSection() {
    const sectionName = this.getSectionName();

    // 使用学习服务保存进度
    await learningService.completeLesson('拼音', ScoreConfig.PINYIN_SECTION_COMPLETE, sectionName);

    this.getUIContext().getPromptAction().showDialog({
      title: '🎉 恭喜完成！',
      message: `完成${sectionName}学习！\n获得${ScoreConfig.PINYIN_SECTION_COMPLETE}颗星星⭐`,
      buttons: [
        { text: '继续学习', color: '#4CAF50' },
        { text: '返回', color: '#999999' }
      ]
    }).then((result) => {
      if (result.index === 0) {
        // 切换到下一组
        this.switchToNextSection();
      } else {
        this.getUIContext().getRouter().back();
      }
    });
  }

  // 获取当前学习内容名称
  private getSectionName(): string {
    switch (this.currentType) {
      case 'shengmu':
        return '声母';
      case 'yunmu':
        return '韵母';
      case 'zhengti':
        return '整体认读音节';
      case 'shengdiao':
        return '声调';
      default:
        return '';
    }
  }

  // 切换到下一组
  private switchToNextSection() {
    if (this.currentType === 'shengmu') {
      this.switchType('yunmu', this.yunmu);
    } else if (this.currentType === 'yunmu') {
      this.switchType('zhengti', this.zhengti);
    } else if (this.currentType === 'zhengti') {
      this.switchType('shengdiao', this.shengdiao);
    } else {
      this.switchType('shengmu', this.shengmu);
    }
  }
}
