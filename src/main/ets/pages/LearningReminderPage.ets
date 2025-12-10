import { ColorConstants } from '../common/ColorConstants';
// 学习提醒页面
@Entry
@Component
struct LearningReminderPage {
  @State reminderEnabled: boolean = false;
  @State reminderTime: string = '19:00';
  @State reminderDays: boolean[] = [true, true, true, true, true, true, true]; // 周一到周日
  @State reminderSound: boolean = true;
  @State reminderVibration: boolean = true;

  private dayNames: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

  build() {
    Scroll() {
      Column() {
        // 顶部导航栏
        Row() {
          Text('‹')
            .fontSize(28)
            .fontColor('#333333')
            .onClick(() => {
              this.getUIContext().getRouter().back();
            })

          Text('学习提醒')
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

        // 提醒总开关
        Row() {
          Column({ space: 5 }) {
            Text('开启每日提醒')
              .fontSize(16)
              .fontColor('#333333')
              .fontWeight(FontWeight.Bold)
            Text('养成每天学习的好习惯')
              .fontSize(12)
              .fontColor(ColorConstants.TEXT_TERTIARY)
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Toggle({ type: ToggleType.Switch, isOn: this.reminderEnabled })
            .selectedColor('#4CAF50')
            .onChange((value: boolean) => {
              this.reminderEnabled = value;
              this.showToast(value ? '已开启学习提醒' : '已关闭学习提醒');
            })
        }
        .width('90%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .margin({ top: 20, bottom: 20 })

        // 提醒时间设置
        if (this.reminderEnabled) {
          Text('⏰ 提醒时间')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#666666')
            .width('90%')
            .margin({ bottom: 10 })

          Row() {
            Text('每日提醒时间')
              .fontSize(14)
              .fontColor('#333333')
            Blank()
            Text(this.reminderTime)
              .fontSize(16)
              .fontColor('#FF6B35')
              .fontWeight(FontWeight.Bold)
            Text('  →')
              .fontSize(20)
              .fontColor(ColorConstants.ICON_DISABLED)
          }
          .width('90%')
          .padding(15)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ bottom: 20 })
          .onClick(() => {
            this.selectTime();
          })

          // 重复日期选择
          Text('📅 重复日期')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#666666')
            .width('90%')
            .margin({ bottom: 10 })

          Column() {
            ForEach(this.dayNames, (day: string, index: number) => {
              Column() {
                this.DayToggleRow(day, this.reminderDays[index], (value: boolean) => {
                  this.reminderDays[index] = value;
                })
                if (index < this.dayNames.length - 1) {
                  Divider().margin({ left: 15, right: 15 })
                }
              }
            })

            Divider().margin({ left: 15, right: 15 })

            // 快捷选择
            Row({ space: 10 }) {
              Button('每天')
                .fontSize(12)
                .height(30)
                .onClick(() => {
                  this.setAllDays(true);
                })
              Button('工作日')
                .fontSize(12)
                .height(30)
                .onClick(() => {
                  this.setWorkDays();
                })
              Button('周末')
                .fontSize(12)
                .height(30)
                .onClick(() => {
                  this.setWeekends();
                })
              Button('清除')
                .fontSize(12)
                .height(30)
                .onClick(() => {
                  this.setAllDays(false);
                })
            }
            .width('100%')
            .padding(15)
            .justifyContent(FlexAlign.SpaceAround)
          }
          .width('90%')
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ bottom: 20 })

          // 提醒方式
          Text('🔔 提醒方式')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#666666')
            .width('90%')
            .margin({ bottom: 10 })

          Column() {
            Row() {
              Text('声音提示')
                .fontSize(14)
                .fontColor('#333333')
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.reminderSound })
                .selectedColor('#4CAF50')
                .onChange((value: boolean) => {
                  this.reminderSound = value;
                })
            }
            .width('100%')
            .padding(15)

            Divider().margin({ left: 15, right: 15 })

            Row() {
              Text('震动反馈')
                .fontSize(14)
                .fontColor('#333333')
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.reminderVibration })
                .selectedColor('#4CAF50')
                .onChange((value: boolean) => {
                  this.reminderVibration = value;
                })
            }
            .width('100%')
            .padding(15)
          }
          .width('90%')
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ bottom: 20 })

          // 提示信息
          Column() {
            Text('💡 温馨提示')
              .fontSize(14)
              .fontColor('#FF6B35')
              .fontWeight(FontWeight.Bold)
              .width('100%')
              .margin({ bottom: 8 })
            Text('• 每天坚持学习15-30分钟效果最佳\n• 建议在固定时间学习，培养好习惯\n• 学习后记得休息，保护视力')
              .fontSize(12)
              .fontColor('#666666')
              .lineHeight(20)
          }
          .width('90%')
          .padding(15)
          .backgroundColor('#FFF9E6')
          .borderRadius(12)
          .margin({ bottom: 20 })

          // 保存按钮
          Button('保存设置')
            .width('90%')
            .height(50)
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor('#4CAF50')
            .borderRadius(25)
            .margin({ bottom: 30 })
            .onClick(() => {
              this.saveReminder();
            })
        }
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

  @Builder
  DayToggleRow(day: string, isOn: boolean, onChange: (value: boolean) => void) {
    Row() {
      Text(day)
        .fontSize(14)
        .fontColor('#333333')
      Blank()
      Toggle({ type: ToggleType.Checkbox, isOn: isOn })
        .selectedColor('#4CAF50')
        .onChange((value: boolean) => {
          onChange(value);
        })
    }
    .width('100%')
    .padding(15)
  }

  // 选择时间
  private selectTime(): void {
    // 这里可以实现时间选择器
    this.showToast('时间选择功能开发中...');
  }

  // 设置所有天
  private setAllDays(value: boolean): void {
    for (let i = 0; i < this.reminderDays.length; i++) {
      this.reminderDays[i] = value;
    }
    this.showToast(value ? '已选择每天' : '已清除选择');
  }

  // 设置工作日
  private setWorkDays(): void {
    for (let i = 0; i < this.reminderDays.length; i++) {
      this.reminderDays[i] = i < 5; // 周一到周五
    }
    this.showToast('已选择工作日');
  }

  // 设置周末
  private setWeekends(): void {
    for (let i = 0; i < this.reminderDays.length; i++) {
      this.reminderDays[i] = i >= 5; // 周六周日
    }
    this.showToast('已选择周末');
  }

  // 保存提醒设置
  private saveReminder(): void {
    const selectedDays = this.dayNames.filter((day, index) => this.reminderDays[index]);

    if (selectedDays.length === 0) {
      this.showToast('请至少选择一天');
      return;
    }

    this.getUIContext().getPromptAction().showDialog({
      title: '保存提醒设置',
      message: `提醒时间: ${this.reminderTime}\n提醒日期: ${selectedDays.join('、')}\n声音: ${this.reminderSound ? '开' : '关'}\n震动: ${this.reminderVibration ? '开' : '关'}`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '保存', color: '#4CAF50' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        // 这里可以保存提醒设置
        this.showToast('提醒设置已保存');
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
