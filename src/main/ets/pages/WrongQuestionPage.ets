import { ColorConstants } from '../common/ColorConstants';
/**
 * 错题本页面
 * 显示用户的错题记录，支持筛选、复习功能
 */
import router from '@ohos.router';
import {
  WrongQuestionRecord,
  WrongQuestionService,
  WrongQuestionFilter
} from '../services/WrongQuestionService';
import { WrongQuestionStorageService } from '../storage/WrongQuestionStorageService';
import { QuestionType } from '../services/QuestionGenerator';

@Entry
@Component
struct WrongQuestionPage {
  @State wrongQuestions: WrongQuestionRecord[] = [];
  @State filteredQuestions: WrongQuestionRecord[] = [];
  @State filterType: QuestionType | 'all' = 'all';
  @State showOnlyUnmastered: boolean = true;
  @State isLoading: boolean = true;
  @State statsData: {
    total: number;
    unmastered: number;
    mastered: number;
  } = { total: 0, unmastered: 0, mastered: 0 };

  async aboutToAppear(): Promise<void> {
    await this.loadWrongQuestions();
  }

  /**
   * 加载错题数据
   */
  private async loadWrongQuestions(): Promise<void> {
    try {
      this.isLoading = true;
      this.wrongQuestions = await WrongQuestionStorageService.loadWrongQuestions();
      this.applyFilters();
      this.updateStats();
      this.isLoading = false;
    } catch (error) {
      console.error('[WrongQuestionPage] Failed to load wrong questions:', error);
      this.isLoading = false;
    }
  }

  /**
   * 应用筛选条件
   */
  private applyFilters(): void {
    const filter: WrongQuestionFilter = {
      type: this.filterType === 'all' ? undefined : this.filterType,
      onlyUnmastered: this.showOnlyUnmastered
    };

    this.filteredQuestions = WrongQuestionService.filterWrongQuestions(
      this.wrongQuestions,
      filter
    );
  }

  /**
   * 更新统计数据
   */
  private updateStats(): void {
    const stats = WrongQuestionService.calculateStats(this.wrongQuestions);
    this.statsData = {
      total: stats.totalCount,
      unmastered: stats.unmasteredCount,
      mastered: stats.masteredCount
    };
  }

  /**
   * 标记为已掌握
   */
  private async markAsMastered(recordId: string): Promise<void> {
    try {
      await WrongQuestionStorageService.markAsMastered(recordId);
      await this.loadWrongQuestions();

      // 显示提示
      this.showToast('已标记为掌握！');
    } catch (error) {
      console.error('[WrongQuestionPage] Failed to mark as mastered:', error);
      this.showToast('操作失败');
    }
  }

  /**
   * 删除错题
   */
  private async deleteQuestion(recordId: string): Promise<void> {
    try {
      await WrongQuestionStorageService.deleteWrongQuestion(recordId);
      await this.loadWrongQuestions();
      this.showToast('已删除');
    } catch (error) {
      console.error('[WrongQuestionPage] Failed to delete question:', error);
      this.showToast('删除失败');
    }
  }

  /**
   * 显示提示
   */
  private showToast(message: string): void {
    // TODO: 实现Toast提示
    console.log(`[Toast] ${message}`);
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
      } else if (this.filteredQuestions.length === 0) {
        // 空状态
        this.buildEmptyView()
      } else {
        // 内容区域
        Scroll() {
          Column() {
            // 统计卡片
            this.buildStatsCard()

            // 筛选控件
            this.buildFilterControls()

            // 错题列表
            this.buildQuestionList()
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
      Text('错题本')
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
      Text('🎉')
        .fontSize(64)

      Text('太棒了！')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 16 })

      Text(this.showOnlyUnmastered ? '没有未掌握的错题' : '还没有错题记录')
        .fontSize(14)
        .fontColor(ColorConstants.TEXT_TERTIARY)
        .margin({ top: 8 })

      if (this.showOnlyUnmastered && this.statsData.mastered > 0) {
        Button('查看已掌握')
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#FF6B4EFF')
          .borderRadius(20)
          .padding({ left: 24, right: 24, top: 10, bottom: 10 })
          .margin({ top: 24 })
          .onClick(() => {
            this.showOnlyUnmastered = false;
            this.applyFilters();
          })
      }
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 构建统计卡片
   */
  @Builder
  buildStatsCard() {
    Row() {
      // 总错题数
      Column() {
        Text(`${this.statsData.total}`)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF6B4EFF')

        Text('总错题')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 4 })
      }
      .layoutWeight(1)

      // 待掌握
      Column() {
        Text(`${this.statsData.unmastered}`)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF5252')

        Text('待掌握')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 4 })
      }
      .layoutWeight(1)

      // 已掌握
      Column() {
        Text(`${this.statsData.mastered}`)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4CAF50')

        Text('已掌握')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 16 })
  }

  /**
   * 构建筛选控件
   */
  @Builder
  buildFilterControls() {
    Column() {
      // 题型筛选
      Row() {
        Text('题型:')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ right: 12 })

        Button('全部')
          .fontSize(12)
          .fontColor(this.filterType === 'all' ? '#FFFFFF' : '#666666')
          .backgroundColor(this.filterType === 'all' ? '#FF6B4EFF' : '#F0F0F0')
          .borderRadius(16)
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
          .onClick(() => {
            this.filterType = 'all';
            this.applyFilters();
          })

        Button('计算')
          .fontSize(12)
          .fontColor(this.filterType === QuestionType.CALCULATION ? '#FFFFFF' : '#666666')
          .backgroundColor(this.filterType === QuestionType.CALCULATION ? '#FF6B4EFF' : '#F0F0F0')
          .borderRadius(16)
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
          .margin({ left: 8 })
          .onClick(() => {
            this.filterType = QuestionType.CALCULATION;
            this.applyFilters();
          })

        Button('比较')
          .fontSize(12)
          .fontColor(this.filterType === QuestionType.COMPARISON ? '#FFFFFF' : '#666666')
          .backgroundColor(this.filterType === QuestionType.COMPARISON ? '#FF6B4EFF' : '#F0F0F0')
          .borderRadius(16)
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
          .margin({ left: 8 })
          .onClick(() => {
            this.filterType = QuestionType.COMPARISON;
            this.applyFilters();
          })
      }
      .width('100%')

      // 掌握度筛选
      Row() {
        Checkbox()
          .select(this.showOnlyUnmastered)
          .selectedColor('#FF6B4EFF')
          .onChange((value: boolean) => {
            this.showOnlyUnmastered = value;
            this.applyFilters();
          })

        Text('只显示未掌握')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ left: 8 })
      }
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ top: 12 })
  }

  /**
   * 构建错题列表
   */
  @Builder
  buildQuestionList() {
    Column() {
      ForEach(this.filteredQuestions, (record: WrongQuestionRecord) => {
        this.buildQuestionItem(record);
      }, (record: WrongQuestionRecord) => record.id)
    }
    .width('100%')
    .margin({ top: 12 })
  }

  /**
   * 构建单个错题项
   */
  @Builder
  buildQuestionItem(record: WrongQuestionRecord) {
    Column() {
      // 题目信息
      Row() {
        Column() {
          // 题目
          Text(record.question.question)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // 正确答案 vs 我的答案
          Row() {
            Text(`正确答案: ${record.correctAnswer}`)
              .fontSize(12)
              .fontColor('#4CAF50')

            Text(`我的答案: ${record.userAnswer}`)
              .fontSize(12)
              .fontColor('#FF5252')
              .margin({ left: 16 })
          }
          .margin({ top: 8 })

          // 错误统计
          Row() {
            Text(`错误 ${record.errorCount} 次`)
              .fontSize(11)
              .fontColor(ColorConstants.TEXT_TERTIARY)

            if (record.reviewCount > 0) {
              Text(`复习 ${record.reviewCount} 次`)
                .fontSize(11)
                .fontColor(ColorConstants.TEXT_TERTIARY)
                .margin({ left: 12 })
            }

            if (record.isMastered) {
              Text('✓ 已掌握')
                .fontSize(11)
                .fontColor('#4CAF50')
                .margin({ left: 12 })
            }
          }
          .margin({ top: 6 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        // 操作按钮
        Column() {
          if (!record.isMastered) {
            Button('掌握')
              .fontSize(12)
              .fontColor('#FFFFFF')
              .backgroundColor('#4CAF50')
              .borderRadius(16)
              .padding({ left: 16, right: 16, top: 6, bottom: 6 })
              .onClick(() => this.markAsMastered(record.id))
          }

          Button('删除')
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('#FF5252')
            .borderRadius(16)
            .padding({ left: 16, right: 16, top: 6, bottom: 6 })
            .margin({ top: 8 })
            .onClick(() => this.deleteQuestion(record.id))
        }
        .margin({ left: 12 })
      }
      .width('100%')
      .padding(16)

      // 时间信息
      Row() {
        Text(`最后错误: ${this.formatDate(record.lastErrorTime)}`)
          .fontSize(10)
          .fontColor(ColorConstants.TEXT_TERTIARY)
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 12 })
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  /**
   * 格式化日期
   */
  private formatDate(isoString: string): string {
    const date = new Date(isoString);
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    const hour = String(date.getHours()).padStart(2, '0');
    const minute = String(date.getMinutes()).padStart(2, '0');
    return `${month}-${day} ${hour}:${minute}`;
  }
}
