/**
 * 动画工具类
 * 提供常用的动画配置和效果
 */

/**
 * 动画曲线类型
 */
export enum AnimationCurve {
  LINEAR = 'linear',
  EASE = 'ease',
  EASE_IN = 'ease-in',
  EASE_OUT = 'ease-out',
  EASE_IN_OUT = 'ease-in-out',
  SPRING = 'spring',
  BOUNCE = 'bounce'
}

/**
 * 动画配置接口
 */
export interface AnimationConfig {
  /** 动画时长（毫秒） */
  duration: number;
  /** 动画曲线 */
  curve: AnimationCurve;
  /** 延迟时间（毫秒） */
  delay?: number;
  /** 迭代次数 */
  iterations?: number;
  /** 播放模式 */
  playMode?: 'normal' | 'reverse' | 'alternate';
}

/**
 * 动画工具类
 */
export class AnimationUtils {
  // ========== 预设动画配置 ==========

  /** 快速动画（200ms） */
  static readonly FAST: AnimationConfig = {
    duration: 200,
    curve: AnimationCurve.EASE_OUT
  };

  /** 标准动画（300ms） */
  static readonly NORMAL: AnimationConfig = {
    duration: 300,
    curve: AnimationCurve.EASE_IN_OUT
  };

  /** 慢速动画（500ms） */
  static readonly SLOW: AnimationConfig = {
    duration: 500,
    curve: AnimationCurve.EASE_IN_OUT
  };

  /** 弹簧动画 */
  static readonly SPRING: AnimationConfig = {
    duration: 400,
    curve: AnimationCurve.SPRING
  };

  /** 弹跳动画 */
  static readonly BOUNCE: AnimationConfig = {
    duration: 600,
    curve: AnimationCurve.BOUNCE
  };

  // ========== 特效动画配置 ==========

  /**
   * 淡入动画配置
   */
  static readonly FADE_IN: AnimationConfig = {
    duration: 300,
    curve: AnimationCurve.EASE_IN
  };

  /**
   * 淡出动画配置
   */
  static readonly FADE_OUT: AnimationConfig = {
    duration: 300,
    curve: AnimationCurve.EASE_OUT
  };

  /**
   * 缩放进入动画配置
   */
  static readonly SCALE_IN: AnimationConfig = {
    duration: 300,
    curve: AnimationCurve.SPRING
  };

  /**
   * 缩放退出动画配置
   */
  static readonly SCALE_OUT: AnimationConfig = {
    duration: 200,
    curve: AnimationCurve.EASE_IN
  };

  /**
   * 滑入动画配置
   */
  static readonly SLIDE_IN: AnimationConfig = {
    duration: 300,
    curve: AnimationCurve.EASE_OUT
  };

  /**
   * 滑出动画配置
   */
  static readonly SLIDE_OUT: AnimationConfig = {
    duration: 200,
    curve: AnimationCurve.EASE_IN
  };

  /**
   * 旋转动画配置
   */
  static readonly ROTATE: AnimationConfig = {
    duration: 400,
    curve: AnimationCurve.LINEAR
  };

  /**
   * 摇晃动画配置
   */
  static readonly SHAKE: AnimationConfig = {
    duration: 500,
    curve: AnimationCurve.LINEAR,
    iterations: 3,
    playMode: 'alternate'
  };

  /**
   * 脉冲动画配置（答对时使用）
   */
  static readonly PULSE: AnimationConfig = {
    duration: 600,
    curve: AnimationCurve.EASE_IN_OUT,
    iterations: 2,
    playMode: 'alternate'
  };

  /**
   * 星星闪烁动画配置
   */
  static readonly STAR_TWINKLE: AnimationConfig = {
    duration: 800,
    curve: AnimationCurve.EASE_IN_OUT,
    iterations: -1, // 无限循环
    playMode: 'alternate'
  };

  // ========== 辅助方法 ==========

  /**
   * 创建自定义动画配置
   * @param duration 时长（毫秒）
   * @param curve 曲线类型
   * @param options 其他选项
   * @returns 动画配置
   */
  static createConfig(
    duration: number,
    curve: AnimationCurve = AnimationCurve.EASE_IN_OUT,
    options?: {
      delay?: number;
      iterations?: number;
      playMode?: 'normal' | 'reverse' | 'alternate';
    }
  ): AnimationConfig {
    return {
      duration,
      curve,
      ...options
    };
  }

  /**
   * 获取延迟动画配置
   * @param baseConfig 基础配置
   * @param delay 延迟时间（毫秒）
   * @returns 带延迟的动画配置
   */
  static withDelay(baseConfig: AnimationConfig, delay: number): AnimationConfig {
    return {
      ...baseConfig,
      delay
    };
  }

  /**
   * 获取循环动画配置
   * @param baseConfig 基础配置
   * @param iterations 循环次数（-1 表示无限循环）
   * @returns 循环动画配置
   */
  static withIterations(baseConfig: AnimationConfig, iterations: number): AnimationConfig {
    return {
      ...baseConfig,
      iterations
    };
  }

  /**
   * 计算阶梯延迟（用于列表项依次动画）
   * @param index 元素索引
   * @param stepDelay 每步延迟时间（毫秒）
   * @returns 延迟时间
   */
  static calculateStaggerDelay(index: number, stepDelay: number = 50): number {
    return index * stepDelay;
  }

  /**
   * 生成随机延迟（用于粒子效果等）
   * @param minDelay 最小延迟（毫秒）
   * @param maxDelay 最大延迟（毫秒）
   * @returns 随机延迟时间
   */
  static randomDelay(minDelay: number = 0, maxDelay: number = 300): number {
    return Math.floor(Math.random() * (maxDelay - minDelay + 1)) + minDelay;
  }
}

/**
 * 答题反馈动画配置
 */
export class FeedbackAnimations {
  /**
   * 答对动画序列
   * 包含：缩放 -> 脉冲 -> 恢复
   */
  static readonly CORRECT_SEQUENCE = {
    initial: {
      scale: { x: 1.2, y: 1.2 },
      duration: 200,
      curve: AnimationCurve.SPRING
    },
    pulse: {
      scale: { x: 1.1, y: 1.1 },
      duration: 300,
      curve: AnimationCurve.EASE_IN_OUT,
      iterations: 2
    },
    restore: {
      scale: { x: 1, y: 1 },
      duration: 200,
      curve: AnimationCurve.EASE_OUT
    }
  };

  /**
   * 答错动画序列
   * 包含：摇晃 -> 恢复
   */
  static readonly WRONG_SEQUENCE = {
    shake: {
      translateX: [-10, 10, -10, 10, 0],
      duration: 400,
      curve: AnimationCurve.LINEAR
    }
  };

  /**
   * 星星奖励动画
   */
  static readonly STAR_REWARD = {
    appear: {
      scale: { x: 0, y: 0 },
      opacity: 0,
      duration: 0
    },
    popup: {
      scale: { x: 1.5, y: 1.5 },
      opacity: 1,
      duration: 300,
      curve: AnimationCurve.SPRING
    },
    settle: {
      scale: { x: 1, y: 1 },
      duration: 200,
      curve: AnimationCurve.EASE_OUT
    }
  };
}

/**
 * 页面转场动画配置
 */
export class TransitionAnimations {
  /**
   * 淡入淡出转场
   */
  static readonly FADE = {
    enter: {
      opacity: 0,
      duration: 300
    },
    exit: {
      opacity: 1,
      duration: 300
    }
  };

  /**
   * 滑动转场（从右到左）
   */
  static readonly SLIDE_LEFT = {
    enter: {
      translateX: '100%',
      duration: 300,
      curve: AnimationCurve.EASE_OUT
    },
    exit: {
      translateX: '-100%',
      duration: 300,
      curve: AnimationCurve.EASE_IN
    }
  };

  /**
   * 缩放转场
   */
  static readonly SCALE = {
    enter: {
      scale: { x: 0.8, y: 0.8 },
      opacity: 0,
      duration: 300,
      curve: AnimationCurve.SPRING
    },
    exit: {
      scale: { x: 1.2, y: 1.2 },
      opacity: 0,
      duration: 300,
      curve: AnimationCurve.EASE_IN
    }
  };
}

/**
 * 数字计数动画工具
 */
export class CounterAnimation {
  /**
   * 计算数字动画的中间值
   * @param start 起始值
   * @param end 结束值
   * @param progress 进度 (0-1)
   * @returns 当前值
   */
  static interpolate(start: number, end: number, progress: number): number {
    return Math.round(start + (end - start) * progress);
  }

  /**
   * 缓动函数 - 慢进快出
   * @param t 进度 (0-1)
   * @returns 缓动后的进度
   */
  static easeInQuad(t: number): number {
    return t * t;
  }

  /**
   * 缓动函数 - 快进慢出
   * @param t 进度 (0-1)
   * @returns 缓动后的进度
   */
  static easeOutQuad(t: number): number {
    return t * (2 - t);
  }

  /**
   * 缓动函数 - 慢进慢出
   * @param t 进度 (0-1)
   * @returns 缓动后的进度
   */
  static easeInOutQuad(t: number): number {
    return t < 0.5 ? 2 * t * t : -1 + (4 - 2 * t) * t;
  }
}
