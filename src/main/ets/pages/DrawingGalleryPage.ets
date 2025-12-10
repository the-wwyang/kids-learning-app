import { ColorConstants } from '../common/ColorConstants';
import preferences from '@ohos.data.preferences';

// 绘画路径点数据结构(与DrawingPage保持一致)
interface PathPoint {
  x: number;
  y: number;
}

// 绘画路径数据结构(与DrawingPage保持一致)
interface DrawPath {
  points: PathPoint[];
  color: string;
  lineWidth: number;
  isEraser: boolean;
}

// 作品数据接口
interface DrawingWork {
  id: string;
  timestamp: number;
  pathsData: string; // JSON字符串存储路径数据
  preview: string;   // 预览图(base64或描述)
}

// 作品管理类
class DrawingManager {
  private static instance: DrawingManager;
  private context: Context;
  private preferencesName: string = 'drawing_works';

  private constructor(context: Context) {
    this.context = context;
  }

  // 获取单例
  static getInstance(context: Context): DrawingManager {
    if (!DrawingManager.instance) {
      DrawingManager.instance = new DrawingManager(context);
    }
    return DrawingManager.instance;
  }

  // 保存作品
  async saveWork(pathsData: string): Promise<string> {
    try {
      const prefs = await preferences.getPreferences(this.context, this.preferencesName);
      const workId = Date.now().toString();
      const work: DrawingWork = {
        id: workId,
        timestamp: Date.now(),
        pathsData: pathsData,
        preview: '🎨'
      };

      // 获取现有作品列表
      const worksJson = await prefs.get('works', '[]') as string;
      const works: DrawingWork[] = JSON.parse(worksJson);
      works.push(work);

      // 保存更新后的列表
      await prefs.put('works', JSON.stringify(works));
      await prefs.flush();

      return workId;
    } catch (error) {
      console.error('保存作品失败:', error);
      return '';
    }
  }

  // 获取所有作品
  async getAllWorks(): Promise<DrawingWork[]> {
    try {
      const prefs = await preferences.getPreferences(this.context, this.preferencesName);
      const worksJson = await prefs.get('works', '[]') as string;
      const works: DrawingWork[] = JSON.parse(worksJson);
      // 按时间倒序排列
      return works.sort((a, b) => b.timestamp - a.timestamp);
    } catch (error) {
      console.error('获取作品列表失败:', error);
      return [];
    }
  }

  // 删除作品
  async deleteWork(workId: string): Promise<boolean> {
    try {
      const prefs = await preferences.getPreferences(this.context, this.preferencesName);
      const worksJson = await prefs.get('works', '[]') as string;
      let works: DrawingWork[] = JSON.parse(worksJson);

      // 过滤掉要删除的作品
      works = works.filter(work => work.id !== workId);

      // 保存更新后的列表
      await prefs.put('works', JSON.stringify(works));
      await prefs.flush();

      return true;
    } catch (error) {
      console.error('删除作品失败:', error);
      return false;
    }
  }

  // 获取单个作品
  async getWork(workId: string): Promise<DrawingWork | null> {
    try {
      const works = await this.getAllWorks();
      const work = works.find(w => w.id === workId);
      return work || null;
    } catch (error) {
      console.error('获取作品失败:', error);
      return null;
    }
  }
}

@Entry
@Component
struct DrawingGalleryPage {
  @State works: DrawingWork[] = [];
  @State isLoading: boolean = true;
  @State selectedWorkId: string = '';
  @State showDeleteDialog: boolean = false;

  private manager: DrawingManager | null = null;

  async aboutToAppear() {
    // 初始化管理器
    this.manager = DrawingManager.getInstance(getContext(this));
    await this.loadWorks();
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

        Text('🖼️ 我的作品')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text(`${this.works.length}幅`)
          .fontSize(14)
          .fontColor('#FF6B35')
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor('#FFF4E6')
          .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 15, right: 15, top: 10, bottom: 10 })
      .backgroundColor(Color.White)

      if (this.isLoading) {
        // 加载中
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color('#FF6B35')
          Text('加载中...')
            .fontSize(14)
            .fontColor(ColorConstants.TEXT_TERTIARY)
            .margin({ top: 10 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.works.length === 0) {
        // 空状态
        Column() {
          Text('🎨')
            .fontSize(80)
            .margin({ bottom: 20 })
          Text('还没有作品哦')
            .fontSize(18)
            .fontColor('#666666')
            .margin({ bottom: 10 })
          Text('快去创作你的第一幅画吧！')
            .fontSize(14)
            .fontColor(ColorConstants.TEXT_TERTIARY)
            .margin({ bottom: 30 })

          Button('开始创作')
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor('#FF6B35')
            .borderRadius(25)
            .height(50)
            .width(200)
            .onClick(() => {
              this.getUIContext().getRouter().back();
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // 作品网格
        Scroll() {
          Grid() {
            ForEach(this.works, (work: DrawingWork) => {
              GridItem() {
                this.WorkCard(work)
              }
            })
          }
          .columnsTemplate('1fr 1fr')
          .rowsGap(15)
          .columnsGap(15)
          .width('90%')
          .margin({ top: 15 })
        }
        .layoutWeight(1)
        .width('100%')
        .align(Alignment.Top)
        .scrollBar(BarState.Auto)
        .scrollBarColor('#999999')
        .scrollBarWidth(4)
        .edgeEffect(EdgeEffect.Spring)
        .friction(0.6)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 作品卡片
  @Builder
  WorkCard(work: DrawingWork) {
    Column() {
      // 作品预览区域 - 使用专门的预览组件
      Stack() {
        WorkPreviewCanvas({ workData: work.pathsData })
      }
      .width('100%')
      .height(150)
      .onClick(() => {
        this.viewWork(work);
      })

      // 作品信息
      Column() {
        Row() {
          Text(this.formatDate(work.timestamp))
            .fontSize(12)
            .fontColor('#666666')
            .layoutWeight(1)

          Text('🗑️')
            .fontSize(18)
            .onClick(() => {
              this.confirmDelete(work.id);
            })
        }
        .width('100%')
        .padding({ left: 10, right: 10, top: 8, bottom: 8 })
      }
      .width('100%')
      .backgroundColor('#F8F8F8')
      .borderRadius({ bottomLeft: 15, bottomRight: 15 })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(15)
    .shadow({ radius: 8, color: '#00000010' })
  }

  // 加载作品列表
  private async loadWorks() {
    this.isLoading = true;
    if (this.manager) {
      this.works = await this.manager.getAllWorks();
    }
    this.isLoading = false;
  }

  // 查看作品详情
  private viewWork(work: DrawingWork) {
    this.getUIContext().getPromptAction().showDialog({
      title: '作品详情',
      message: `创建时间：${this.formatDateTime(work.timestamp)}\n\n点击"返回绘画"可以基于此作品继续创作`,
      buttons: [
        { text: '删除', color: '#F44336' },
        { text: '返回绘画', color: '#4CAF50' },
        { text: '关闭', color: '#999999' }
      ]
    }).then((result) => {
      if (result.index === 0) {
        // 删除
        this.confirmDelete(work.id);
      } else if (result.index === 1) {
        // 返回绘画页面并传递作品ID
        this.getUIContext().getRouter().pushUrl({
          url: 'pages/DrawingPage',
          params: { workId: work.id }
        });
      }
    });
  }

  // 确认删除
  private confirmDelete(workId: string) {
    this.getUIContext().getPromptAction().showDialog({
      title: '确认删除',
      message: '删除后无法恢复，确定要删除这幅作品吗？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '删除', color: '#F44336' }
      ]
    }).then(async (result) => {
      if (result.index === 1) {
        await this.deleteWork(workId);
      }
    });
  }

  // 删除作品
  private async deleteWork(workId: string) {
    if (this.manager) {
      const success = await this.manager.deleteWork(workId);
      if (success) {
        this.getUIContext().getPromptAction().showToast({
          message: '作品已删除',
          duration: 1500
        });
        // 重新加载列表
        await this.loadWorks();
      } else {
        this.getUIContext().getPromptAction().showToast({
          message: '删除失败，请重试',
          duration: 1500
        });
      }
    }
  }

  // 格式化日期
  private formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    const month = date.getMonth() + 1;
    const day = date.getDate();
    return `${month}月${day}日`;
  }

  // 格式化日期时间
  private formatDateTime(timestamp: number): string {
    const date = new Date(timestamp);
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    const hour = date.getHours().toString().padStart(2, '0');
    const minute = date.getMinutes().toString().padStart(2, '0');
    return `${year}-${month}-${day} ${hour}:${minute}`;
  }
}

// 导出管理器供其他页面使用
export { DrawingManager, DrawingWork };

// 作品预览Canvas组件
@Component
struct WorkPreviewCanvas {
  @Prop workData: string; // 路径数据JSON字符串
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasWidth: number = 150;
  private canvasHeight: number = 150;

  build() {
    Canvas(this.context)
      .width(this.canvasWidth)
      .height(this.canvasHeight)
      .backgroundColor('#FFFFFF')
      .borderRadius({ topLeft: 15, topRight: 15 })
      .onReady(() => {
        this.renderWork();
      })
  }

  // 渲染作品
  private renderWork() {
    try {
      if (!this.workData) {
        return;
      }

      // 解析路径数据
      const paths: DrawPath[] = JSON.parse(this.workData);

      // 缩放比例(原画布360x450，预览150x150)
      const scaleX = this.canvasWidth / 360;
      const scaleY = this.canvasHeight / 450;
      const scale = Math.min(scaleX, scaleY);

      // 计算居中偏移
      const offsetX = (this.canvasWidth - 360 * scale) / 2;
      const offsetY = (this.canvasHeight - 450 * scale) / 2;

      // 清空背景
      this.context.fillStyle = '#F5F5F5';
      this.context.fillRect(0, 0, this.canvasWidth, this.canvasHeight);

      // 绘制白色画布区域
      this.context.fillStyle = '#FFFFFF';
      this.context.fillRect(offsetX, offsetY, 360 * scale, 450 * scale);

      // 绘制所有路径
      for (let i = 0; i < paths.length; i++) {
        const path = paths[i];
        if (path.points.length < 2) {
          continue;
        }

        this.context.beginPath();
        this.context.moveTo(
          path.points[0].x * scale + offsetX,
          path.points[0].y * scale + offsetY
        );

        for (let j = 1; j < path.points.length; j++) {
          this.context.lineTo(
            path.points[j].x * scale + offsetX,
            path.points[j].y * scale + offsetY
          );
        }

        if (path.isEraser) {
          this.context.strokeStyle = '#FFFFFF';
          this.context.lineWidth = path.lineWidth * scale * 2;
        } else {
          this.context.strokeStyle = path.color;
          this.context.lineWidth = path.lineWidth * scale;
        }

        this.context.lineCap = 'round';
        this.context.lineJoin = 'round';
        this.context.stroke();
      }
    } catch (error) {
      console.error('渲染预览失败:', error);
      // 显示错误提示
      this.context.fillStyle = '#FF6B35';
      this.context.font = '12px sans-serif';
      this.context.fillText('预览加载失败', 40, 75);
    }
  }
}
