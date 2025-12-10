/**
 * 答案验证服务
 * 负责验证用户答案的正确性和生成反馈信息
 * 实现业务逻辑与UI的分离
 */
import { QuestionType, Difficulty } from './QuestionGenerator';
import { MathPageStrings } from '../common/MathPageStrings';

/**
 * 答题反馈接口
 */
export interface AnswerFeedback {
  /** 是否正确 */
  isCorrect: boolean;
  /** 反馈消息 */
  message: string;
  /** 获得的分数 */
  points: number;
}

/**
 * 答案验证器
 */
export class AnswerValidator {
  /**
   * 验证答案是否正确
   * @param userAnswer 用户输入的答案
   * @param correctAnswer 正确答案
   * @param questionType 题目类型
   * @returns 是否正确
   */
  static validate(
    userAnswer: string,
    correctAnswer: number | string,
    questionType: QuestionType
  ): boolean {
    if (!userAnswer || userAnswer === '') {
      return false;
    }

    // 比较题直接比较字符串
    if (questionType === QuestionType.COMPARISON) {
      return userAnswer === correctAnswer;
    }

    // 其他题型比较数值
    const userNum = parseInt(userAnswer);
    if (isNaN(userNum)) {
      return false;
    }

    return userNum === correctAnswer;
  }

  /**
   * 获取答题反馈信息
   * @param isCorrect 是否答对
   * @param difficulty 难度等级
   * @returns 反馈信息对象
   */
  static getFeedback(isCorrect: boolean, difficulty: Difficulty): AnswerFeedback {
    if (!isCorrect) {
      return {
        isCorrect: false,
        message: '再想想哦！',
        points: 0
      };
    }

    const points = AnswerValidator.calculatePoints(difficulty);
    return {
      isCorrect: true,
      message: MathPageStrings.getScoreGained(points),
      points: points
    };
  }

  /**
   * 根据难度计算得分
   * @param difficulty 难度等级
   * @returns 分数
   */
  static calculatePoints(difficulty: Difficulty): number {
    const pointsMap: Record<Difficulty, number> = {
      [Difficulty.EASY]: 10,
      [Difficulty.MEDIUM]: 20,
      [Difficulty.HARD]: 30
    };
    return pointsMap[difficulty];
  }

  /**
   * 检查是否应该给予鼓励
   * @param consecutiveCorrect 连续答对次数
   * @returns 是否应该鼓励
   */
  static shouldEncourage(consecutiveCorrect: number): boolean {
    // 每连续答对3题给予鼓励
    return consecutiveCorrect > 0 && consecutiveCorrect % 3 === 0;
  }

  /**
   * 获取鼓励消息
   * @param consecutiveCorrect 连续答对次数
   * @returns 鼓励消息
   */
  static getEncouragement(consecutiveCorrect: number): string {
    const encouragements = [
      '太棒了！继续加油！',
      '你真聪明！',
      '做得很好！',
      '你是数学小天才！',
      '继续保持！'
    ];

    // 根据连续答对次数返回不同的鼓励
    const index = Math.floor((consecutiveCorrect / 3) - 1) % encouragements.length;
    return encouragements[index];
  }

  /**
   * 判断答案输入是否有效
   * @param answer 答案字符串
   * @param questionType 题目类型
   * @returns 是否有效
   */
  static isValidInput(answer: string, questionType: QuestionType): boolean {
    if (!answer || answer === '') {
      return false;
    }

    // 比较题只接受比较符号
    if (questionType === QuestionType.COMPARISON) {
      return answer === '>' || answer === '=' || answer === '<';
    }

    // 其他题型只接受数字
    return /^\d+$/.test(answer);
  }

  /**
   * 获取输入提示
   * @param questionType 题目类型
   * @returns 提示文本
   */
  static getInputHint(questionType: QuestionType): string {
    if (questionType === QuestionType.COMPARISON) {
      return '请选择 >、= 或 <';
    }
    return '请输入数字答案';
  }
}
