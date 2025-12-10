// 增强版数学学习页面 - 包含多种题型
import { appStorage } from '../storage/AppStorageManager';
import { achievementManager } from '../storage/AchievementManager';
import { ScoreConfig } from '../common/Constants';
import { learningService } from '../services/LearningService';
import { scoreService } from '../services/ScoreService';
import { MathPageStyles } from '../common/MathPageStyles';
import { MathPageStrings } from '../common/MathPageStrings';
import { ArrayUtils } from '../utils/ArrayUtils';
import { QuestionGenerator, QuestionType, Difficulty, MathQuestion } from '../services/QuestionGenerator';
import { AnswerValidator } from '../services/AnswerValidator';

/**
 * 选项配置接口
 */
interface SelectOption {
  label: string;
  value: string;
  color: string;
}

@Entry
@Component
struct MathPage {
  @State currentQuestion: MathQuestion = this.generateQuestion();
  @State userAnswer: string = '';
  @State score: number = 0;
  @State totalQuestions: number = 0;
  @State correctCount: number = 0;
  @State difficulty: Difficulty = Difficulty.EASY;
  @State questionType: QuestionType = QuestionType.CALCULATION;
  @State showResult: boolean = false;
  @State isCorrect: boolean = false;
  @State sessionCorrectCount: number = 0;


  // ========== 配置常量 ==========
  private readonly DIFFICULTY_OPTIONS: SelectOption[] = [
    { label: MathPageStrings.DIFFICULTY_EASY, value: Difficulty.EASY, color: MathPageStyles.COLOR_SUCCESS },
    { label: MathPageStrings.DIFFICULTY_MEDIUM, value: Difficulty.MEDIUM, color: MathPageStyles.COLOR_WARNING },
    { label: MathPageStrings.DIFFICULTY_HARD, value: Difficulty.HARD, color: MathPageStyles.COLOR_ERROR }
  ];

  private readonly QUESTION_TYPE_OPTIONS: SelectOption[] = [
    { label: MathPageStrings.TYPE_CALCULATION, value: QuestionType.CALCULATION, color: MathPageStyles.COLOR_PRIMARY },
    { label: MathPageStrings.TYPE_COMPARISON, value: QuestionType.COMPARISON, color: MathPageStyles.COLOR_PURPLE },
    { label: MathPageStrings.TYPE_FILL_BLANK, value: QuestionType.FILL_BLANK, color: MathPageStyles.COLOR_DEEP_ORANGE },
    { label: MathPageStrings.TYPE_COUNT, value: QuestionType.COUNT, color: MathPageStyles.COLOR_CYAN }
  ];

  async aboutToAppear() {
    this.generateQuestion();
    await this.loadProgress();
  }

  private async loadProgress() {
    const progress = await appStorage.getLearningProgress('数学');
    if (progress) {
      this.totalQuestions = progress.completedLessons;
    }
  }

    build() {
    Column() {
      // 顶部导航栏
      this.TopNavigationBar()

      // 难度选择
      this.DifficultySelector()

      // 题型选择
      this.QuestionTypeSelector()

      // 统计信息
      this.StatisticsBar()

      // 题目显示区域
      Column() {
        if (this.showResult) {
          this.ResultDisplay()
        } else {
          this.renderQuestion()
        }
      }
      .margin({ top: MathPageStyles.SPACING_XLARGE })

      // 数字键盘或选项
      if (this.questionType === QuestionType.COMPARISON) {
        this.ComparisonButtons()
      } else {
        this.NumberKeyboard()
      }

      // 下一题按钮
      if (this.showResult) {
        this.NextButton()
      }

      Blank()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(MathPageStyles.COLOR_BG_PAGE)
  }


    /**
   * 通用选项按钮
   */
  @Builder
  SelectButton(option: SelectOption, isSelected: boolean, onTap: () => void) {
    Button(option.label)
      .fontSize(MathPageStyles.FONT_SIZE_SMALL)
      .fontColor(isSelected ? Color.White : option.color)
      .backgroundColor(isSelected ? option.color : MathPageStyles.COLOR_BG_WHITE)
      .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
      .borderWidth(MathPageStyles.BORDER_WIDTH_STANDARD)
      .borderColor(option.color)
      .height(MathPageStyles.BUTTON_HEIGHT_SMALL)
      .onClick(onTap)
  }

  /**
   * 顶部导航栏
   */
  @Builder
  TopNavigationBar() {
    Row() {
      Text(MathPageStrings.BACK)
        .fontSize(MathPageStyles.FONT_SIZE_QUESTION)
        .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
        .onClick(() => {
          this.getUIContext().getRouter().back();
        })

      Text(MathPageStrings.TITLE)
        .fontSize(MathPageStyles.FONT_SIZE_XLARGE)
        .fontWeight(FontWeight.Bold)
        .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Text(`⭐ ${this.score}`)
        .fontSize(MathPageStyles.FONT_SIZE_LARGE)
        .fontColor(MathPageStyles.COLOR_ACCENT)
    }
    .width('100%')
    .padding({ left: MathPageStyles.SPACING_LARGE, right: MathPageStyles.SPACING_LARGE,
               top: MathPageStyles.SPACING_MEDIUM, bottom: MathPageStyles.SPACING_MEDIUM })
    .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
  }

  /**
   * 难度选择器
   */
  @Builder
  DifficultySelector() {
    Row({ space: MathPageStyles.SPACING_MEDIUM }) {
      ForEach(
        this.DIFFICULTY_OPTIONS,
        (option: SelectOption) => {
          this.SelectButton(
            option,
            this.difficulty === option.value,
            () => {
              this.difficulty = option.value as Difficulty;
              this.generateQuestion();
            }
          )
        },
        (option: SelectOption) => option.value
      )
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: MathPageStyles.SPACING_MEDIUM, bottom: MathPageStyles.SPACING_MEDIUM })
  }

  /**
   * 题型选择器
   */
  @Builder
  QuestionTypeSelector() {
    Scroll() {
      Row({ space: MathPageStyles.SPACING_MEDIUM }) {
        ForEach(
          this.QUESTION_TYPE_OPTIONS,
          (option: SelectOption) => {
            this.SelectButton(
              option,
              this.questionType === option.value,
              () => {
                this.questionType = option.value as QuestionType;
                this.generateQuestion();
              }
            )
          },
          (option: SelectOption) => option.value
        )
      }
      .padding({ left: MathPageStyles.SPACING_LARGE, right: MathPageStyles.SPACING_LARGE })
    }
    .width('100%')
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .padding({ bottom: MathPageStyles.SPACING_MEDIUM })
  }

  /**
   * 统计信息栏
   */
  @Builder
  StatisticsBar() {
    Row() {
      Text(MathPageStrings.getStatTotal(this.totalQuestions))
        .fontSize(MathPageStyles.FONT_SIZE_MEDIUM)
        .fontColor(MathPageStyles.COLOR_TEXT_SECONDARY)
      Text(MathPageStrings.getStatCorrect(this.correctCount))
        .fontSize(MathPageStyles.FONT_SIZE_MEDIUM)
        .fontColor(MathPageStyles.COLOR_SUCCESS)
        .margin({ left: MathPageStyles.SPACING_XLARGE })
      Text(MathPageStrings.getStatRate(this.totalQuestions > 0 ? Math.round(this.correctCount / this.totalQuestions * 100) : 0))
        .fontSize(MathPageStyles.FONT_SIZE_MEDIUM)
        .fontColor(MathPageStyles.COLOR_ACCENT)
        .margin({ left: MathPageStyles.SPACING_XLARGE })
    }
    .width('90%')
    .padding(MathPageStyles.SPACING_MEDIUM)
    .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
    .borderRadius(MathPageStyles.BORDER_RADIUS_SMALL)
  }

  /**
   * 结果显示
   */
  @Builder
  ResultDisplay() {
    Column() {
      Text(this.isCorrect ? MathPageStrings.SYMBOL_CORRECT : MathPageStrings.SYMBOL_WRONG)
        .fontSize(MathPageStyles.FONT_SIZE_RESULT)
        .fontColor(this.isCorrect ? MathPageStyles.COLOR_SUCCESS : MathPageStyles.COLOR_ERROR)
      Text(this.isCorrect ? MathPageStrings.CORRECT : MathPageStrings.getCorrectAnswer(this.currentQuestion.answer))
        .fontSize(MathPageStyles.FONT_SIZE_XLARGE)
        .fontColor(this.isCorrect ? MathPageStyles.COLOR_SUCCESS : MathPageStyles.COLOR_ERROR)
        .margin({ top: MathPageStyles.SPACING_MEDIUM })
    }
    .width('80%')
    .height(200)
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 比较题按钮
   */
  @Builder
  ComparisonButtons() {
    Row({ space: MathPageStyles.SPACING_LARGE }) {
      Button(MathPageStrings.SYMBOL_GREATER)
        .fontSize(MathPageStyles.FONT_SIZE_OPERATOR)
        .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
        .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
        .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
        .width(MathPageStyles.BUTTON_WIDTH_KEYBOARD)
        .height(MathPageStyles.BUTTON_HEIGHT_LARGE)
        .onClick(() => {
          this.userAnswer = '>';
          this.checkAnswer();
        })

      Button(MathPageStrings.SYMBOL_EQUAL)
        .fontSize(MathPageStyles.FONT_SIZE_OPERATOR)
        .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
        .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
        .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
        .width(MathPageStyles.BUTTON_WIDTH_KEYBOARD)
        .height(MathPageStyles.BUTTON_HEIGHT_LARGE)
        .onClick(() => {
          this.userAnswer = '=';
          this.checkAnswer();
        })

      Button(MathPageStrings.SYMBOL_LESS)
        .fontSize(MathPageStyles.FONT_SIZE_OPERATOR)
        .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
        .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
        .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
        .width(MathPageStyles.BUTTON_WIDTH_KEYBOARD)
        .height(MathPageStyles.BUTTON_HEIGHT_LARGE)
        .onClick(() => {
          this.userAnswer = '<';
          this.checkAnswer();
        })
    }
    .margin({ top: MathPageStyles.SPACING_XLARGE })
  }

  /**
   * 下一题按钮
   */
  @Builder
  NextButton() {
    Button(MathPageStrings.NEXT_QUESTION)
      .fontSize(MathPageStyles.FONT_SIZE_LARGE + 2)
      .fontColor(Color.White)
      .backgroundColor(MathPageStyles.COLOR_ACCENT)
      .borderRadius(MathPageStyles.BORDER_RADIUS_XLARGE)
      .height(MathPageStyles.BUTTON_HEIGHT_MEDIUM)
      .width(MathPageStyles.BUTTON_WIDTH_NEXT)
      .margin({ top: MathPageStyles.SPACING_XLARGE, bottom: 30 })
      .onClick(() => {
        this.nextQuestion();
      })
  }

@Builder
  renderQuestion() {
    Column() {
      Text(this.currentQuestion.question)
        .fontSize(MathPageStyles.FONT_SIZE_QUESTION)
        .fontWeight(FontWeight.Bold)
        .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
        .textAlign(TextAlign.Center)
        .width('90%')

      if (this.currentQuestion.type === QuestionType.COUNT) {
        // 显示圆点用于数数
        this.renderCountDots()
      }

      if (this.userAnswer) {
        Text(MathPageStrings.getUserAnswer(this.userAnswer))
          .fontSize(MathPageStyles.FONT_SIZE_XLARGE)
          .fontColor(MathPageStyles.COLOR_PRIMARY)
          .margin({ top: MathPageStyles.SPACING_LARGE })
      }
    }
    .width('90%')
    .height(200)
    .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
    .borderRadius(MathPageStyles.BORDER_RADIUS_LARGE)
    .justifyContent(FlexAlign.Center)
    .shadow(MathPageStyles.SHADOW_CARD)
  }



@Builder
  renderCountDots() {
    if (this.currentQuestion.answer && typeof this.currentQuestion.answer === 'number') {
      Column({ space: 10 }) {
        ForEach(ArrayUtils.createNumberArray(Math.ceil((this.currentQuestion.answer as number) / 5)), (row: number) => {
          Row({ space: 10 }) {
            ForEach(ArrayUtils.createNumberArray(Math.min(5, (this.currentQuestion.answer as number) - row * 5)), () => {
              Text('●')
                .fontSize(MathPageStyles.FONT_SIZE_DOT)
                .fontColor(MathPageStyles.COLOR_PRIMARY)
            })
          }
        })
      }
      .margin({ top: MathPageStyles.SPACING_LARGE })
    }
  }


  @Builder
  NumberKeyboard() {
    Column() {
      Row() {
        ForEach(['1', '2', '3'], (num: string) => {
          // 数字按钮1-3
          Button(num)
            .fontSize(MathPageStyles.FONT_SIZE_QUESTION)
            .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
            .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
            .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
            .width(MathPageStyles.BUTTON_WIDTH_KEYBOARD)
            .height(MathPageStyles.BUTTON_HEIGHT_LARGE)
            .margin(MathPageStyles.SPACING_SMALL)
            .onClick(() => {
              this.inputNumber(num);
            })
        })
      }

      Row() {
        ForEach(['4', '5', '6'], (num: string) => {
          Button(num)
            .fontSize(MathPageStyles.FONT_SIZE_QUESTION)
            .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
            .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
            .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
            .width(MathPageStyles.BUTTON_WIDTH_KEYBOARD)
            .height(MathPageStyles.BUTTON_HEIGHT_LARGE)
            .margin(MathPageStyles.SPACING_SMALL)
            .onClick(() => {
              this.inputNumber(num);
            })
        })
      }

      Row() {
        ForEach(['7', '8', '9'], (num: string) => {
          Button(num)
            .fontSize(MathPageStyles.FONT_SIZE_QUESTION)
            .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
            .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
            .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
            .width(MathPageStyles.BUTTON_WIDTH_KEYBOARD)
            .height(MathPageStyles.BUTTON_HEIGHT_LARGE)
            .margin(MathPageStyles.SPACING_SMALL)
            .onClick(() => {
              this.inputNumber(num);
            })
        })
      }

      Row() {
        Button(MathPageStrings.BUTTON_CLEAR)
          .fontSize(MathPageStyles.FONT_SIZE_DOT)
          .fontColor(Color.White)
          .backgroundColor(MathPageStyles.COLOR_ERROR)
          .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
          .width(MathPageStyles.BUTTON_WIDTH_KEYBOARD)
          .height(MathPageStyles.BUTTON_HEIGHT_LARGE)
          .margin(MathPageStyles.SPACING_SMALL)
          .onClick(() => {
            this.userAnswer = '';
          })

        Button('0')
          .fontSize(MathPageStyles.FONT_SIZE_QUESTION)
          .fontColor(MathPageStyles.COLOR_TEXT_PRIMARY)
          .backgroundColor(MathPageStyles.COLOR_BG_WHITE)
          .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
          .width(MathPageStyles.BUTTON_WIDTH_KEYBOARD)
          .height(MathPageStyles.BUTTON_HEIGHT_LARGE)
          .margin(MathPageStyles.SPACING_SMALL)
          .onClick(() => {
            this.inputNumber('0');
          })

        Button(MathPageStrings.BUTTON_CONFIRM)
          .fontSize(MathPageStyles.FONT_SIZE_DOT)
          .fontColor(Color.White)
          .backgroundColor(MathPageStyles.COLOR_SUCCESS)
          .borderRadius(MathPageStyles.BORDER_RADIUS_MEDIUM)
          .width(MathPageStyles.BUTTON_WIDTH_KEYBOARD)
          .height(MathPageStyles.BUTTON_HEIGHT_LARGE)
          .margin(MathPageStyles.SPACING_SMALL)
          .onClick(() => {
            this.checkAnswer();
          })
      }
    }
    .margin({ top: MathPageStyles.SPACING_XLARGE })
  }

  private inputNumber(num: string) {
    if (this.showResult) return;
    if (this.userAnswer.length < 4) {
      this.userAnswer += num;
    }
  }

  /**
   * 生成题目(使用QuestionGenerator服务)
   */
  private generateQuestion(): MathQuestion {
    return QuestionGenerator.generate(this.questionType, this.difficulty);
  }

  /**
   * 检查答案(使用AnswerValidator服务)
   */
  private async checkAnswer() {
    if (this.userAnswer === '') return;

    // 使用 AnswerValidator 验证答案
    this.isCorrect = AnswerValidator.validate(
      this.userAnswer,
      this.currentQuestion.answer,
      this.questionType
    );

    this.totalQuestions++;

    if (this.isCorrect) {
      this.correctCount++;
      this.sessionCorrectCount++;

      // 使用 AnswerValidator 获取反馈
      const feedback = AnswerValidator.getFeedback(this.isCorrect, this.difficulty);
      this.score += feedback.points;

      if (learningService.shouldSaveProgress(this.sessionCorrectCount, ScoreConfig.MATH_SAVE_INTERVAL)) {
        await this.saveProgress();
        this.getUIContext().getPromptAction().showToast({
          message: MathPageStrings.getMilestoneReward(ScoreConfig.MATH_SAVE_INTERVAL),
          duration: 1500
        });
      } else {
        this.getUIContext().getPromptAction().showToast({
          message: feedback.message,
          duration: 1000
        });
      }
    }

    this.showResult = true;
  }

  private async saveProgress() {
    await learningService.completeLesson('数学', 1, this.getQuestionTypeName());
  }

  private getQuestionTypeName(): string {
    switch (this.questionType) {
      case QuestionType.CALCULATION:
        return MathPageStrings.TYPE_NAME_CALCULATION;
      case QuestionType.COMPARISON:
        return MathPageStrings.TYPE_NAME_COMPARISON;
      case QuestionType.FILL_BLANK:
        return MathPageStrings.TYPE_NAME_FILL_BLANK;
      case QuestionType.COUNT:
        return MathPageStrings.TYPE_NAME_COUNT;
      default:
        return '';
    }
  }

  private nextQuestion() {
    this.userAnswer = '';
    this.showResult = false;
    this.currentQuestion = this.generateQuestion();
  }
}
