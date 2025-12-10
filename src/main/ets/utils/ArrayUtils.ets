/**
 * 数组工具类
 * 提供常用的数组操作方法
 */
export class ArrayUtils {
  /**
   * 创建指定长度的数字数组 [0, 1, 2, ..., length-1]
   * @param length 数组长度
   * @returns 数字数组，如果长度小于0则返回空数组
   * @example
   * ArrayUtils.createNumberArray(5) // [0, 1, 2, 3, 4]
   */
  static createNumberArray(length: number): number[] {
    if (length < 0) {
      return [];
    }
    const result: number[] = [];
    for (let i = 0; i < length; i++) {
      result.push(i);
    }
    return result;
  }

  /**
   * 创建指定范围的数字数组 [start, start+1, ..., end-1]
   * @param start 起始值(包含)
   * @param end 结束值(不包含)
   * @returns 数字数组，如果 start >= end 则返回空数组
   * @example
   * ArrayUtils.createRangeArray(2, 6) // [2, 3, 4, 5]
   */
  static createRangeArray(start: number, end: number): number[] {
    if (start >= end) {
      return [];
    }
    const result: number[] = [];
    for (let i = start; i < end; i++) {
      result.push(i);
    }
    return result;
  }

  /**
   * 打乱数组顺序(Fisher-Yates 洗牌算法)
   * @param array 原数组(不会被修改)
   * @returns 打乱顺序后的新数组
   * @example
   * ArrayUtils.shuffle([1, 2, 3, 4, 5]) // [3, 1, 5, 2, 4] (随机顺序)
   */
  static shuffle<T>(array: T[]): T[] {
    const result = [...array];
    for (let i = result.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const temp = result[i];
      result[i] = result[j];
      result[j] = temp;
    }
    return result;
  }

  /**
   * 从数组中随机选择一个元素
   * @param array 原数组
   * @returns 随机选中的元素，如果数组为空则返回 undefined
   * @example
   * ArrayUtils.randomPick([1, 2, 3]) // 2 (随机返回一个)
   */
  static randomPick<T>(array: T[]): T | undefined {
    if (array.length === 0) {
      return undefined;
    }
    const randomIndex = Math.floor(Math.random() * array.length);
    return array[randomIndex];
  }

  /**
   * 从数组中随机选择 n 个不重复的元素
   * @param array 原数组
   * @param count 要选择的元素数量
   * @returns 随机选中的元素数组
   * @example
   * ArrayUtils.randomPickMultiple([1, 2, 3, 4, 5], 3) // [2, 5, 1] (随机返回3个)
   */
  static randomPickMultiple<T>(array: T[], count: number): T[] {
    if (count <= 0 || array.length === 0) {
      return [];
    }
    const actualCount = Math.min(count, array.length);
    const shuffled = ArrayUtils.shuffle(array);
    return shuffled.slice(0, actualCount);
  }

  /**
   * 将数组分块
   * @param array 原数组
   * @param chunkSize 每块的大小
   * @returns 分块后的二维数组
   * @example
   * ArrayUtils.chunk([1, 2, 3, 4, 5], 2) // [[1, 2], [3, 4], [5]]
   */
  static chunk<T>(array: T[], chunkSize: number): T[][] {
    if (chunkSize <= 0) {
      return [];
    }
    const result: T[][] = [];
    for (let i = 0; i < array.length; i += chunkSize) {
      result.push(array.slice(i, i + chunkSize));
    }
    return result;
  }
}
