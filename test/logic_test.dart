// ロジック（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:stockmgr/app/logic.dart';
import 'package:stockmgr/app/models.dart';

void main() {
  List<Transaction> sample() => [
        Transaction(id: 1, productId: 1, type: TxType.inbound, amount: 50),
        Transaction(id: 2, productId: 1, type: TxType.outbound, amount: 12),
        Transaction(id: 3, productId: 2, type: TxType.inbound, amount: 5),
      ];

  group('在庫計算', () {
    test('入庫合計 − 出庫合計', () {
      expect(stockOf(sample(), 1), 38); // 50 - 12
      expect(stockOf(sample(), 2), 5);
    });
    test('取引が無い商品は0', () {
      expect(stockOf(sample(), 99), 0);
    });
  });

  group('履歴', () {
    test('指定商品の取引だけ取り出す', () {
      expect(historyOf(sample(), 1).length, 2);
      expect(historyOf(sample(), 2).length, 1);
    });
  });

  group('出庫可否', () {
    test('在庫を超える出庫は不可', () {
      expect(canRemove(10, 5), isTrue);
      expect(canRemove(10, 10), isTrue);
      expect(canRemove(10, 11), isFalse);
      expect(canRemove(10, 0), isFalse);
    });
  });

  group('採番と検索', () {
    test('商品IDは最大+1', () {
      final ps = [Product(id: 1, name: 'a'), Product(id: 5, name: 'b')];
      expect(nextProductId(ps), 6);
      expect(nextProductId([]), 1);
    });
    test('取引IDは最大+1', () {
      expect(nextTxId(sample()), 4);
    });
    test('名前で検索', () {
      final ps = [Product(id: 1, name: 'ペットボトル水'), Product(id: 2, name: 'ノートPC')];
      expect(searchProducts(ps, '水').length, 1);
      expect(searchProducts(ps, '').length, 2);
    });
  });
}
