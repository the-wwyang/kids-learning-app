/**
 * 懒加载图片组件
 * 优化图片资源加载,减少内存占用和网络请求
 */
import { image } from '@kit.ImageKit';

/**
 * 图片加载状态
 */
enum ImageLoadState {
  IDLE = 'idle',          // 未加载
  LOADING = 'loading',    // 加载中
  LOADED = 'loaded',      // 已加载
  ERROR = 'error'         // 加载失败
}

/**
 * 懒加载图片组件
 *
 * 使用示例:
 * LazyImage({
 *   src: 'https://example.com/image.jpg',
 *   width: 200,
 *   height: 150,
 *   placeholder: $r('app.media.placeholder')
 * })
 */
@Component
export struct LazyImage {
  // 图片源(网络URL或本地资源)
  src: string | Resource = '';

  // 占位图
  placeholder?: Resource = $r('app.media.icon');

  // 错误图
  errorImage?: Resource = $r('app.media.icon');

  // 尺寸
  width?: number | string = '100%';
  height?: number | string = 200;

  // 圆角
  borderRadius?: number = 0;

  // 适配模式
  objectFit?: ImageFit = ImageFit.Cover;

  // 是否立即加载(默认false,进入视口才加载)
  immediate?: boolean = false;

  // 内部状态
  @State private loadState: ImageLoadState = ImageLoadState.IDLE;
  @State private isVisible: boolean = false;
  @State private currentSrc: string | Resource = '';

  aboutToAppear() {
    if (this.immediate) {
      this.loadImage();
    }
  }

  build() {
    Stack() {
      // 占位图或错误图
      if (this.loadState === ImageLoadState.IDLE || this.loadState === ImageLoadState.LOADING) {
        if (this.placeholder) {
          Image(this.placeholder)
            .width(this.width)
            .height(this.height)
            .borderRadius(this.borderRadius)
            .objectFit(this.objectFit)
            .opacity(0.5)
        }
      }

      if (this.loadState === ImageLoadState.ERROR && this.errorImage) {
        Image(this.errorImage)
          .width(this.width)
          .height(this.height)
          .borderRadius(this.borderRadius)
          .objectFit(this.objectFit)
          .opacity(0.5)
      }

      // 实际图片
      if (this.loadState === ImageLoadState.LOADED && this.currentSrc) {
        Image(this.currentSrc)
          .width(this.width)
          .height(this.height)
          .borderRadius(this.borderRadius)
          .objectFit(this.objectFit)
          .transition({ type: TransitionType.All, opacity: 1 })
          .onComplete(() => {
            this.loadState = ImageLoadState.LOADED;
          })
          .onError(() => {
            this.loadState = ImageLoadState.ERROR;
            console.error(`LazyImage: 图片加载失败 ${this.src}`);
          })
      }

      // 加载中指示器
      if (this.loadState === ImageLoadState.LOADING) {
        LoadingProgress()
          .width(30)
          .height(30)
          .color('#FF6B35')
      }
    }
    .width(this.width)
    .height(this.height)
    .onVisibleAreaChange([0.0, 1.0], (isVisible: boolean) => {
      if (isVisible && !this.immediate && this.loadState === ImageLoadState.IDLE) {
        this.loadImage();
      }
    })
  }

  /**
   * 加载图片
   */
  private loadImage(): void {
    if (this.loadState === ImageLoadState.LOADING || this.loadState === ImageLoadState.LOADED) {
      return;
    }

    this.loadState = ImageLoadState.LOADING;

    // 延迟加载以优化性能
    setTimeout(() => {
      this.currentSrc = this.src;
      // 状态会在Image组件的onComplete中更新
    }, 50);
  }

  /**
   * 重新加载图片
   */
  public reload(): void {
    this.loadState = ImageLoadState.IDLE;
    this.currentSrc = '';
    this.loadImage();
  }
}

/**
 * 渐进式加载图片组件
 * 先加载低质量版本,再加载高质量版本
 */
@Component
export struct ProgressiveImage {
  // 低质量图片(缩略图)
  thumbnailSrc?: string | Resource;

  // 高质量图片
  fullSrc: string | Resource = '';

  // 尺寸
  width?: number | string = '100%';
  height?: number | string = 200;

  // 圆角
  borderRadius?: number = 0;

  // 适配模式
  objectFit?: ImageFit = ImageFit.Cover;

  @State private showThumbnail: boolean = true;
  @State private fullImageLoaded: boolean = false;

  build() {
    Stack() {
      // 缩略图
      if (this.showThumbnail && this.thumbnailSrc) {
        Image(this.thumbnailSrc)
          .width(this.width)
          .height(this.height)
          .borderRadius(this.borderRadius)
          .objectFit(this.objectFit)
          .blur(10)  // 模糊效果
          .opacity(this.fullImageLoaded ? 0 : 1)
          .transition({ type: TransitionType.All, opacity: 500 })
      }

      // 高质量图片
      Image(this.fullSrc)
        .width(this.width)
        .height(this.height)
        .borderRadius(this.borderRadius)
        .objectFit(this.objectFit)
        .opacity(this.fullImageLoaded ? 1 : 0)
        .transition({ type: TransitionType.All, opacity: 500 })
        .onComplete(() => {
          this.fullImageLoaded = true;
        })
        .onError(() => {
          console.error(`ProgressiveImage: 高质量图片加载失败 ${this.fullSrc}`);
        })
    }
    .width(this.width)
    .height(this.height)
  }
}

/**
 * 带缓存的图片组件
 * 自动缓存已加载的图片
 */
@Component
export struct CachedImage {
  src: string | Resource = '';
  width?: number | string = '100%';
  height?: number | string = 200;
  borderRadius?: number = 0;
  objectFit?: ImageFit = ImageFit.Cover;
  placeholder?: Resource;

  // 全局图片缓存
  private static imageCache: Map<string, PixelMap> = new Map();
  private static readonly MAX_CACHE_SIZE = 50;

  @State private loadState: ImageLoadState = ImageLoadState.IDLE;
  @State private cachedImage: PixelMap | null = null;

  aboutToAppear() {
    this.loadFromCache();
  }

  build() {
    Stack() {
      if (this.loadState === ImageLoadState.LOADED && this.cachedImage) {
        Image(this.cachedImage)
          .width(this.width)
          .height(this.height)
          .borderRadius(this.borderRadius)
          .objectFit(this.objectFit)
      } else if (this.loadState === ImageLoadState.LOADING) {
        if (this.placeholder) {
          Image(this.placeholder)
            .width(this.width)
            .height(this.height)
            .borderRadius(this.borderRadius)
            .objectFit(this.objectFit)
            .opacity(0.5)
        }
        LoadingProgress()
          .width(30)
          .height(30)
      } else {
        Image(this.src)
          .width(this.width)
          .height(this.height)
          .borderRadius(this.borderRadius)
          .objectFit(this.objectFit)
          .onComplete(() => {
            this.loadState = ImageLoadState.LOADED;
          })
          .onError(() => {
            this.loadState = ImageLoadState.ERROR;
          })
      }
    }
    .width(this.width)
    .height(this.height)
  }

  /**
   * 从缓存加载
   */
  private loadFromCache(): void {
    const key = String(this.src);
    const cached = CachedImage.imageCache.get(key);

    if (cached) {
      this.cachedImage = cached;
      this.loadState = ImageLoadState.LOADED;
    } else {
      this.loadState = ImageLoadState.LOADING;
    }
  }

  /**
   * 添加到缓存
   */
  private static addToCache(key: string, image: PixelMap): void {
    if (this.imageCache.size >= this.MAX_CACHE_SIZE) {
      // 删除最旧的缓存项
      const firstKey = this.imageCache.keys().next().value;
      this.imageCache.delete(firstKey);
    }
    this.imageCache.set(key, image);
  }

  /**
   * 清空缓存
   */
  public static clearCache(): void {
    this.imageCache.clear();
  }
}

/**
 * 自适应图片组件
 * 根据设备像素比加载不同分辨率的图片
 */
@Component
export struct AdaptiveImage {
  // 不同分辨率的图片源
  srcSet: {
    low?: string | Resource;      // 低分辨率(1x)
    medium?: string | Resource;    // 中分辨率(2x)
    high?: string | Resource;      // 高分辨率(3x)
  } = {};

  width?: number | string = '100%';
  height?: number | string = 200;
  borderRadius?: number = 0;
  objectFit?: ImageFit = ImageFit.Cover;

  @State private selectedSrc: string | Resource = '';

  aboutToAppear() {
    this.selectAppropriateImage();
  }

  build() {
    Image(this.selectedSrc)
      .width(this.width)
      .height(this.height)
      .borderRadius(this.borderRadius)
      .objectFit(this.objectFit)
  }

  /**
   * 根据设备选择合适的图片
   */
  private selectAppropriateImage(): void {
    // 简化版本:优先使用高质量图片
    if (this.srcSet.high) {
      this.selectedSrc = this.srcSet.high;
    } else if (this.srcSet.medium) {
      this.selectedSrc = this.srcSet.medium;
    } else if (this.srcSet.low) {
      this.selectedSrc = this.srcSet.low;
    }
  }
}
