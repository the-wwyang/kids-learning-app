import { ColorConstants } from '../common/ColorConstants';
/**
 * 虚拟滚动列表组件
 * 用于优化大数据列表的渲染性能
 * 只渲染可见区域的项目,减少内存占用和渲染开销
 */

/**
 * 虚拟列表项接口
 */
export interface VirtualListItem {
  id: string | number;
  height?: number;  // 可选的固定高度
}

/**
 * 虚拟列表配置
 */
export interface VirtualListConfig {
  itemHeight: number;           // 每项的高度(像素)
  overscanCount?: number;       // 额外渲染的项数(默认2)
  enableCache?: boolean;        // 是否启用缓存(默认true)
}

/**
 * 虚拟滚动列表组件
 *
 * 使用示例:
 * VirtualList({
 *   data: this.myDataList,
 *   itemHeight: 80,
 *   renderItem: (item: MyData, index: number) => this.MyItemBuilder(item, index)
 * })
 */
@Component
export struct VirtualList<T extends VirtualListItem> {
  // 数据源
  @Link data: T[];

  // 每项高度
  itemHeight: number = 80;

  // 额外渲染数量
  overscanCount: number = 2;

  // 是否启用缓存
  enableCache: boolean = true;

  // 渲染函数
  @BuilderParam renderItem: (item: T, index: number) => void;

  // 内部状态
  @State private scrollOffset: number = 0;
  @State private visibleStartIndex: number = 0;
  @State private visibleEndIndex: number = 10;
  @State private containerHeight: number = 600;

  // 缓存的渲染结果
  private renderCache: Map<string | number, object> = new Map();

  build() {
    Scroll() {
      Column() {
        // 顶部占位
        if (this.visibleStartIndex > 0) {
          Blank()
            .height(this.visibleStartIndex * this.itemHeight)
        }

        // 可见项
        ForEach(
          this.getVisibleItems(),
          (item: T, index: number) => {
            Column() {
              this.renderItem(item, this.visibleStartIndex + index)
            }
            .height(this.itemHeight)
          },
          (item: T) => `virtual-item-${item.id}`
        )

        // 底部占位
        if (this.visibleEndIndex < this.data.length) {
          Blank()
            .height((this.data.length - this.visibleEndIndex) * this.itemHeight)
        }
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
    .scrollBarColor('#999999')
    .scrollBarWidth(4)
    .edgeEffect(EdgeEffect.Spring)
    .friction(0.6)
    .onScroll((xOffset: number, yOffset: number) => {
      this.handleScroll(yOffset);
    })
    .onAreaChange((oldValue: Area, newValue: Area) => {
      this.containerHeight = Number(newValue.height);
      this.updateVisibleRange();
    })
  }

  /**
   * 处理滚动事件
   */
  private handleScroll(yOffset: number): void {
    this.scrollOffset += yOffset;
    this.updateVisibleRange();
  }

  /**
   * 更新可见范围
   */
  private updateVisibleRange(): void {
    const scrollTop = Math.max(0, this.scrollOffset);

    // 计算可见的起始和结束索引
    const startIndex = Math.max(0, Math.floor(scrollTop / this.itemHeight) - this.overscanCount);
    const visibleCount = Math.ceil(this.containerHeight / this.itemHeight);
    const endIndex = Math.min(
      this.data.length,
      startIndex + visibleCount + this.overscanCount * 2
    );

    // 只在范围变化时更新状态
    if (startIndex !== this.visibleStartIndex || endIndex !== this.visibleEndIndex) {
      this.visibleStartIndex = startIndex;
      this.visibleEndIndex = endIndex;
    }
  }

  /**
   * 获取当前可见的项
   */
  private getVisibleItems(): T[] {
    return this.data.slice(this.visibleStartIndex, this.visibleEndIndex);
  }

  /**
   * 滚动到指定索引
   */
  public scrollToIndex(index: number): void {
    if (index >= 0 && index < this.data.length) {
      this.scrollOffset = index * this.itemHeight;
      this.updateVisibleRange();
    }
  }

  /**
   * 滚动到顶部
   */
  public scrollToTop(): void {
    this.scrollToIndex(0);
  }

  /**
   * 滚动到底部
   */
  public scrollToBottom(): void {
    this.scrollToIndex(this.data.length - 1);
  }
}

/**
 * 简化版虚拟列表(固定高度)
 * 适用于所有项高度相同的场景
 */
@Component
export struct SimpleVirtualList<T extends VirtualListItem> {
  @Link data: T[];
  itemHeight: number = 80;
  @BuilderParam renderItem: (item: T, index: number) => void;

  @State private visibleRange: { start: number, end: number } = { start: 0, end: 10 };
  private scroller: Scroller = new Scroller();

  build() {
    List({ scroller: this.scroller }) {
      // 顶部占位
      if (this.visibleRange.start > 0) {
        ListItem() {
          Blank()
        }
        .height(this.visibleRange.start * this.itemHeight)
      }

      // 可见项
      ForEach(
        this.data.slice(this.visibleRange.start, this.visibleRange.end),
        (item: T, index: number) => {
          ListItem() {
            this.renderItem(item, this.visibleRange.start + index)
          }
          .height(this.itemHeight)
        },
        (item: T) => `simple-virtual-${item.id}`
      )

      // 底部占位
      if (this.visibleRange.end < this.data.length) {
        ListItem() {
          Blank()
        }
        .height((this.data.length - this.visibleRange.end) * this.itemHeight)
      }
    }
    .width('100%')
    .height('100%')
    .cachedCount(3)  // 缓存屏幕外3个项
    .onScrollIndex((start: number, end: number) => {
      // 扩展可见范围(预加载)
      this.visibleRange = {
        start: Math.max(0, start - 2),
        end: Math.min(this.data.length, end + 2)
      };
    })
  }
}

/**
 * 瀑布流虚拟列表
 * 适用于不同高度的项(如图片画廊)
 */
@Component
export struct WaterfallVirtualList<T extends VirtualListItem> {
  @Link data: T[];
  columnsCount: number = 2;  // 列数
  columnGap: number = 10;    // 列间距
  rowGap: number = 10;       // 行间距

  @BuilderParam renderItem: (item: T, index: number) => void;

  build() {
    WaterFlow() {
      ForEach(this.data, (item: T, index: number) => {
        FlowItem() {
          this.renderItem(item, index)
        }
      }, (item: T) => `waterfall-${item.id}`)
    }
    .columnsTemplate('1fr '.repeat(this.columnsCount))
    .columnsGap(this.columnGap)
    .rowsGap(this.rowGap)
    .width('100%')
    .height('100%')
    .cachedCount(6)  // 缓存更多项以优化瀑布流
  }
}

/**
 * 分页虚拟列表
 * 自动加载更多数据
 */
@Component
export struct PaginatedVirtualList<T extends VirtualListItem> {
  @Link data: T[];
  itemHeight: number = 80;
  hasMore: boolean = true;
  isLoading: boolean = false;

  // 加载更多的回调
  onLoadMore?: () => Promise<void>;

  @BuilderParam renderItem: (item: T, index: number) => void;

  private scroller: Scroller = new Scroller();

  build() {
    Column() {
      List({ scroller: this.scroller }) {
        ForEach(this.data, (item: T, index: number) => {
          ListItem() {
            this.renderItem(item, index)
          }
          .height(this.itemHeight)
        }, (item: T) => `paginated-${item.id}`)

        // 加载更多提示
        if (this.hasMore) {
          ListItem() {
            Row() {
              if (this.isLoading) {
                LoadingProgress()
                  .width(24)
                  .height(24)
                  .margin({ right: 8 })
                Text('加载中...')
                  .fontSize(14)
                  .fontColor(ColorConstants.TEXT_TERTIARY)
              } else {
                Text('上拉加载更多')
                  .fontSize(14)
                  .fontColor(ColorConstants.TEXT_TERTIARY)
              }
            }
            .width('100%')
            .height(60)
            .justifyContent(FlexAlign.Center)
          }
        }
      }
      .width('100%')
      .height('100%')
      .cachedCount(3)
      .onReachEnd(() => {
        this.loadMore();
      })
    }
  }

  /**
   * 加载更多数据
   */
  private async loadMore(): Promise<void> {
    if (this.isLoading || !this.hasMore) return;

    this.isLoading = true;

    try {
      if (this.onLoadMore) {
        await this.onLoadMore();
      }
    } catch (error) {
      console.error('PaginatedVirtualList: 加载更多失败', JSON.stringify(error));
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 滚动到顶部
   */
  public scrollToTop(): void {
    this.scroller.scrollToIndex(0);
  }
}
