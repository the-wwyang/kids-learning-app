import { ColorConstants } from '../common/ColorConstants';
// 主题皮肤页面
import { themeManager, ThemeConfig } from '../common/ThemeManager';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct ThemePage {
  @State currentThemeId: string = 'default';
  @State themes: ThemeConfig[] = [];

  async aboutToAppear(): Promise<void> {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    await themeManager.init(context);

    // 加载主题列表
    this.themes = themeManager.getAllThemes();

    // 获取当前主题
    this.currentThemeId = themeManager.getCurrentTheme().id;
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

        Text('主题皮肤')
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

      Scroll() {
        Column() {
          Text('🎨 选择你喜欢的主题')
            .fontSize(16)
            .fontColor('#666666')
            .width('90%')
            .margin({ top: 20, bottom: 20 })
            .textAlign(TextAlign.Center)

          // 主题列表
          ForEach(this.themes, (theme: ThemeConfig) => {
            this.ThemeCard(theme)
          })

          // 提示信息
          Column() {
            Text('💡 温馨提示')
              .fontSize(14)
              .fontColor('#FF6B35')
              .fontWeight(FontWeight.Bold)
              .width('100%')
              .margin({ bottom: 8 })
            Text('• 切换主题会立即生效\n• 主题只影响界面颜色，不影响功能\n• 可以随时更换你喜欢的主题')
              .fontSize(12)
              .fontColor('#666666')
              .lineHeight(20)
          }
          .width('90%')
          .padding(15)
          .backgroundColor('#FFF9E6')
          .borderRadius(12)
          .margin({ top: 20, bottom: 20 })

          // 预览主题效果按钮
          Button('🎨 预览主题效果')
            .width('90%')
            .height(50)
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor('#4CAF50')
            .borderRadius(25)
            .margin({ bottom: 30 })
            .onClick(() => {
              this.getUIContext().getRouter().pushUrl({ url: 'pages/ThemeDemoPage' });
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
  ThemeCard(theme: ThemeConfig) {
    Row() {
      // 主题预览
      Column() {
        Text(theme.emoji)
          .fontSize(40)
      }
      .width(80)
      .height(80)
      .backgroundColor(theme.secondaryColor)
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)

      // 主题信息
      Column({ space: 5 }) {
        Text(theme.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        Text(theme.description)
          .fontSize(12)
          .fontColor('#666666')

        // 颜色预览
        Row({ space: 8 }) {
          Text('主色')
            .fontSize(10)
            .fontColor(ColorConstants.TEXT_TERTIARY)
          Row()
            .width(30)
            .height(20)
            .backgroundColor(theme.primaryColor)
            .borderRadius(4)
          Text('辅色')
            .fontSize(10)
            .fontColor(ColorConstants.TEXT_TERTIARY)
            .margin({ left: 8 })
          Row()
            .width(30)
            .height(20)
            .backgroundColor(theme.secondaryColor)
            .borderRadius(4)
        }
        .margin({ top: 5 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 15 })

      // 选中标记
      if (this.currentThemeId === theme.id) {
        Text('✓')
          .fontSize(24)
          .fontColor('#4CAF50')
          .fontWeight(FontWeight.Bold)
      } else {
        Text('')
          .width(24)
      }
    }
    .width('90%')
    .padding(15)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ left: '5%', right: '5%', bottom: 15 })
    .border({
      width: this.currentThemeId === theme.id ? 2 : 0,
      color: '#4CAF50'
    })
    .onClick(() => {
      this.selectTheme(theme);
    })
  }

  // 选择主题
  private selectTheme(theme: ThemeConfig): void {
    this.getUIContext().getPromptAction().showDialog({
      title: '切换主题',
      message: `确定要切换到「${theme.name}」主题吗？`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: theme.primaryColor }
      ]
    }).then(async (result) => {
      if (result.index === 1) {
        // 切换主题
        const success = await themeManager.setTheme(theme.id);
        if (success) {
          this.currentThemeId = theme.id;
          this.showToast(`已切换到${theme.name}主题`);

          // 提示需要重启应用才能完全生效
          setTimeout(() => {
            this.getUIContext().getPromptAction().showDialog({
              title: '主题已更换',
              message: '部分颜色将在重新进入页面后生效',
              buttons: [{ text: '知道了', color: '#4CAF50' }]
            });
          }, 1500);
        } else {
          this.showToast('主题切换失败，请重试');
        }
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
