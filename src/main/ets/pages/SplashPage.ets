/**
 * 启动欢迎界面
 * 应用启动时的闪屏页面，展示应用Logo和欢迎信息
 */

@Entry
@Component
struct SplashPage {
  @State viewOpacity: number = 0;
  @State logoScale: number = 0.5;
  @State starRotation: number = 0;
  @State dotsOpacity: number = 0;

  // 启动动画
  aboutToAppear(): void {
    // Logo淡入和放大动画（延迟200ms开始）
    setTimeout(() => {
      this.viewOpacity = 1;
      this.logoScale = 1;
    }, 200);

    // 星星旋转动画
    this.startStarRotation();

    // 加载点动画
    setTimeout(() => {
      this.startDotsAnimation();
    }, 500);

    // 3秒后跳转到主页面
    setTimeout(() => {
      this.navigateToMain();
    }, 3000);
  }

  // 星星旋转动画
  private startStarRotation(): void {
    const rotateInterval = setInterval(() => {
      this.starRotation += 360;
    }, 1000);

    // 3秒后停止动画
    setTimeout(() => {
      clearInterval(rotateInterval);
    }, 3000);
  }

  // 加载点闪烁动画
  private startDotsAnimation(): void {
    const dotsInterval = setInterval(() => {
      this.dotsOpacity = this.dotsOpacity === 1 ? 0.3 : 1;
    }, 600);

    // 3秒后停止动画
    setTimeout(() => {
      clearInterval(dotsInterval);
    }, 3000);
  }

  // 跳转到主页面
  private navigateToMain(): void {
    // 淡出动画
    this.viewOpacity = 0;

    // 等待淡出动画完成后跳转
    setTimeout(() => {
      this.getUIContext().getRouter().replaceUrl({
        url: 'pages/KidsLearningApp'
      });
    }, 500);
  }

  build() {
    Column() {
      Column() {
        // Logo区域
        Column({ space: 20 }) {
          // 星星图标（旋转动画）
          Text('⭐')
            .fontSize(80)
            .rotate({ angle: this.starRotation })
            .animation({
              duration: 1000,
              curve: Curve.Linear
            })

          // 应用名称
          Text('儿童学习乐园')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .textShadow({ radius: 8, color: 'rgba(0,0,0,0.3)', offsetX: 2, offsetY: 2 })

          // 英文副标题
          Text('Kids Learning Paradise')
            .fontSize(14)
            .fontColor('rgba(255,255,255,0.9)')
            .letterSpacing(2)
            .margin({ top: -10 })
        }
        .opacity(this.viewOpacity)
        .scale({ x: this.logoScale, y: this.logoScale })
        .animation({
          duration: 800,
          curve: Curve.EaseOut
        })

        // 底部加载提示
        Column({ space: 10 }) {
          // 加载文字
          Text('正在加载精彩内容')
            .fontSize(14)
            .fontColor('rgba(255,255,255,0.8)')

          // 加载点动画
          Row({ space: 8 }) {
            this.LoadingDot(0)
            this.LoadingDot(100)
            this.LoadingDot(200)
          }
          .opacity(this.dotsOpacity)
          .animation({
            duration: 500,
            curve: Curve.EaseInOut
          })
        }
        .margin({ top: 80 })
        .opacity(this.viewOpacity)
        .animation({
          duration: 800,
          curve: Curve.EaseOut
        })

        // 版本信息
        Text('v1.0.0')
          .fontSize(12)
          .fontColor('rgba(255,255,255,0.6)')
          .margin({ top: 40 })
          .opacity(this.viewOpacity)
          .animation({
            duration: 800,
            curve: Curve.EaseOut
          })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .linearGradient({
        angle: 135,
        colors: [
          ['#FF6B35', 0.0],
          ['#FF8C42', 0.3],
          ['#FFB347', 0.6],
          ['#FFE5B4', 1.0]
        ]
      })
    }
    .width('100%')
    .height('100%')
  }

  // 加载点组件
  @Builder
  LoadingDot(delay: number) {
    Circle()
      .width(10)
      .height(10)
      .fill(Color.White)
  }
}
