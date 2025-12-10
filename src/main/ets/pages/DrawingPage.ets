import { DrawingManager, DrawingWork } from './DrawingGalleryPage';
import { ColorConstants } from '../common/ColorConstants';

// 绘画路径点数据结构
interface PathPoint {
  x: number;
  y: number;
}

// 绘画路径数据结构
interface DrawPath {
  points: PathPoint[];
  color: string;
  lineWidth: number;
  isEraser: boolean;
}

@Entry
@Component
struct DrawingPage {
  // 画布设置
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  // 状态管理
  @State currentColor: string = '#FF6B35';
  @State lineWidth: number = 5;
  @State isErasing: boolean = false;
  @State paths: DrawPath[] = [];
  @State currentPath: PathPoint[] = [];
  @State canvasWidth: number = 0;
  @State canvasHeight: number = 0;
  @State savedWorks: number = 0; // 已保存作品数量(从存储中加载)
  @State totalWorks: number = 10; // 目标作品数量
  @State stars: number = 0; // 本次获得的星星

  // 撤销/重做功能
  @State historyStack: DrawPath[][] = []; // 历史记录栈
  @State currentHistoryIndex: number = -1; // 当前历史记录索引
  @State canUndo: boolean = false; // 是否可以撤销
  @State canRedo: boolean = false; // 是否可以重做
  private maxHistorySize: number = 50; // 最大历史记录数量

  // 作品管理器
  private manager: DrawingManager | null = null;

  // 颜色选项
  private colors: string[] = [
    '#FF6B35', // 橙色
    '#F7931E', // 亮橙
    '#FFD700', // 金黄
    '#4CAF50', // 绿色
    '#2196F3', // 蓝色
    '#9C27B0', // 紫色
    '#E91E63', // 粉色
    '#FF5722', // 深橙
    '#333333', // 黑色
    '#FFFFFF'  // 白色
  ];

  // 画笔粗细选项
  private lineWidths: number[] = [3, 5, 8, 12];

  async aboutToAppear() {
    // 初始化画布尺寸
    this.canvasWidth = 360;
    this.canvasHeight = 450;

    // 初始化作品管理器
    this.manager = DrawingManager.getInstance(getContext(this));

    // 加载已保存作品数量
    const works = await this.manager.getAllWorks();
    this.savedWorks = works.length;

    // 检查是否需要加载已有作品进行编辑
    const params = this.getUIContext().getRouter().getParams() as Record<string, string>;
    if (params && params['workId']) {
      await this.loadWorkForEditing(params['workId']);
    }
  }

  // 加载作品进行编辑
  private async loadWorkForEditing(workId: string) {
    if (!this.manager) {
      return;
    }

    const work = await this.manager.getWork(workId);
    if (!work) {
      this.getUIContext().getPromptAction().showToast({
        message: '作品加载失败',
        duration: 1500
      });
      return;
    }

    try {
      // 解析路径数据
      this.paths = JSON.parse(work.pathsData);

      // 在下一帧渲染（确保Canvas已初始化）
      setTimeout(() => {
        this.redrawCanvas();

        // 保存初始状态到历史记录
        this.saveToHistory();

        this.getUIContext().getPromptAction().showToast({
          message: '作品已加载，可以继续编辑啦！',
          duration: 2000
        });
      }, 100);
    } catch (error) {
      console.error('加载作品失败:', error);
      this.getUIContext().getPromptAction().showToast({
        message: '作品数据解析失败',
        duration: 1500
      });
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('‹')
          .fontSize(28)
          .fontColor('#333333')
          .onClick(() => {
            this.handleBack();
          })

        Text('🎨 小小画家')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text(`${this.savedWorks}/${this.totalWorks}`)
          .fontSize(14)
          .fontColor('#FF6B35')
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor('#FFF4E6')
          .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 15, right: 15, top: 10, bottom: 10 })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          // 画布区域
          Column() {
            Canvas(this.context)
              .width('100%')
              .height(450)
              .backgroundColor(Color.White)
              .borderRadius(15)
              .onReady(() => {
                this.initCanvas();
              })
              .onTouch((event: TouchEvent) => {
                this.handleTouch(event);
              })
          }
          .width('90%')
          .padding(10)
          .backgroundColor('#F0F0F0')
          .borderRadius(20)
          .margin({ top: 15 })

          // 工具栏 - 颜色选择
          Column() {
            Row() {
              Text('画笔颜色')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ bottom: 8 })
            }
            .width('100%')

            // 颜色选择器
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.colors, (color: string, index: number) => {
                this.ColorButton(color, index)
              })
            }
            .width('100%')
          }
          .width('90%')
          .padding(15)
          .backgroundColor(Color.White)
          .borderRadius(15)
          .margin({ top: 15 })

          // 工具栏 - 画笔粗细
          Column() {
            Row() {
              Text('画笔粗细')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ bottom: 8 })
            }
            .width('100%')

            Row({ space: 10 }) {
              ForEach(this.lineWidths, (width: number) => {
                this.LineWidthButton(width)
              })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceAround)
          }
          .width('90%')
          .padding(15)
          .backgroundColor(Color.White)
          .borderRadius(15)
          .margin({ top: 15 })

          // 撤销/重做按钮
          Row({ space: 10 }) {
            Button({ type: ButtonType.Normal }) {
              Row({ space: 5 }) {
                Text('↶')
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                Text('撤销')
                  .fontSize(14)
                  .fontColor(Color.White)
              }
            }
            .backgroundColor(this.canUndo ? '#9C27B0' : ColorConstants.ICON_DISABLED)
            .borderRadius(25)
            .height(50)
            .layoutWeight(1)
            .enabled(this.canUndo)
            .onClick(() => {
              this.undo();
            })

            Button({ type: ButtonType.Normal }) {
              Row({ space: 5 }) {
                Text('↷')
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                Text('重做')
                  .fontSize(14)
                  .fontColor(Color.White)
              }
            }
            .backgroundColor(this.canRedo ? '#9C27B0' : ColorConstants.ICON_DISABLED)
            .borderRadius(25)
            .height(50)
            .layoutWeight(1)
            .enabled(this.canRedo)
            .onClick(() => {
              this.redo();
            })
          }
          .width('90%')
          .margin({ top: 15 })

          // 功能按钮
          Row({ space: 10 }) {
            Button({ type: ButtonType.Normal }) {
              Row({ space: 5 }) {
                Text(this.isErasing ? '✏️' : '🧹')
                  .fontSize(18)
                Text(this.isErasing ? '画笔' : '橡皮擦')
                  .fontSize(14)
                  .fontColor(Color.White)
              }
            }
            .backgroundColor(this.isErasing ? '#4CAF50' : '#FF9800')
            .borderRadius(25)
            .height(50)
            .layoutWeight(1)
            .onClick(() => {
              this.toggleEraser();
            })

            Button({ type: ButtonType.Normal }) {
              Row({ space: 5 }) {
                Text('🗑️')
                  .fontSize(18)
                Text('清空')
                  .fontSize(14)
                  .fontColor(Color.White)
              }
            }
            .backgroundColor('#F44336')
            .borderRadius(25)
            .height(50)
            .layoutWeight(1)
            .onClick(() => {
              this.clearCanvas();
            })

            Button({ type: ButtonType.Normal }) {
              Row({ space: 5 }) {
                Text('💾')
                  .fontSize(18)
                Text('保存')
                  .fontSize(14)
                  .fontColor(Color.White)
              }
            }
            .backgroundColor('#2196F3')
            .borderRadius(25)
            .height(50)
            .layoutWeight(1)
            .onClick(() => {
              this.saveDrawing();
            })
          }
          .width('90%')
          .margin({ top: 15, bottom: 30 })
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

  // 颜色按钮组件
  @Builder
  ColorButton(color: string, index: number) {
    Stack() {
      Circle()
        .width(40)
        .height(40)
        .fill(color)
        .border({
          width: color === '#FFFFFF' ? 1 : (this.currentColor === color && !this.isErasing ? 3 : 0),
          color: color === '#FFFFFF' ? '#DDDDDD' : '#333333'
        })

      if (this.currentColor === color && !this.isErasing) {
        Text('✓')
          .fontSize(20)
          .fontColor(color === '#FFFFFF' || color === '#FFD700' ? '#333333' : '#FFFFFF')
      }
    }
    .margin({ bottom: 8 })
    .onClick(() => {
      this.selectColor(color);
    })
  }

  // 画笔粗细按钮组件
  @Builder
  LineWidthButton(width: number) {
    Column({ space: 5 }) {
      Circle()
        .width(width * 3)
        .height(width * 3)
        .fill(this.lineWidth === width ? '#FF6B35' : ColorConstants.ICON_DISABLED)

      Text(`${width}px`)
        .fontSize(10)
        .fontColor(this.lineWidth === width ? '#FF6B35' : ColorConstants.TEXT_TERTIARY)
    }
    .padding(10)
    .backgroundColor(this.lineWidth === width ? '#FFF4E6' : '#F5F5F5')
    .borderRadius(12)
    .onClick(() => {
      this.selectLineWidth(width);
    })
  }

  // 初始化画布
  private initCanvas() {
    this.context.fillStyle = '#FFFFFF';
    this.context.fillRect(0, 0, this.canvasWidth, this.canvasHeight);
  }

  // 处理触摸事件
  private handleTouch(event: TouchEvent) {
    const touch = event.touches[0];
    const x = touch.x;
    const y = touch.y;

    switch (event.type) {
      case TouchType.Down:
        this.currentPath = [{ x, y }];
        break;

      case TouchType.Move:
        if (this.currentPath.length > 0) {
          this.currentPath.push({ x, y });
          this.drawLine(
            this.currentPath[this.currentPath.length - 2],
            { x, y }
          );
        }
        break;

      case TouchType.Up:
        if (this.currentPath.length > 0) {
          // 保存当前路径
          this.paths.push({
            points: this.currentPath.slice(),
            color: this.currentColor,
            lineWidth: this.lineWidth,
            isEraser: this.isErasing
          });
          this.currentPath = [];

          // 保存到历史记录
          this.saveToHistory();
        }
        break;
    }
  }

  // 绘制线条
  private drawLine(from: PathPoint, to: PathPoint) {
    this.context.beginPath();
    this.context.moveTo(from.x, from.y);
    this.context.lineTo(to.x, to.y);

    if (this.isErasing) {
      this.context.strokeStyle = '#FFFFFF';
      this.context.lineWidth = this.lineWidth * 2;
    } else {
      this.context.strokeStyle = this.currentColor;
      this.context.lineWidth = this.lineWidth;
    }

    this.context.lineCap = 'round';
    this.context.lineJoin = 'round';
    this.context.stroke();
  }

  // 选择颜色
  private selectColor(color: string) {
    this.currentColor = color;
    this.isErasing = false;

    this.getUIContext().getPromptAction().showToast({
      message: `已选择${this.getColorName(color)}`,
      duration: 800
    });
  }

  // 获取颜色名称
  private getColorName(color: string): string {
    const colorMap: Record<string, string> = {
      '#FF6B35': '橙色',
      '#F7931E': '亮橙色',
      '#FFD700': '金黄色',
      '#4CAF50': '绿色',
      '#2196F3': '蓝色',
      '#9C27B0': '紫色',
      '#E91E63': '粉色',
      '#FF5722': '深橙色',
      '#333333': '黑色',
      '#FFFFFF': '白色'
    };
    return colorMap[color] || '颜色';
  }

  // 选择画笔粗细
  private selectLineWidth(width: number) {
    this.lineWidth = width;

    this.getUIContext().getPromptAction().showToast({
      message: `画笔粗细: ${width}px`,
      duration: 800
    });
  }

  // 切换橡皮擦
  private toggleEraser() {
    this.isErasing = !this.isErasing;

    this.getUIContext().getPromptAction().showToast({
      message: this.isErasing ? '已切换到橡皮擦模式' : '已切换到画笔模式',
      duration: 1000
    });
  }

  // 清空画布
  private clearCanvas() {
    this.getUIContext().getPromptAction().showDialog({
      title: '确认清空',
      message: '确定要清空整个画布吗？此操作无法撤销哦～',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: '#F44336' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        // 清空画布
        this.paths = [];
        this.currentPath = [];
        this.context.fillStyle = '#FFFFFF';
        this.context.fillRect(0, 0, this.canvasWidth, this.canvasHeight);

        // 重置历史记录
        this.historyStack = [];
        this.currentHistoryIndex = -1;
        this.updateUndoRedoState();

        this.getUIContext().getPromptAction().showToast({
          message: '画布已清空，开始新的创作吧！',
          duration: 1500
        });
      }
    });
  }

  // 保存绘画
  private async saveDrawing() {
    // 检查画布是否为空
    if (this.paths.length === 0) {
      this.getUIContext().getPromptAction().showToast({
        message: '画布是空的哦，先画点什么吧～',
        duration: 1500
      });
      return;
    }

    // 将路径数据转换为JSON字符串
    const pathsJson = JSON.stringify(this.paths);

    // 保存作品到本地存储
    if (this.manager) {
      const workId = await this.manager.saveWork(pathsJson);

      if (workId) {
        // 保存成功
        this.savedWorks++;
        this.stars += 5;

        // 显示成功提示
        this.getUIContext().getPromptAction().showDialog({
          title: '🎉 作品已保存！',
          message: `太棒了！你已经完成了 ${this.savedWorks} 幅作品！\n获得 5 颗星星 ⭐`,
          buttons: [
            { text: '继续创作', color: '#4CAF50' },
            { text: '查看作品', color: '#2196F3' }
          ]
        }).then((result) => {
          if (result.index === 0) {
            // 继续创作 - 清空画布
            this.clearCanvasForNew();
          } else {
            // 查看作品 - 跳转到作品展示页面
            this.getUIContext().getRouter().pushUrl({ url: 'pages/DrawingGalleryPage' });
          }
        });

        // 检查是否完成目标
        if (this.savedWorks >= this.totalWorks) {
          setTimeout(() => {
            this.showAchievement();
          }, 1000);
        }
      } else {
        // 保存失败
        this.getUIContext().getPromptAction().showToast({
          message: '保存失败，请重试',
          duration: 1500
        });
      }
    }
  }

  // 清空画布开始新创作
  private clearCanvasForNew() {
    this.paths = [];
    this.currentPath = [];
    this.context.fillStyle = '#FFFFFF';
    this.context.fillRect(0, 0, this.canvasWidth, this.canvasHeight);

    // 重置历史记录
    this.historyStack = [];
    this.currentHistoryIndex = -1;
    this.updateUndoRedoState();
  }

  // 显示成就提示
  private showAchievement() {
    this.getUIContext().getPromptAction().showDialog({
      title: '🏆 恭喜解锁成就！',
      message: '你已经完成了 10 幅作品，获得"小画家"徽章！',
      buttons: [
        { text: '太棒了！', color: '#FF6B35' }
      ]
    });
  }

  // ========== 撤销/重做功能 ==========

  // 保存到历史记录
  private saveToHistory() {
    // 如果当前不是在历史记录的末尾，需要清除后面的记录
    if (this.currentHistoryIndex < this.historyStack.length - 1) {
      this.historyStack = this.historyStack.slice(0, this.currentHistoryIndex + 1);
    }

    // 深拷贝当前路径数组
    const pathsCopy = this.paths.map((path): DrawPath => ({
      points: path.points.slice(),
      color: path.color,
      lineWidth: path.lineWidth,
      isEraser: path.isEraser
    }));

    // 添加到历史记录
    this.historyStack.push(pathsCopy);

    // 限制历史记录数量
    if (this.historyStack.length > this.maxHistorySize) {
      this.historyStack.shift();
    } else {
      this.currentHistoryIndex++;
    }

    // 更新按钮状态
    this.updateUndoRedoState();
  }

  // 撤销
  private undo() {
    if (!this.canUndo) {
      return;
    }

    this.currentHistoryIndex--;

    if (this.currentHistoryIndex >= 0) {
      // 恢复到上一个状态
      const historicalPaths = this.historyStack[this.currentHistoryIndex];
      this.paths = historicalPaths.map((path): DrawPath => ({
        points: path.points.slice(),
        color: path.color,
        lineWidth: path.lineWidth,
        isEraser: path.isEraser
      }));
    } else {
      // 回到空白画布
      this.paths = [];
    }

    // 重绘画布
    this.redrawCanvas();

    // 更新按钮状态
    this.updateUndoRedoState();
  }

  // 重做
  private redo() {
    if (!this.canRedo) {
      return;
    }

    this.currentHistoryIndex++;
    const historicalPaths = this.historyStack[this.currentHistoryIndex];

    this.paths = historicalPaths.map((path): DrawPath => ({
      points: path.points.slice(),
      color: path.color,
      lineWidth: path.lineWidth,
      isEraser: path.isEraser
    }));

    // 重绘画布
    this.redrawCanvas();

    // 更新按钮状态
    this.updateUndoRedoState();
  }

  // 重绘整个画布
  private redrawCanvas() {
    // 清空画布
    this.context.fillStyle = '#FFFFFF';
    this.context.fillRect(0, 0, this.canvasWidth, this.canvasHeight);

    // 重绘所有路径
    for (let i = 0; i < this.paths.length; i++) {
      const path = this.paths[i];
      if (path.points.length < 2) {
        continue;
      }

      this.context.beginPath();
      this.context.moveTo(path.points[0].x, path.points[0].y);

      for (let j = 1; j < path.points.length; j++) {
        this.context.lineTo(path.points[j].x, path.points[j].y);
      }

      if (path.isEraser) {
        this.context.strokeStyle = '#FFFFFF';
        this.context.lineWidth = path.lineWidth * 2;
      } else {
        this.context.strokeStyle = path.color;
        this.context.lineWidth = path.lineWidth;
      }

      this.context.lineCap = 'round';
      this.context.lineJoin = 'round';
      this.context.stroke();
    }
  }

  // 更新撤销/重做按钮状态
  private updateUndoRedoState() {
    this.canUndo = this.currentHistoryIndex >= 0;
    this.canRedo = this.currentHistoryIndex < this.historyStack.length - 1;
  }

  // ========== 撤销/重做功能结束 ==========

  // 返回处理
  private handleBack() {
    if (this.paths.length > 0) {
      this.getUIContext().getPromptAction().showDialog({
        title: '确认返回',
        message: '当前作品未保存，确定要返回吗？',
        buttons: [
          { text: '取消', color: '#999999' },
          { text: '返回', color: '#FF6B35' }
        ]
      }).then((result) => {
        if (result.index === 1) {
          this.getUIContext().getRouter().back();
        }
      });
    } else {
      this.getUIContext().getRouter().back();
    }
  }
}
