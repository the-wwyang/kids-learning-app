/**
 * 路由常量管理
 * 统一管理所有页面路由，避免字符串硬编码
 */
export class Routes {
  // 主要页面
  static readonly MAIN = 'pages/MainPage';
  static readonly KIDS_LEARNING_APP = 'pages/KidsLearningApp';

  // 学习模块页面
  static readonly PINYIN = 'pages/PinyinPage';
  static readonly MATH = 'pages/MathPage';
  static readonly ENGLISH = 'pages/EnglishPage';
  static readonly LITERACY = 'pages/LiteracyPage';
  static readonly POETRY = 'pages/PoetryPage';
  static readonly DRAWING = 'pages/DrawingPage';
  static readonly DRAWING_GALLERY = 'pages/DrawingGalleryPage';

  // 游戏页面
  static readonly MEMORY_GAME = 'pages/MemoryGamePage';
  static readonly SPOT_DIFF = 'pages/SpotDiffPage';
  static readonly NUMBER_CONNECT = 'pages/NumberConnectPage';
  static readonly PUZZLE_GAME = 'pages/PuzzleGamePage';

  // 功能页面
  static readonly LEARNING_REPORT = 'pages/LearningReportPage';
  static readonly PARENT_CENTER = 'pages/ParentCenterPage';
  static readonly SETTINGS = 'pages/SettingsPage';
  static readonly THEME = 'pages/ThemePage';
  static readonly THEME_DEMO = 'pages/ThemeDemoPage';
  static readonly LEARNING_REMINDER = 'pages/LearningReminderPage';
  static readonly HELP_FEEDBACK = 'pages/HelpFeedbackPage';
}
