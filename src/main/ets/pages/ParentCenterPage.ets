import { ColorConstants } from '../common/ColorConstants';
// 家长中心页面
import { userService } from '../common/UserService';

@Entry
@Component
struct ParentCenterPage {
  @State studyTimeLimit: number = 60;
  @State restReminder: boolean = true;
  @State contentFilter: boolean = true;
  @State dailyReport: boolean = true;
  @State password: string = '';

  // 退出登录方法
  async handleLogout(): Promise<void> {
    // 显示确认对话框
    this.getUIContext().getPromptAction().showDialog({
      title: '退出登录',
      message: '确定要退出当前账号吗?',
      buttons: [
        {
          text: '取消',
          color: '#999999'
        },
        {
          text: '确定',
          color: '#FF6B35'
        }
      ]
    }).then(async (data) => {
      if (data.index === 1) {
        // 清除登录状态
        await userService.clearLoginState();

        // 显示提示
        this.getUIContext().getPromptAction().showToast({
          message: '已退出登录',
          duration: 1500
        });

        // 延迟跳转到主页面,确保Toast显示完整
        setTimeout(() => {
          try {
            // 清空路由栈并跳转到主应用页面
            this.getUIContext().getRouter().clear();
            this.getUIContext().getRouter().pushUrl({
              url: 'pages/KidsLearningApp'
            });
          } catch (error) {
            console.error('退出登录跳转失败: ' + JSON.stringify(error));
          }
        }, 500);
      }
    }).catch((error: Error) => {
      console.error('对话框显示失败: ' + JSON.stringify(error));
    });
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

        Text('家长中心')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('🔒')
          .fontSize(20)
      }
      .width('100%')
      .padding({ left: 15, right: 15, top: 10, bottom: 10 })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          // 孩子学习概况
          Column() {
            Text('📊 本周学习概况')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ bottom: 15 })

            Row() {
              this.StatCard('320', '学习时长(分钟)', '#FF6B35')
              this.StatCard('7', '连续天数', '#4CAF50')
              this.StatCard('24', '完成课程', '#2196F3')
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .width('90%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(15)
          .margin({ top: 15 })

          // 时间管理
          Column() {
            Text('⏰ 时间管理')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ bottom: 15 })

            Row() {
              Text('每日学习时长限制')
                .fontSize(14)
                .fontColor('#333333')
              Blank()
              Text(`${this.studyTimeLimit} 分钟`)
                .fontSize(14)
                .fontColor('#FF6B35')
            }
            .width('100%')
            .margin({ bottom: 10 })

            Slider({
              value: this.studyTimeLimit,
              min: 15,
              max: 120,
              step: 15
            })
              .width('100%')
              .blockColor('#FF6B35')
              .trackColor('#E0E0E0')
              .selectedColor('#FF6B35')
              .onChange((value: number) => {
                this.studyTimeLimit = value;
              })

            Row() {
              Text('休息提醒')
                .fontSize(14)
                .fontColor('#333333')
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.restReminder })
                .selectedColor('#FF6B35')
                .onChange((isOn: boolean) => {
                  this.restReminder = isOn;
                  this.getUIContext().getPromptAction().showToast({
                    message: isOn ? '已开启休息提醒' : '已关闭休息提醒',
                    duration: 1000
                  });
                })
            }
            .width('100%')
            .margin({ top: 15 })
          }
          .width('90%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(15)
          .margin({ top: 15 })

          // 内容安全
          Column() {
            Text('🛡️ 内容安全')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ bottom: 15 })

            Row() {
              Text('内容过滤')
                .fontSize(14)
                .fontColor('#333333')
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.contentFilter })
                .selectedColor('#4CAF50')
                .onChange((isOn: boolean) => {
                  this.contentFilter = isOn;
                })
            }
            .width('100%')

            Text('过滤不适合儿童的内容')
              .fontSize(12)
              .fontColor(ColorConstants.TEXT_TERTIARY)
              .width('100%')
              .margin({ top: 5 })
          }
          .width('90%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(15)
          .margin({ top: 15 })

          // 通知设置
          Column() {
            Text('🔔 通知设置')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ bottom: 15 })

            Row() {
              Text('每日学习报告')
                .fontSize(14)
                .fontColor('#333333')
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.dailyReport })
                .selectedColor('#2196F3')
                .onChange((isOn: boolean) => {
                  this.dailyReport = isOn;
                })
            }
            .width('100%')

            Text('每天晚上8点发送学习报告')
              .fontSize(12)
              .fontColor(ColorConstants.TEXT_TERTIARY)
              .width('100%')
              .margin({ top: 5 })
          }
          .width('90%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(15)
          .margin({ top: 15 })

          // 功能列表
          Column() {
            this.SettingRow('修改密码', '🔑', '设置家长密码')
            Divider().margin({ left: 40 })
            this.SettingRow('设备管理', '📱', '管理登录设备')
            Divider().margin({ left: 40 })
            this.SettingRow('数据导出', '📤', '导出学习记录')
            Divider().margin({ left: 40 })
            this.SettingRow('联系客服', '💬', '获取帮助支持')
          }
          .width('90%')
          .padding(10)
          .backgroundColor(Color.White)
          .borderRadius(15)
          .margin({ top: 15, bottom: 30 })

          // 退出登录按钮
          Button('退出登录', { type: ButtonType.Capsule })
            .width('90%')
            .height(50)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .backgroundColor('#FF6B35')
            .margin({ top: 15, bottom: 30 })
            .onClick(() => {
              this.handleLogout();
            })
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

  @Builder
  StatCard(value: string, label: string, color: string) {
    Column({ space: 5 }) {
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      Text(label)
        .fontSize(10)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
    }
    .width(100)
    .padding(10)
    .backgroundColor('#F5F5F5')
    .borderRadius(10)
  }

  @Builder
  SettingRow(title: string, icon: string, subtitle: string) {
    Row() {
      Text(icon)
        .fontSize(20)
        .margin({ right: 12 })

      Column({ space: 3 }) {
        Text(title)
          .fontSize(14)
          .fontColor('#333333')
        Text(subtitle)
          .fontSize(11)
          .fontColor(ColorConstants.TEXT_TERTIARY)
      }
      .alignItems(HorizontalAlign.Start)

      Blank()
      Text('›')
        .fontSize(20)
        .fontColor(ColorConstants.ICON_DISABLED)
    }
    .width('100%')
    .padding(12)
    .onClick(() => {
      this.getUIContext().getPromptAction().showToast({
        message: `打开${title}`,
        duration: 1000
      });
    })
  }
}
