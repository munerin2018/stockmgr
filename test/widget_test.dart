// 画面が表示されることを確認する簡単なテストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:stockmgr/main.dart';

void main() {
  testWidgets('商品一覧と在庫が表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const StockApp());
    await tester.pump();

    expect(find.text('在庫管理ソフト'), findsOneWidget);
    expect(find.text('ペットボトル水'), findsOneWidget);
    // ペットボトル水の在庫は 50 - 12 = 38
    expect(find.text('在庫：38 個'), findsOneWidget);
  });
}
