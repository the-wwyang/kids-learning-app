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
import { AchievementService } from '../services/AchievementService';
import { WrongQuestionService, WrongQuestionRecord } from '../services/WrongQuestionService';
import { LearningRecordService, AnswerRecord } from '../services/LearningRecordService';
import { SoundHelper } from '../utils/AudioManager';
import { questionCacheService } from '../services/QuestionCacheService';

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
  @State difficulty: Difficulty = Difficulty.EASY;
  @State questionType: QuestionType = QuestionType.CALCULATION;
  @State currentQuestion: MathQuestion = {
    type: QuestionType.CALCULATION,
    question: '',
    answer: 0,
    options: []
  };  // 先使用空题目初始化
  @State userAnswer: string = '';
  @State score: number = 0;
  @State totalQuestions: number = 0;
  @State correctCount: number = 0;
  @State showResult: boolean = false;
  @State isCorrect: boolean = false;
  @State sessionCorrectCount: number = 0;

  // ========== 新增：成就和记录相关 ==========
  @State consecutiveCorrect: number = 0;  // 连续答对数
  @State showAchievementToast: boolean = false;  // 显示成就解锁提示
  @State unlockedAchievement: string = '';  // 解锁的成就名称
  private wrongQuestions: WrongQuestionRecord[] = [];  // 错题记录
  private answerRecords: AnswerRecord[] = [];  // 答题记录

  // ========== 新增：答题计时器相关 ==========
  @State questionStartTime: number = 0;  // 题目开始时间戳
  @State elapsedTime: number = 0;  // 已用时间(秒)
  private timerIntervalId: number = -1;  // 计时器ID

  // ========== 新增：动画效果相关 ==========
  @State resultScale: number = 0;  // 结果显示的缩放比例
  @State resultOpacity: number = 0;  // 结果显示的不透明度
  @State resultRotate: number = 0;  // 结果显示的旋转角度(用于摇晃效果)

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
    // 先生成第一道题目（此时 difficulty 和 questionType 已经初始化）
    this.currentQuestion = this.generateQuestion();
    await this.loadProgress();
    this.startTimer();  // 启动计时器
    this.preloadQuestionPools();  // 🆕 预热题目池
  }

  private async loadProgress() {
    const progress = await appStorage.getLearningProgress('数学');
    if (progress) {
      this.totalQuestions = progress.completedLessons;
    }
  }

  /**
   * 🆕 预热题目池
   */
  private preloadQuestionPools(): void {
    // 为当前难度和题型预加载题目
    questionCacheService.preloadQuestions(this.questionType, this.difficulty, 10);

    // 为其他常用题型也预加载一些
    if (this.questionType !== QuestionType.CALCULATION) {
      questionCacheService.preloadQuestions(QuestionType.CALCULATION, this.difficulty, 5);
    }
  }

  /**
   * 🆕 启动计时器
   */
  private startTimer(): void {
    this.questionStartTime = Date.now();
    this.elapsedTime = 0;

    // 清除旧的计时器
    if (this.timerIntervalId !== -1) {
      clearInterval(this.timerIntervalId);
    }

    // 每100毫秒更新一次显示时间
    this.timerIntervalId = setInterval(() => {
      this.elapsedTime = Math.floor((Date.now() - this.questionStartTime) / 1000);
    }, 100);
  }

  /**
   * 🆕 停止计时器
   */
  private stopTimer(): number {
    if (this.timerIntervalId !== -1) {
      clearInterval(this.timerIntervalId);
      this.timerIntervalId = -1;
    }

    // 返回答题用时(毫秒)
    return Date.now() - this.questionStartTime;
  }

  /**
   * 🆕 格式化时间显示(秒 -> MM:SS)
   */
  private formatTime(seconds: number): string {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }

  /**
   * 🆕 播放答对动画(放大+淡入)
   */
  private playCorrectAnimation(): void {
    // 初始状态：缩小+透明
    this.resultScale = 0.5;
    this.resultOpacity = 0;
    this.resultRotate = 0;

    // 延迟一帧后播放动画
    setTimeout(() => {
      this.resultScale = 1.0;
      this.resultOpacity = 1.0;
    }, 50);
  }

  /**
   * 🆕 播放答错动画(摇晃)
   */
  private playWrongAnimation(): void {
    // 初始状态：正常大小+透明
    this.resultScale = 1.0;
    this.resultOpacity = 0;
    this.resultRotate = 0;

    // 延迟一帧后播放动画
    setTimeout(() => {
      this.resultOpacity = 1.0;
      // 摇晃效果：左右摆动
      this.animateShake();
    }, 50);
  }

  /**
   * 🆕 摇晃动画序列
   */
  private animateShake(): void {
    // 第一次摆动：向左
    this.resultRotate = -5;
    setTimeout(() => {
      // 第二次摆动：向右
      this.resultRotate = 5;
      setTimeout(() => {
        // 第三次摆动：向左
        this.resultRotate = -3;
        setTimeout(() => {
          // 回到中心
          this.resultRotate = 0;
        }, 100);
      }, 100);
    }, 100);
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
  pageTransition() {
    PageTransitionEnter({ duration: 300 })
      .slide(SlideEffect.Right)
      .opacity(0)

    PageTransitionExit({ duration: 300 })
      .slide(SlideEffect.Left)
      .opacity(1)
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
              this.resetQuestion();  // 🆕 使用resetQuestion重置题目和计时器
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
                this.resetQuestion();  // 🆕 使用resetQuestion重置题目和计时器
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
    .edgeEffect(EdgeEffect.Spring)  // 添加边界回弹动效
    .friction(0.6)  // 添加摩擦系数
    .padding({ bottom: MathPageStyles.SPACING_MEDIUM })
  }

  /**
   * 统计信息栏
   */
  @Builder
  StatisticsBar() {
    Row() {
      // 总题数
      Text(MathPageStrings.getStatTotal(this.totalQuestions))
        .fontSize(MathPageStyles.FONT_SIZE_MEDIUM)
        .fontColor(MathPageStyles.COLOR_TEXT_SECONDARY)

      // 正确数
      Text(MathPageStrings.getStatCorrect(this.correctCount))
        .fontSize(MathPageStyles.FONT_SIZE_MEDIUM)
        .fontColor(MathPageStyles.COLOR_SUCCESS)
        .margin({ left: MathPageStyles.SPACING_XLARGE })

      // 正确率
      Text(MathPageStrings.getStatRate(this.totalQuestions > 0 ? Math.round(this.correctCount / this.totalQuestions * 100) : 0))
        .fontSize(MathPageStyles.FONT_SIZE_MEDIUM)
        .fontColor(MathPageStyles.COLOR_ACCENT)
        .margin({ left: MathPageStyles.SPACING_XLARGE })

      // 🆕 计时器显示
      Row({ space: 4 }) {
        Text('⏱')
          .fontSize(MathPageStyles.FONT_SIZE_MEDIUM)
        Text(this.formatTime(this.elapsedTime))
          .fontSize(MathPageStyles.FONT_SIZE_MEDIUM)
          .fontColor(MathPageStyles.COLOR_PRIMARY)
          .fontWeight(FontWeight.Bold)
      }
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
    // 🆕 添加动画效果
    .scale({ x: this.resultScale, y: this.resultScale })
    .opacity(this.resultOpacity)
    .rotate({ angle: this.resultRotate })
    .animation({
      duration: 500,
      curve: Curve.EaseOut,
      iterations: 1
    })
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
   * 生成题目(使用QuestionCacheService缓存服务)
   * 🆕 从缓存池中获取题目，自动去重和预加载
   */
  private generateQuestion(): MathQuestion {
    return questionCacheService.getQuestion(this.questionType, this.difficulty);
  }

  /**
   * 🆕 重置题目(切换难度/题型时使用)
   */
  private resetQuestion(): void {
    this.userAnswer = '';
    this.showResult = false;
    this.currentQuestion = this.generateQuestion();
    this.startTimer();  // 重新启动计时器
  }

  /**
   * 检查答案(使用AnswerValidator服务)
   */
  private async checkAnswer() {
    if (this.userAnswer === '') return;

    // 🆕 停止计时器并获取答题用时
    const answerDuration = this.stopTimer();

    // 使用 AnswerValidator 验证答案
    this.isCorrect = AnswerValidator.validate(
      this.userAnswer,
      this.currentQuestion.answer,
      this.questionType
    );

    this.totalQuestions++;

    // 🆕 记录答题历史(包含真实答题时长)
    const answerRecord = LearningRecordService.createAnswerRecord(
      this.currentQuestion,
      this.userAnswer,
      this.isCorrect,
      this.difficulty,
      answerDuration,  // 使用真实的答题用时(毫秒)
      this.isCorrect ? AnswerValidator.calculatePoints(this.difficulty) : 0
    );
    this.answerRecords.push(answerRecord);

    if (this.isCorrect) {
      this.correctCount++;
      this.sessionCorrectCount++;
      this.consecutiveCorrect++;  // 🆕 增加连续答对数

      // 🆕 播放答对音效
      SoundHelper.playCorrect();

      // 🆕 播放答对动画
      this.playCorrectAnimation();

      // 使用 AnswerValidator 获取反馈
      const feedback = AnswerValidator.getFeedback(this.isCorrect, this.difficulty);
      this.score += feedback.points;

      // 🆕 检查成就解锁
      this.checkAchievements();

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
    } else {
      // 🆕 答错处理
      this.consecutiveCorrect = 0;  // 重置连续答对数

      // 🆕 播放答错音效
      SoundHelper.playWrong();

      // 🆕 播放答错动画
      this.playWrongAnimation();

      // 🆕 记录错题
      this.recordWrongQuestion();
    }

    // 🆕 记录答题结果到缓存服务(用于智能难度调节)
    questionCacheService.recordAnswer(this.isCorrect, this.difficulty);

    this.showResult = true;
  }

  /**
   * 🆕 检查成就解锁
   */
  private checkAchievements(): void {
    // 检查连续答对成就
    const consecutiveAchievements = AchievementService.checkConsecutiveAchievements(this.consecutiveCorrect);
    if (consecutiveAchievements.length > 0) {
      // 获取最新解锁的成就
      const achievementId = consecutiveAchievements[consecutiveAchievements.length - 1];
      const achievement = AchievementService.getAchievementById(achievementId);
      if (achievement) {
        this.showAchievementUnlockToast(achievement.name, achievement.icon);
      }
    }

    // 检查累计答题成就
    const totalAchievements = AchievementService.checkTotalQuestionsAchievements(this.totalQuestions);
    if (totalAchievements.length > 0) {
      const achievementId = totalAchievements[totalAchievements.length - 1];
      const achievement = AchievementService.getAchievementById(achievementId);
      if (achievement) {
        this.showAchievementUnlockToast(achievement.name, achievement.icon);
      }
    }

    // 检查正确率成就
    const accuracyAchievements = AchievementService.checkAccuracyAchievements(
      this.totalQuestions,
      this.correctCount
    );
    if (accuracyAchievements.length > 0) {
      const achievementId = accuracyAchievements[accuracyAchievements.length - 1];
      const achievement = AchievementService.getAchievementById(achievementId);
      if (achievement) {
        this.showAchievementUnlockToast(achievement.name, achievement.icon);
      }
    }
  }

  /**
   * 🆕 显示成就解锁提示
   */
  private showAchievementUnlockToast(name: string, icon: string): void {
    // 播放成就解锁音效
    SoundHelper.playAchievementUnlock();

    // 显示Toast提示
    this.getUIContext().getPromptAction().showToast({
      message: `${icon} 解锁成就: ${name}`,
      duration: 2000
    });
  }

  /**
   * 🆕 记录错题
   */
  private recordWrongQuestion(): void {
    const existingIndex = this.wrongQuestions.findIndex(
      record => WrongQuestionService.generateRecordId(this.currentQuestion) === record.id
    );

    if (existingIndex >= 0) {
      // 更新已有错题记录
      this.wrongQuestions[existingIndex] = WrongQuestionService.updateWrongQuestionRecord(
        this.wrongQuestions[existingIndex],
        this.userAnswer
      );
    } else {
      // 创建新错题记录
      const wrongRecord = WrongQuestionService.createWrongQuestionRecord(
        this.currentQuestion,
        this.userAnswer
      );
      this.wrongQuestions.push(wrongRecord);
    }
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
    this.startTimer();  // 🆕 重新启动计时器
  }
}
