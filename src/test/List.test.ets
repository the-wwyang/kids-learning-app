import MainPageTest from './MainPage.test'
import localUnitTest from './LocalUnit.test';

export default function testsuite() {
  localUnitTest();
  MainPageTest()
}