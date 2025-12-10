import { ColorConstants } from '../common/ColorConstants';
// 帮助反馈页面

// FAQ项接口
interface FAQItem {
  question: string;
  answer: string;
}

@Entry
@Component
struct HelpFeedbackPage {
  @State currentTab: number = 0;
  @State feedbackText: string = '';
  @State feedbackType: string = 'bug'; // bug, suggestion, other
  @State contactInfo: string = '';

  // 常见问题列表
  private faqList: FAQItem[] = [
    {
      question: '如何开始学习？',
      answer: '在首页点击学习模块卡片即可开始学习。每个模块都有详细的引导和练习题目。'
    },
    {
      question: '星星有什么用？',
      answer: '星星是学习积分，完成学习任务可以获得星星。累积星星可以提升等级，解锁成就和奖励。'
    },
    {
      question: '如何查看学习进度？',
      answer: '在"我的"页面点击"学习报告"，可以查看详细的学习数据和进度统计。'
    },
    {
      question: '忘记密码怎么办？',
      answer: '在登录页面点击"忘记密码"，通过手机验证码重置密码。如需帮助请联系客服。'
    },
    {
      question: '如何设置学习提醒？',
      answer: '在"我的"页面点击"学习提醒"，可以设置每日学习时间提醒，帮助养成学习习惯。'
    },
    {
      question: '成就如何解锁？',
      answer: '完成特定学习任务会自动解锁成就。在"成就"页面可以查看所有成就和解锁条件。'
    },
    {
      question: '数据会丢失吗？',
      answer: '所有学习数据都会自动保存到本地。建议定期在设置中导出数据备份。'
    },
    {
      question: '如何联系客服？',
      answer: '在本页面底部的"联系我们"区域可以找到客服联系方式，或直接提交反馈。'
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

        Text('帮助与反馈')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('')
          .width(28)
      }
      .width('100%')
      .padding({ left: 15, right: 15, top: 10, bottom: 10 })
      .backgroundColor(Color.White)

      // 标签页切换
      Tabs({ barPosition: BarPosition.Start }) {
        TabContent() {
          this.HelpContent()
        }.tabBar('❓ 常见问题')

        TabContent() {
          this.FeedbackContent()
        }.tabBar('📝 意见反馈')

        TabContent() {
          this.ContactContent()
        }.tabBar('📞 联系我们')
      }
      .width('100%')
      .height('100%')
      .scrollable(true)
      .barMode(BarMode.Fixed)
      .onChange((index: number) => {
        this.currentTab = index;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  HelpContent() {
    Scroll() {
      Column({ space: 10 }) {
        Text('💡 使用指南')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('90%')
          .margin({ top: 20, bottom: 10 })

        // 常见问题列表
        ForEach(this.faqList, (item: FAQItem) => {
          this.FAQItem(item.question, item.answer)
        })
      }
      .width('100%')
      .padding({ bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Auto)
    .scrollBarColor('#999999')
    .scrollBarWidth(4)
    .edgeEffect(EdgeEffect.Spring)
    .friction(0.6)
  }

  @Builder
  FAQItem(question: string, answer: string) {
    Column() {
      Row() {
        Text('Q')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .width(24)
          .height(24)
          .borderRadius(12)
          .textAlign(TextAlign.Center)
        Text(question)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ left: 10 })
          .layoutWeight(1)
      }
      .width('100%')

      Row() {
        Text('A')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#4CAF50')
          .width(24)
          .height(24)
          .borderRadius(12)
          .textAlign(TextAlign.Center)
        Text(answer)
          .fontSize(13)
          .fontColor('#666666')
          .margin({ left: 10 })
          .layoutWeight(1)
          .lineHeight(20)
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .width('90%')
    .padding(15)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ left: '5%', right: '5%' })
  }

  @Builder
  FeedbackContent() {
    Scroll() {
      Column() {
        Text('📢 您的反馈对我们很重要')
          .fontSize(16)
          .fontColor('#666666')
          .width('90%')
          .margin({ top: 20, bottom: 20 })
          .textAlign(TextAlign.Center)

        // 反馈类型选择
        Text('反馈类型')
          .fontSize(14)
          .fontColor('#333333')
          .fontWeight(FontWeight.Bold)
          .width('90%')
          .margin({ bottom: 10 })

        Row({ space: 10 }) {
          Button('Bug反馈')
            .fontSize(12)
            .fontColor(this.feedbackType === 'bug' ? Color.White : '#F44336')
            .backgroundColor(this.feedbackType === 'bug' ? '#F44336' : Color.White)
            .borderRadius(15)
            .borderWidth(1)
            .borderColor('#F44336')
            .height(30)
            .onClick(() => {
              this.feedbackType = 'bug';
            })

          Button('功能建议')
            .fontSize(12)
            .fontColor(this.feedbackType === 'suggestion' ? Color.White : '#4CAF50')
            .backgroundColor(this.feedbackType === 'suggestion' ? '#4CAF50' : Color.White)
            .borderRadius(15)
            .borderWidth(1)
            .borderColor('#4CAF50')
            .height(30)
            .onClick(() => {
              this.feedbackType = 'suggestion';
            })

          Button('其他')
            .fontSize(12)
            .fontColor(this.feedbackType === 'other' ? Color.White : '#FF9800')
            .backgroundColor(this.feedbackType === 'other' ? '#FF9800' : Color.White)
            .borderRadius(15)
            .borderWidth(1)
            .borderColor('#FF9800')
            .height(30)
            .onClick(() => {
              this.feedbackType = 'other';
            })
        }
        .width('90%')
        .margin({ bottom: 20 })

        // 反馈内容
        Text('反馈内容')
          .fontSize(14)
          .fontColor('#333333')
          .fontWeight(FontWeight.Bold)
          .width('90%')
          .margin({ bottom: 10 })

        TextArea({ placeholder: '请详细描述您的问题或建议...' })
          .width('90%')
          .height(150)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.feedbackText = value;
          })
          .margin({ bottom: 20 })

        // 联系方式(可选)
        Text('联系方式（可选）')
          .fontSize(14)
          .fontColor('#333333')
          .fontWeight(FontWeight.Bold)
          .width('90%')
          .margin({ bottom: 10 })

        TextInput({ placeholder: '手机号或邮箱，方便我们回复您' })
          .width('90%')
          .height(45)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.contactInfo = value;
          })
          .margin({ bottom: 30 })

        // 提交按钮
        Button('提交反馈')
          .width('90%')
          .height(50)
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .borderRadius(25)
          .onClick(() => {
            this.submitFeedback();
          })
      }
      .width('100%')
      .padding({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Auto)
    .scrollBarColor('#999999')
    .scrollBarWidth(4)
    .edgeEffect(EdgeEffect.Spring)
    .friction(0.6)
  }

  @Builder
  ContactContent() {
    Scroll() {
      Column() {
        Text('📧 联系方式')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('90%')
          .margin({ top: 20, bottom: 20 })

        // 联系方式卡片
        this.ContactCard('客服邮箱', '📧', 'support@kidslearning.com')
        this.ContactCard('客服电话', '📞', '400-123-4567')
        this.ContactCard('工作时间', '⏰', '周一至周五 9:00-18:00')
        this.ContactCard('官方网站', '🌐', 'www.kidslearning.com')

        Text('🎯 关注我们')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('90%')
          .margin({ top: 30, bottom: 20 })

        this.ContactCard('微信公众号', '💬', 'KidsLearning')
        this.ContactCard('微博', '📱', '@儿童学习助手')
        this.ContactCard('抖音', '🎵', '@儿童学习')

        Text('💡 温馨提示')
          .fontSize(14)
          .fontColor('#666666')
          .width('90%')
          .margin({ top: 30 })
          .lineHeight(22)
          .opacity(0.8)
        Text('如遇紧急问题，请拨打客服电话。\n我们会在1个工作日内回复您的反馈。')
          .fontSize(12)
          .fontColor(ColorConstants.TEXT_TERTIARY)
          .width('90%')
          .margin({ top: 10 })
          .lineHeight(20)
      }
      .width('100%')
      .padding({ bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Auto)
    .scrollBarColor('#999999')
    .scrollBarWidth(4)
    .edgeEffect(EdgeEffect.Spring)
    .friction(0.6)
  }

  @Builder
  ContactCard(title: string, icon: string, content: string) {
    Row() {
      Text(icon)
        .fontSize(30)
        .margin({ right: 15 })
      Column({ space: 3 }) {
        Text(title)
          .fontSize(12)
          .fontColor(ColorConstants.TEXT_TERTIARY)
        Text(content)
          .fontSize(14)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
      }
      .alignItems(HorizontalAlign.Start)
    }
    .width('90%')
    .padding(15)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ left: '5%', right: '5%', bottom: 10 })
  }

  // 提交反馈
  private submitFeedback(): void {
    if (this.feedbackText === '') {
      this.showToast('请输入反馈内容');
      return;
    }

    const typeText = this.feedbackType === 'bug' ? 'Bug反馈' :
                    (this.feedbackType === 'suggestion' ? '功能建议' : '其他反馈');

    this.getUIContext().getPromptAction().showDialog({
      title: '提交反馈',
      message: `类型: ${typeText}\n内容: ${this.feedbackText.substring(0, 30)}...\n\n确定提交吗？`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '提交', color: '#4CAF50' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        // 这里可以实现实际的反馈提交逻辑
        this.showToast('感谢您的反馈！我们会认真处理。');
        // 清空输入
        this.feedbackText = '';
        this.contactInfo = '';
      }
    });
  }

  private showToast(message: string): void {
    this.getUIContext().getPromptAction().showToast({
      message: message,
      duration: 2000
    });
  }
}
