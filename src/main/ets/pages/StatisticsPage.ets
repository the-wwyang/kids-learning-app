import { ColorConstants } from '../common/ColorConstants';
/**
 * 统计分析页面
 * 展示用户的学习数据统计和分析
 */
import router from '@ohos.router';
import { AnswerRecord, LearningRecordService } from '../services/LearningRecordService';
import { LearningRecordStorageService } from '../storage/LearningRecordStorageService';
import { QuestionType, Difficulty } from '../services/QuestionGenerator';

@Entry
@Component
struct StatisticsPage {
  @State answerRecords: AnswerRecord[] = [];
  @State isLoading: boolean = true;
  @State statistics: {
    totalRecords: number;
    totalQuestions: number;
    correctCount: number;
    accuracy: number;
  } = {
    totalRecords: 0,
    totalQuestions: 0,
    correctCount: 0,
    accuracy: 0
  };
  @State typeStats: Map<QuestionType, { total: number; correct: number; accuracy: number }> = new Map();
  @State difficultyStats: Map<Difficulty, { total: number; correct: number; accuracy: number }> = new Map();
  @State consecutiveCorrect: number = 0;

  async aboutToAppear(): Promise<void> {
    await this.loadStatistics();
  }

  /**
   * 加载统计数据
   */
  private async loadStatistics(): Promise<void> {
    try {
      this.isLoading = true;

      // 加载答题记录
      this.answerRecords = await LearningRecordStorageService.loadAnswerRecords();

      // 计算基础统计
      const stats = await LearningRecordStorageService.getStatistics();
      this.statistics = stats;

      // 计算按题型统计
      this.calculateTypeStats();

      // 计算按难度统计
      this.calculateDifficultyStats();

      // 计算连续答对数
      this.consecutiveCorrect = LearningRecordService.calculateConsecutiveCorrect(this.answerRecords);

      this.isLoading = false;
    } catch (error) {
      console.error('[StatisticsPage] Failed to load statistics:', error);
      this.isLoading = false;
    }
  }

  /**
   * 计算按题型统计
   */
  private calculateTypeStats(): void {
    const typeMap = new Map<QuestionType, { total: number; correct: number }>();

    // 统计每种题型
    for (let i = 0; i < this.answerRecords.length; i++) {
      const record = this.answerRecords[i];
      const type = record.question.type;

      if (!typeMap.has(type)) {
        typeMap.set(type, { total: 0, correct: 0 });
      }

      const stats = typeMap.get(type)!;
      stats.total++;
      if (record.isCorrect) {
        stats.correct++;
      }
    }

    // 计算正确率
    this.typeStats.clear();
    const entries = Array.from(typeMap.entries());
    for (let i = 0; i < entries.length; i++) {
      const entry = entries[i];
      const type = entry[0];
      const stats = entry[1];
      const accuracy = stats.total > 0 ? (stats.correct / stats.total) * 100 : 0;
      this.typeStats.set(type, {
        total: stats.total,
        correct: stats.correct,
        accuracy: Math.round(accuracy * 10) / 10
      });
    }
  }

  /**
   * 计算按难度统计
   */
  private calculateDifficultyStats(): void {
    const difficultyMap = new Map<Difficulty, { total: number; correct: number }>();

    // 统计每种难度
    for (let i = 0; i < this.answerRecords.length; i++) {
      const record = this.answerRecords[i];
      const difficulty = record.difficulty;

      if (!difficultyMap.has(difficulty)) {
        difficultyMap.set(difficulty, { total: 0, correct: 0 });
      }

      const stats = difficultyMap.get(difficulty)!;
      stats.total++;
      if (record.isCorrect) {
        stats.correct++;
      }
    }

    // 计算正确率
    this.difficultyStats.clear();
    const entries = Array.from(difficultyMap.entries());
    for (let i = 0; i < entries.length; i++) {
      const entry = entries[i];
      const difficulty = entry[0];
      const stats = entry[1];
      const accuracy = stats.total > 0 ? (stats.correct / stats.total) * 100 : 0;
      this.difficultyStats.set(difficulty, {
        total: stats.total,
        correct: stats.correct,
        accuracy: Math.round(accuracy * 10) / 10
      });
    }
  }

  /**
   * 返回上一页
   */
  private goBack(): void {
    router.back();
  }

  build() {
    Column() {
      // 顶部导航栏
      this.buildHeader()

      if (this.isLoading) {
        // 加载中
        this.buildLoadingView()
      } else if (this.answerRecords.length === 0) {
        // 空状态
        this.buildEmptyView()
      } else {
        // 内容区域
        Scroll() {
          Column() {
            // 总体统计卡片
            this.buildOverallStatsCard()

            // 连续答对
            this.buildConsecutiveCard()

            // 题型统计
            this.buildTypeStatsCard()

            // 难度统计
            this.buildDifficultyStatsCard()
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 20 })
        }
        .layoutWeight(1)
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

  /**
   * 构建顶部导航栏
   */
  @Builder
  buildHeader() {
    Row() {
      // 返回按钮
      Button() {
        Text('←')
          .fontSize(24)
          .fontColor('#333333')
      }
      .width(40)
      .height(40)
      .backgroundColor(Color.Transparent)
      .onClick(() => this.goBack())

      // 标题
      Text('学习统计')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      // 占位
      Row()
        .width(40)
        .height(40)
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#FFFFFF')
  }

  /**
   * 构建加载视图
   */
  @Builder
  buildLoadingView() {
    Column() {
      LoadingProgress()
        .width(50)
        .height(50)
        .color('#FF6B4EFF')

      Text('加载中...')
        .fontSize(14)
        .fontColor(ColorConstants.TEXT_TERTIARY)
        .margin({ top: 12 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 构建空状态视图
   */
  @Builder
  buildEmptyView() {
    Column() {
      Text('📊')
        .fontSize(64)

      Text('还没有学习记录')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 16 })

      Text('开始答题后，这里会显示你的学习统计')
        .fontSize(14)
        .fontColor(ColorConstants.TEXT_TERTIARY)
        .margin({ top: 8 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 构建总体统计卡片
   */
  @Builder
  buildOverallStatsCard() {
    Column() {
      Text('总体统计')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      Row() {
        // 总题数
        Column() {
          Text(`${this.statistics.totalQuestions}`)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B4EFF')

          Text('总题数')
            .fontSize(12)
            .fontColor('#666666')
            .margin({ top: 4 })
        }
        .layoutWeight(1)

        // 正确数
        Column() {
          Text(`${this.statistics.correctCount}`)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4CAF50')

          Text('答对')
            .fontSize(12)
            .fontColor('#666666')
            .margin({ top: 4 })
        }
        .layoutWeight(1)

        // 错误数
        Column() {
          Text(`${this.statistics.totalQuestions - this.statistics.correctCount}`)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF5252')

          Text('答错')
            .fontSize(12)
            .fontColor('#666666')
            .margin({ top: 4 })
        }
        .layoutWeight(1)

        // 正确率
        Column() {
          Text(`${this.statistics.accuracy}%`)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF9800')

          Text('正确率')
            .fontSize(12)
            .fontColor('#666666')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 16 })
  }

  /**
   * 构建连续答对卡片
   */
  @Builder
  buildConsecutiveCard() {
    Row() {
      Column() {
        Text('🔥')
          .fontSize(32)

        Text('连续答对')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 4 })
      }
      .margin({ right: 20 })

      Column() {
        Text(`${this.consecutiveCorrect}`)
          .fontSize(36)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF6B4EFF')

        Text('保持下去！')
          .fontSize(12)
          .fontColor(ColorConstants.TEXT_TERTIARY)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 12 })
  }

  /**
   * 构建题型统计卡片
   */
  @Builder
  buildTypeStatsCard() {
    Column() {
      Text('题型统计')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      // 遍历题型统计
      Column() {
        this.buildTypeStatRow('计算题', QuestionType.CALCULATION)
        this.buildTypeStatRow('比较题', QuestionType.COMPARISON)
        this.buildTypeStatRow('填空题', QuestionType.FILL_BLANK)
        this.buildTypeStatRow('数数题', QuestionType.COUNT)
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 12 })
  }

  /**
   * 构建单个题型统计行
   */
  @Builder
  buildTypeStatRow(name: string, type: QuestionType) {
    const stats = this.typeStats.get(type);

    if (stats && stats.total > 0) {
      Column() {
        Row() {
          Text(name)
            .fontSize(14)
            .fontColor('#333333')
            .layoutWeight(1)

          Text(`${stats.correct}/${stats.total}`)
            .fontSize(14)
            .fontColor('#666666')
            .margin({ left: 12 })

          Text(`${stats.accuracy}%`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(stats.accuracy >= 80 ? '#4CAF50' : stats.accuracy >= 60 ? '#FF9800' : '#FF5252')
            .margin({ left: 12 })
        }
        .width('100%')

        // 进度条
        Progress({ value: stats.correct, total: stats.total, type: ProgressType.Linear })
          .width('100%')
          .height(6)
          .color('#FF6B4EFF')
          .margin({ top: 8 })
      }
      .width('100%')
      .padding({ top: 8, bottom: 8 })
    }
  }

  /**
   * 构建难度统计卡片
   */
  @Builder
  buildDifficultyStatsCard() {
    Column() {
      Text('难度统计')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      // 遍历难度统计
      Column() {
        this.buildDifficultyStatRow('简单', Difficulty.EASY, '#4CAF50')
        this.buildDifficultyStatRow('中等', Difficulty.MEDIUM, '#FF9800')
        this.buildDifficultyStatRow('困难', Difficulty.HARD, '#FF5252')
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 12 })
  }

  /**
   * 构建单个难度统计行
   */
  @Builder
  buildDifficultyStatRow(name: string, difficulty: Difficulty, color: string) {
    const stats = this.difficultyStats.get(difficulty);

    if (stats && stats.total > 0) {
      Column() {
        Row() {
          Text(name)
            .fontSize(14)
            .fontColor('#333333')
            .layoutWeight(1)

          Text(`${stats.correct}/${stats.total}`)
            .fontSize(14)
            .fontColor('#666666')
            .margin({ left: 12 })

          Text(`${stats.accuracy}%`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(color)
            .margin({ left: 12 })
        }
        .width('100%')

        // 进度条
        Progress({ value: stats.correct, total: stats.total, type: ProgressType.Linear })
          .width('100%')
          .height(6)
          .color(color)
          .margin({ top: 8 })
      }
      .width('100%')
      .padding({ top: 8, bottom: 8 })
    }
  }
}
