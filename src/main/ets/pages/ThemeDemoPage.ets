import { ColorConstants } from '../common/ColorConstants';
// 主题演示页面 - 展示主题颜色的使用
import { themeManager, ThemeConfig } from '../common/ThemeManager';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct ThemeDemoPage {
  @State primaryColor: string = '#FF6B35';
  @State secondaryColor: string = '#FFE5B4';
  @State themeName: string = '活力橙';

  async aboutToAppear(): Promise<void> {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    await themeManager.init(context);

    // 加载当前主题颜色
    this.loadThemeColors();
  }

  // 加载主题颜色
  private loadThemeColors(): void {
    const theme: ThemeConfig = themeManager.getCurrentTheme();
    this.primaryColor = theme.primaryColor;
    this.secondaryColor = theme.secondaryColor;
    this.themeName = theme.name;
  }

  build() {
    Column() {
      // 顶部导航栏 - 使用主题色
      Row() {
        Text('‹')
          .fontSize(28)
          .fontColor('#333333')
          .onClick(() => {
            this.getUIContext().getRouter().back();
          })

        Text('主题演示')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('🎨')
          .fontSize(20)
          .onClick(() => {
            this.getUIContext().getRouter().pushUrl({ url: 'pages/ThemePage' });
          })
      }
      .width('100%')
      .padding({ left: 15, right: 15, top: 10, bottom: 10 })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          // 当前主题信息
          Column() {
            Text(`当前主题: ${this.themeName}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .width('100%')
              .margin({ bottom: 10 })

            Row() {
              Column() {
                Text('主色')
                  .fontSize(12)
                  .fontColor(ColorConstants.TEXT_TERTIARY)
                  .margin({ bottom: 5 })
                Row()
                  .width(60)
                  .height(60)
                  .backgroundColor(this.primaryColor)
                  .borderRadius(8)
                Text(this.primaryColor)
                  .fontSize(10)
                  .fontColor('#666666')
                  .margin({ top: 5 })
              }

              Column() {
                Text('辅色')
                  .fontSize(12)
                  .fontColor(ColorConstants.TEXT_TERTIARY)
                  .margin({ bottom: 5 })
                Row()
                  .width(60)
                  .height(60)
                  .backgroundColor(this.secondaryColor)
                  .borderRadius(8)
                Text(this.secondaryColor)
                  .fontSize(10)
                  .fontColor('#666666')
                  .margin({ top: 5 })
              }
              .margin({ left: 30 })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .margin({ top: 10 })
          }
          .width('90%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(15)
          .margin({ top: 20 })

          // 按钮示例
          Text('🔘 按钮组件')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .width('90%')
            .margin({ top: 30, bottom: 15 })

          Column({ space: 15 }) {
            Button('主色按钮')
              .width('80%')
              .height(50)
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor(this.primaryColor)
              .borderRadius(25)

            Button('辅色按钮')
              .width('80%')
              .height(50)
              .fontSize(16)
              .fontColor(this.primaryColor)
              .backgroundColor(this.secondaryColor)
              .borderRadius(25)

            Button('描边按钮')
              .width('80%')
              .height(50)
              .fontSize(16)
              .fontColor(this.primaryColor)
              .backgroundColor(Color.White)
              .borderRadius(25)
              .border({ width: 2, color: this.primaryColor })
          }
          .width('90%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(15)

          // 卡片示例
          Text('📇 卡片组件')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .width('90%')
            .margin({ top: 30, bottom: 15 })

          Column() {
            Row() {
              Text('⭐')
                .fontSize(30)
              Column({ space: 5 }) {
                Text('学习进度')
                  .fontSize(14)
                  .fontColor('#333333')
                Text('完成3节课程')
                  .fontSize(12)
                  .fontColor('#666666')
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 15 })
              .layoutWeight(1)
            }
            .width('100%')

            Progress({ value: 3, total: 10, type: ProgressType.Linear })
              .width('100%')
              .height(8)
              .color(this.primaryColor)
              .backgroundColor('#E0E0E0')
              .margin({ top: 15 })

            Text('30% 完成')
              .fontSize(12)
              .fontColor(this.primaryColor)
              .fontWeight(FontWeight.Bold)
              .width('100%')
              .textAlign(TextAlign.End)
              .margin({ top: 5 })
          }
          .width('90%')
          .padding(20)
          .backgroundColor(this.secondaryColor)
          .borderRadius(15)

          // 标签示例
          Text('🏷️ 标签组件')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .width('90%')
            .margin({ top: 30, bottom: 15 })

          Row({ space: 10 }) {
            Text('Lv.5')
              .fontSize(12)
              .fontColor(Color.White)
              .backgroundColor(this.primaryColor)
              .padding({ left: 12, right: 12, top: 5, bottom: 5 })
              .borderRadius(12)

            Text('⭐ 156')
              .fontSize(12)
              .fontColor(this.primaryColor)
              .backgroundColor(this.secondaryColor)
              .padding({ left: 12, right: 12, top: 5, bottom: 5 })
              .borderRadius(12)

            Text('连续7天')
              .fontSize(12)
              .fontColor(this.primaryColor)
              .backgroundColor(Color.White)
              .border({ width: 1, color: this.primaryColor })
              .padding({ left: 12, right: 12, top: 5, bottom: 5 })
              .borderRadius(12)
          }
          .width('90%')

          // 切换主题按钮
          Button('更换主题 →')
            .width('90%')
            .height(50)
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor(this.primaryColor)
            .borderRadius(25)
            .margin({ top: 40, bottom: 30 })
            .onClick(() => {
              this.getUIContext().getRouter().pushUrl({ url: 'pages/ThemePage' });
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
}
