/**
 * 数学题目生成器服务
 * 负责生成各种类型的数学题目
 * 实现业务逻辑与UI的分离
 */
import { ArrayUtils } from '../utils/ArrayUtils';
import { MathPageStrings } from '../common/MathPageStrings';

/**
 * 难度等级枚举
 */
export enum Difficulty {
  EASY = 'easy',
  MEDIUM = 'medium',
  HARD = 'hard'
}

/**
 * 题型枚举
 */
export enum QuestionType {
  CALCULATION = 'calculation',    // 计算题
  COMPARISON = 'comparison',      // 大小比较
  FILL_BLANK = 'fill_blank',      // 填空题
  COUNT = 'count'                 // 数数题
}

/**
 * 数学问题接口
 */
export interface MathQuestion {
  type: QuestionType;
  question: string;
  answer: number | string;
  options?: string[];
  num1?: number;
  num2?: number;
  operator?: string;
}

/**
 * 计算题配置接口
 */
interface CalculationConfig {
  maxNum: number;
  operators: string[];
}

/**
 * 数学题目生成器
 */
export class QuestionGenerator {
  /**
   * 根据题型和难度生成题目
   * @param type 题目类型
   * @param difficulty 难度等级
   * @returns 生成的题目对象
   */
  static generate(type: QuestionType, difficulty: Difficulty): MathQuestion {
    switch (type) {
      case QuestionType.CALCULATION:
        return QuestionGenerator.generateCalculation(difficulty);
      case QuestionType.COMPARISON:
        return QuestionGenerator.generateComparison(difficulty);
      case QuestionType.FILL_BLANK:
        return QuestionGenerator.generateFillBlank(difficulty);
      case QuestionType.COUNT:
        return QuestionGenerator.generateCount(difficulty);
      default:
        return QuestionGenerator.generateCalculation(difficulty);
    }
  }

  /**
   * 生成计算题
   * @param difficulty 难度等级
   * @returns 计算题对象
   */
  static generateCalculation(difficulty: Difficulty): MathQuestion {
    const config = QuestionGenerator.getCalculationConfig(difficulty);
    const operator = ArrayUtils.randomPick(config.operators)!;
    let num1 = Math.floor(Math.random() * config.maxNum) + 1;
    let num2 = Math.floor(Math.random() * config.maxNum) + 1;
    let answer = 0;

    switch (operator) {
      case '+':
        answer = num1 + num2;
        break;
      case '-':
        // 确保结果为正数
        if (num1 < num2) {
          const temp = num1;
          num1 = num2;
          num2 = temp;
        }
        answer = num1 - num2;
        break;
      case '×':
        // 乘法题限制在九九乘法表范围
        num1 = Math.floor(Math.random() * 12) + 1;
        num2 = Math.floor(Math.random() * 12) + 1;
        answer = num1 * num2;
        break;
      case '÷':
        // 除法题确保能整除
        num2 = Math.floor(Math.random() * 10) + 1;
        answer = Math.floor(Math.random() * 10) + 1;
        num1 = num2 * answer;
        break;
    }

    return {
      type: QuestionType.CALCULATION,
      question: `${num1} ${operator} ${num2} = ?`,
      answer: answer,
      num1: num1,
      num2: num2,
      operator: operator
    };
  }

  /**
   * 生成比较题
   * @param difficulty 难度等级
   * @returns 比较题对象
   */
  static generateComparison(difficulty: Difficulty): MathQuestion {
    const maxNum = QuestionGenerator.getComparisonMaxNum(difficulty);
    const num1 = Math.floor(Math.random() * maxNum) + 1;
    const num2 = Math.floor(Math.random() * maxNum) + 1;

    let answer = '=';
    if (num1 > num2) answer = '>';
    else if (num1 < num2) answer = '<';

    return {
      type: QuestionType.COMPARISON,
      question: `${num1}  ○  ${num2}`,
      answer: answer,
      num1: num1,
      num2: num2
    };
  }

  /**
   * 生成填空题
   * @param difficulty 难度等级
   * @returns 填空题对象
   */
  static generateFillBlank(difficulty: Difficulty): MathQuestion {
    const maxNum = QuestionGenerator.getFillBlankMaxNum(difficulty);
    const answer = Math.floor(Math.random() * maxNum) + 1;
    const num2 = Math.floor(Math.random() * maxNum) + 1;
    const sum = answer + num2;

    return {
      type: QuestionType.FILL_BLANK,
      question: `( ? ) + ${num2} = ${sum}`,
      answer: answer
    };
  }

  /**
   * 生成数数题
   * @param difficulty 难度等级
   * @returns 数数题对象
   */
  static generateCount(difficulty: Difficulty): MathQuestion {
    const maxCount = QuestionGenerator.getCountMaxNum(difficulty);
    const answer = Math.floor(Math.random() * maxCount) + 1;

    return {
      type: QuestionType.COUNT,
      question: MathPageStrings.COUNT_QUESTION,
      answer: answer
    };
  }

  // ========== 私有辅助方法 ==========

  /**
   * 获取计算题配置
   * @param difficulty 难度等级
   * @returns 配置对象
   */
  private static getCalculationConfig(difficulty: Difficulty): CalculationConfig {
    const configs: Record<Difficulty, CalculationConfig> = {
      [Difficulty.EASY]: { maxNum: 10, operators: ['+', '-'] },
      [Difficulty.MEDIUM]: { maxNum: 50, operators: ['+', '-', '×'] },
      [Difficulty.HARD]: { maxNum: 100, operators: ['+', '-', '×', '÷'] }
    };
    return configs[difficulty];
  }

  /**
   * 获取比较题最大数值
   * @param difficulty 难度等级
   * @returns 最大数值
   */
  private static getComparisonMaxNum(difficulty: Difficulty): number {
    const maxNums: Record<Difficulty, number> = {
      [Difficulty.EASY]: 20,
      [Difficulty.MEDIUM]: 50,
      [Difficulty.HARD]: 100
    };
    return maxNums[difficulty];
  }

  /**
   * 获取填空题最大数值
   * @param difficulty 难度等级
   * @returns 最大数值
   */
  private static getFillBlankMaxNum(difficulty: Difficulty): number {
    const maxNums: Record<Difficulty, number> = {
      [Difficulty.EASY]: 10,
      [Difficulty.MEDIUM]: 30,
      [Difficulty.HARD]: 50
    };
    return maxNums[difficulty];
  }

  /**
   * 获取数数题最大数量
   * @param difficulty 难度等级
   * @returns 最大数量
   */
  private static getCountMaxNum(difficulty: Difficulty): number {
    const maxCounts: Record<Difficulty, number> = {
      [Difficulty.EASY]: 10,
      [Difficulty.MEDIUM]: 15,
      [Difficulty.HARD]: 20
    };
    return maxCounts[difficulty];
  }
}
